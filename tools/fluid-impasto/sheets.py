#!/usr/bin/env python3
"""Capture the Impasto Fluid slice beside the upstream components, and write the review sheets.

    tools/hidden_desktop.sh tools/fluid-impasto/sheets.py --reference ~/src/impasto-ref --output docs/captures/fluid-impasto

Run it on the hidden desktop: the offscreen software renderer can't clip round artwork. For each size it renders
every still state and the two morph recordings, ours and upstream (`preview --reference`), then writes
`<size>-<state>.png` (both desktops, then the top band at full size), `<size>-motion.gif` / `-reduced.gif`
(ours left, upstream right, on one shared 20 ms clock, each half at its latest frame), `<size>-reduced-endpoint.png`, and close views of the
owner's 26 October screenshot against ours (`reference-vs-ours-*.png`).
"""
import argparse
from pathlib import Path
import re
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
STILLS = ("clock", "playing", "paused", "launcher")
MOTIONS = ("motion", "reduced")
OURS_ONLY = ("lock", "lock-awake", "lock-deck", "lock-deck-awake", "dock", "dockhover", "dockmenu", "dockdrag", "dockhidden", "notification", "osd", "controls", "arrange", "inspect", "session", "traymenu", "clipboard", "sound", "power", "wifi", "bluetooth")  # upstream.py can't drive these services
# Close views of the owner's screenshot: the island, both widget columns and the floor spectrum.
CLOSE = {"island": (640, 0, 1280, 46), "left": (30, 320, 460, 1050), "right": (1460, 70, 1890, 720),
         "bands": (1020, 930, 1900, 1060)}


def render(size, mode, output, reference):
    command = [sys.executable, str(HERE / "preview"), "--size", size, "--mode", mode, "--output", str(output)]
    if reference:
        command += ["--reference", str(reference)]
    log = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=60).stdout
    for line in log.splitlines():
        if re.search(r"ERROR|caused by|TypeError|ReferenceError", line):
            raise SystemExit(f"{size} {mode}: {line}")


def label(image, text):
    draw = ImageDraw.Draw(image)
    draw.rectangle((0, 0, 8 * len(text) + 16, 22), fill="black")
    draw.text((8, 5), text, fill="white")
    return image


def still(work, out, size, mode):
    ours = Image.open(work / size / mode / f"{mode}.png").convert("RGB")
    upstream = Image.open(work / size / f"up-{mode}" / f"{mode}.png").convert("RGB")
    w, h = ours.size
    half = (w // 2, h // 2)
    centre = w // 2
    top = (centre - 330, 0, centre + 330, 560 if mode == "launcher" else 50)
    near = top[3]
    sheet = Image.new("RGB", (max(w, 1326), h // 2 + 6 + near), "red")
    sheet.paste(label(ours.copy(), "ZAETHERION Fluid").resize(half, Image.Resampling.LANCZOS), (0, 0))
    sheet.paste(label(upstream.copy(), "upstream components @311b808").resize(half, Image.Resampling.LANCZOS), (w // 2, 0))
    sheet.paste(ours.crop(top), (0, h // 2 + 6))
    sheet.paste(upstream.crop(top), (666, h // 2 + 6))
    sheet.save(out / f"{size}-{mode}.png", optimize=True)


def stamp(path):
    return int(re.search(r"-(\d+)\.ppm$", path.name).group(1))


TICK = 20  # ms; GIF viewers stretch shorter delays to 100 ms


def timeline(*runs):
    """One playback clock for every run: a TICK grid to the last recorded time, each run at its latest frame."""
    clock = list(range(0, max(stamp(run[-1]) for run in runs) + 1, TICK))
    pick = [[max((p for p in run if stamp(p) <= t), key=stamp, default=run[0]) for run in runs] for t in clock]
    return clock, pick


def motion(work, out, size, mode):
    runs = [sorted((work / size / name).glob("frame-*.ppm"), key=stamp) for name in (mode, "up-" + mode)]
    clock, pairs = timeline(*runs)
    frames, cache = [], {}
    for ours, upstream in pairs:
        if (ours, upstream) in cache:
            frames.append(cache[ours, upstream]); continue
        a, b = Image.open(ours), Image.open(upstream)
        w = a.size[0]
        box = (w // 2 - 180, 0, w // 2 + 180, 280 * w // 960)
        frame = Image.new("RGB", (726, box[3]), "red")
        frame.paste(a.crop(box), (0, 0))
        frame.paste(b.crop(box), (366, 0))
        frames.append(cache.setdefault((ours, upstream), frame))
    durations = [TICK] * (len(frames) - 1) + [600]
    palette = [f.convert("P", palette=Image.Palette.ADAPTIVE, colors=64) for f in frames]
    palette[0].save(out / f"{size}-{mode}.gif", save_all=True, append_images=palette[1:], duration=durations,
                    loop=0, optimize=True)
    if mode == "reduced":
        frames[-1].save(out / f"{size}-reduced-endpoint.png")


def against_reference(work, out):
    reference = Image.open(ROOT / "docs/ui/impasto-reference.png").convert("RGB")
    ours = Image.open(work / "1920x1080" / "playing" / "playing.png").convert("RGB")
    for name, box in CLOSE.items():
        a, b = reference.crop(box), ours.crop(box)
        w, h = a.size
        stacked = w > h
        sheet = Image.new("RGB", (w, 2 * h + 6) if stacked else (2 * w + 6, h), "red")
        sheet.paste(a, (0, 0))
        sheet.paste(b, (0, h + 6) if stacked else (w + 6, 0))
        sheet.save(out / f"reference-vs-ours-{name}.png", optimize=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--reference", type=Path, required=True, help="Impasto checkout (311b808 is read by commit)")
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--sizes", default="1920x1080,1366x768")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="fluid-sheets-") as temp:
        work = Path(temp)
        for size in args.sizes.split(","):
            for mode in STILLS + MOTIONS:
                render(size, mode, work / size / mode, None)
                render(size, mode, work / size / f"up-{mode}", args.reference)
            for mode in STILLS:
                still(work, args.output, size, mode)
            for mode in MOTIONS:
                motion(work, args.output, size, mode)
            for mode in OURS_ONLY:
                render(size, mode, work / size / mode, None)
                ours = Image.open(work / size / mode / f"{mode}.png").convert("RGB")
                if mode.startswith("lock") or mode.startswith("dock"):  # whole screens: the lock, or the dock at the bottom, under nothing upstream draws
                    ours.save(args.output / f"{size}-{mode}.png", optimize=True)
                    continue
                centre = ours.size[0] // 2
                box = ((centre - 500, 0, centre + 500, 720) if mode in ("controls", "arrange", "inspect")
                       else (centre - 260, 0, centre + 260, 520) if mode in ("sound", "power")
                       else (centre - 260, 0, centre + 260, 600) if mode in ("wifi", "bluetooth")
                       else (centre - 330, 0, centre + 330, 140))
                ours.crop(box).save(args.output / f"{size}-{mode}.png", optimize=True)
        if "1920x1080" in args.sizes:
            against_reference(work, args.output)


if __name__ == "__main__":
    main()
