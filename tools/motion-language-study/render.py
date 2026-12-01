"""Record the motion language's comparison (Z247): the five surfaces in Study.qml for every direction, form, palette and
policy, on the GPU (run under tools/hidden_desktop.sh), as animated WebPs, one per surface, in OUT/<surface>/ (default: this folder's clips/).

    tools/hidden_desktop.sh python3 tools/motion-language-study/render.py [--directions today,cut,turn,carry]
        [--forms angular,fluid] [--palettes crimson,ice] [--policies normal,reduced] [--out DIR] [--slow 6]

Normal clips are recorded with every motion stretched `--slow` times and one frame per 1/25 s of real time, then
played back at 25 fps, so frame timing jitter stays small next to the motion. Reduced clips need no stretch."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tools"))
from core.palette_catalog import catalogue  # noqa: E402
from smoke import prepare  # noqa: E402

FPS = 25
# Each surface's box on the 1600 × 900 desk (Study.qml), and the scale its clip is kept at.
SURFACES = {"island": ((500, 0, 1100, 160), 1), "clock": ((30, 160, 690, 380), 1),
            "music": ((30, 385, 610, 630), 1), "launcher": ((790, 170, 1570, 750), 0.75)}


def covers(base: Path) -> list[str]:
    """Two synthetic sleeves, unlike each other at a glance: a print of bars, and one of rings."""
    paths = []
    for n, (ground, ink) in enumerate((("#1b1d2a", "#e8c547"), ("#e9e4da", "#2a3c8f"))):
        im = Image.new("RGB", (512, 512), ground)
        d = ImageDraw.Draw(im)
        if n == 0:
            for i in range(9):
                d.rectangle((40 + i * 50, 120 + (i % 3) * 40, 64 + i * 50, 470), fill=ink)
        else:
            for r in range(230, 20, -42):
                d.ellipse((256 - r, 256 - r, 256 + r, 256 + r), outline=ink, width=14)
        path = base / f"cover{n}.png"
        im.save(path)
        paths.append("file://" + str(path))
    return paths


def record(direction, form, palette, reduced, out: Path, slow: float, traits: str = ""):
    with tempfile.TemporaryDirectory(prefix="motion-language-") as tmp:
        base = Path(tmp)
        env, _, _ = prepare(base, (HERE / "Study.qml").read_text())
        shutil.copyfile(HERE.parent / "password-lock-study/Sky.qml", base / "bundle/Sky.qml")
        frames = base / "frames"
        frames.mkdir()
        # On the hidden desktop's GPU, not offscreen: the cut's leaning windows and the turn's perspective need it.
        for key in ("QT_QPA_PLATFORM", "QT_QUICK_BACKEND"):
            env.pop(key, None)
        env.update(WAYLAND_DISPLAY=os.environ.get("WAYLAND_DISPLAY", ""), XDG_RUNTIME_DIR=os.environ.get("XDG_RUNTIME_DIR", ""),
                   ML_DIRECTION="" if direction == "today" else direction, ML_FORM=form, ML_PALETTE=json.dumps(palette),
                   ML_REDUCED="1" if reduced else "0", ML_TRAITS=traits, ML_SLOW=str(1 if reduced else slow), ML_FPS=str(FPS),
                   ML_OUT=str(frames), ML_COVERS=json.dumps(covers(base)))
        run = subprocess.run(["qs", "-n", "--no-color", "-p", env["FART_VIEW_ENTRY"]], env=env, capture_output=True,
                             text=True, timeout=600)
        log = run.stdout + run.stderr
        errors = [line for line in log.splitlines() if any(e in line for e in ("ReferenceError", "TypeError", "Binding loop", "Unable to assign"))]
        shots = sorted(frames.glob("*.png"))
        if os.environ.get("ML_KEEP"):
            shutil.copytree(frames, os.environ["ML_KEEP"], dirs_exist_ok=True)
        if run.returncode or not shots:
            raise RuntimeError(log[-3000:])
        desks = [Image.open(p).convert("RGB") for p in shots]
        name = f"{direction}{''.join('+' + t for t in traits.split(',') if t)}-{form}-{palette_name(palette)}-{'reduced' if reduced else 'normal'}"
        # When the shell would sound (Motion.sound): the page plays them on its clock.
        sounds = [[float(t), kind, float(k)] for line in log.splitlines() if "ML_SOUND" in line
                  for t, kind, k in [line.split("ML_SOUND", 1)[1].split()]]
        (out / "sounds").mkdir(exist_ok=True)
        (out / "sounds" / f"{name}.json").write_text(json.dumps(sounds))
        for surface, (box, scale) in SURFACES.items():
            size = (round((box[2] - box[0]) * scale), round((box[3] - box[1]) * scale))
            clips = [d.crop(box).resize(size, Image.LANCZOS) for d in desks]
            (out / surface).mkdir(exist_ok=True)
            clips[0].save(out / surface / f"{name}.webp", save_all=True, append_images=clips[1:], duration=1000 // FPS,
                          quality=85, loop=0)
        return name, len(desks), errors


PALETTES = {}


def write_index(out: Path):
    """index.json: each clip's frame durations in ms (WebP merges still frames), so index.html can play every clip on
    one clock."""
    index = {}
    for clip in sorted(out.glob("*/*.webp")):
        with Image.open(clip) as im:
            durations = []
            for i in range(im.n_frames):
                im.seek(i)
                im.load()
                durations.append(im.info.get("duration") or 1000 // FPS)
        index[f"{clip.parent.name}/{clip.name}"] = durations
    index["__total"] = max((sum(d) for d in index.values()), default=0) / 1000
    index["__sounds"] = {f.stem: json.loads(f.read_text()) for f in sorted(out.glob("sounds/*.json"))}
    (out / "index.json").write_text(json.dumps(index))


def palette_name(colors):
    return next(k for k, v in PALETTES.items() if v is colors)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--directions", default="today,cut,turn,carry")
    parser.add_argument("--forms", default="angular,fluid")
    parser.add_argument("--palettes", default="crimson,ice")
    parser.add_argument("--policies", default="normal,reduced")
    parser.add_argument("--out", type=Path, default=HERE / "clips")
    parser.add_argument("--slow", type=float, default=6)
    parser.add_argument("--traits", default="", help="carry's traits, sets separated by ';': follow;edge;weight;follow,edge,weight")
    args = parser.parse_args()
    entries = catalogue()
    for key in args.palettes.split(","):
        PALETTES[key] = entries["amoled:" + key]["colors"]
    args.out.mkdir(parents=True, exist_ok=True)
    for policy in args.policies.split(","):
        for direction in args.directions.split(","):
            for form in args.forms.split(","):
                for key in args.palettes.split(","):
                    for traits in args.traits.split(";"):
                        name, count, errors = record(direction, form, PALETTES[key], policy == "reduced", args.out, args.slow, traits)
                        print(name, count, "frames", *(["errors:"] + errors[:3] if errors else []), flush=True)
    write_index(args.out)


if __name__ == "__main__":
    main()
