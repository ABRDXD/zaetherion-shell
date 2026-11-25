#!/usr/bin/env python3
"""The catalogue (POLISH_PLAN P2.3): every shared part in every state, in both forms, on a dark and a light palette.

    python3 tools/catalogue.py OUT_DIR             # render the four sheets into OUT_DIR
    python3 tools/catalogue.py OUT_DIR --check     # also compare with tests/catalogue/ (before / after / diff into OUT_DIR)
    python3 tools/catalogue.py --update            # record today's sheets in tests/catalogue/
    python3 tools/catalogue.py OUT_DIR --rough     # rough days: rooms on long / empty / many / offline / no-art data

Offscreen, on the fixture, reduced motion (settled states). Each sheet is <form>-<palette>.png: one row per part
(tools/catalogue/Sheet.qml lists them), columns rest · hover · pressed · focus · disabled · long text.
A change to a part should show its before/after here; tests/test_catalogue.py fails on a change above the threshold.
Renders depend on this machine's fonts, so the stored sheets are this machine's.
"""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageChops, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from smoke import ROOT, prepare  # noqa: E402

RECORD = ROOT / "tests/catalogue"
SHEET = ROOT / "tools/catalogue/Sheet.qml"
ROUGH = ROOT / "tools/catalogue/Rough.qml"
# QML errors a rough day must not raise (tests/test_catalogue.py).
ERRORS = ("TypeError", "ReferenceError", "Binding loop", "Unable to assign", "Cannot read property",
          "ROUGH_CASE_ERROR")  # a case whose own setup threw
FORMS = ("angular", "fluid")
# Catppuccin's published values (MIT), mapped through the roles tools/shots.py uses.
PALETTES = {
    "Mocha": dict(background="#1e1e2e", surface="#313244", surfaceRaised="#45475a", text="#cdd6f4",
                  textMuted="#9399b2", textFaint="#bac2de", line="#6c7086", accent="#89b4fa", warm="#f9e2af",
                  danger="#f38ba8", success="#a6e3a1", highlight="#cba6f7"),
    "Latte": dict(background="#eff1f5", surface="#ccd0da", surfaceRaised="#bcc0cc", text="#4c4f69",
                  textMuted="#7c7f93", textFaint="#5c5f77", line="#9ca0b0", accent="#1e66f5", warm="#df8e1d",
                  danger="#d20f39", success="#40a02b", highlight="#8839ef"),
}
COLUMNS = ("rest", "hover", "pressed", "focus", "disabled", "long text")
LABEL_WIDTH = 190
HEADER = 26
# A pixel counts as changed when a channel moves by more than this; a sheet fails past this many changed pixels.
# Repeated renders here change none; a part's icon moved by 2 px changes about 2,200.
TOLERANCE = 8
THRESHOLD = 40


def run_harness(harness: Path, form: str, palette: str, out: Path) -> str:
    """Run a catalogue harness offscreen with its job; return the view's log."""
    with tempfile.TemporaryDirectory(prefix="zaetherion-catalogue-") as tmp:
        base = Path(tmp)
        env, _, _ = prepare(base, harness.read_text())
        runtime = base / "runtime"
        runtime.mkdir(mode=0o700)
        env.update(XDG_RUNTIME_DIR=str(runtime),
                   CATALOGUE=json.dumps({"form": form, "colors": PALETTES[palette], "out": str(out)}))
        run = subprocess.run(["qs", "--no-color", "--log-rules", "qml.debug=true", "-p", env["FART_VIEW_ENTRY"]],
                             env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=180)
        log = run.stdout + run.stderr
        if "CATALOGUE_DONE" not in log:
            raise RuntimeError(f"{harness.name} {form}-{palette}: didn't finish\n{log[-3000:]}")
        return log


def render_rough(out: Path, palette: str = "Mocha") -> tuple[dict[str, Path], list[str]]:
    """Each rough day, in both forms: (images by name, the QML errors the view logged)."""
    out.mkdir(parents=True, exist_ok=True)
    images, errors = {}, []
    for form in FORMS:
        with tempfile.TemporaryDirectory(prefix="zaetherion-rough-") as tmp:
            log = run_harness(ROUGH, form, palette, Path(tmp))
            errors += [f"{form}: {line.strip()}" for line in log.splitlines() if any(e in line for e in ERRORS)]
            for line in log.splitlines():
                if "CATALOGUE_ROUGH" in line:
                    name, saved = line.split("CATALOGUE_ROUGH", 1)[1].split()[:2]
                    if saved == "true":
                        target = out / f"rough-{form}-{name}.png"
                        shutil.copy(Path(tmp) / f"{name}.png", target)
                        images[target.name] = target
    return images, errors


def render_rows(form: str, palette: str, out: Path) -> list[tuple[str, Path]]:
    with tempfile.TemporaryDirectory(prefix="zaetherion-rows-") as tmp:
        rows = Path(tmp)
        log = run_harness(SHEET, form, palette, rows)
        names = []
        for line in log.splitlines():
            if "CATALOGUE_ROW" in line:
                _, index, saved, name = line.split("CATALOGUE_ROW", 1)[1].split(" ", 3)
                if saved != "true":
                    raise RuntimeError(f"{form}-{palette}: row {index} wasn't saved")
                kept = out / f".rows-{form}-{palette}-{index}.png"
                shutil.copy(rows / f"{int(index):02d}.png", kept)
                names.append((name, kept))
        return names


def stitch(rows: list[tuple[str, Path]], form: str, palette: str) -> Image.Image:
    images = [(name, Image.open(path).convert("RGB")) for name, path in rows]
    width = LABEL_WIDTH + max(image.width for _, image in images)
    height = HEADER + sum(image.height for _, image in images)
    colors = PALETTES[palette]
    sheet = Image.new("RGB", (width, height), colors["background"])
    draw = ImageDraw.Draw(sheet)
    draw.text((8, 7), f"{form} · {palette}", fill=colors["accent"])
    cell = (width - LABEL_WIDTH) // len(COLUMNS)
    for i, column in enumerate(COLUMNS):
        draw.text((LABEL_WIDTH + i * cell + 8, 7), column, fill=colors["textMuted"])
    y = HEADER
    for name, image in images:
        draw.line([(0, y), (width, y)], fill=colors["line"])
        draw.text((8, y + image.height // 2 - 6), name, fill=colors["text"])
        sheet.paste(image, (LABEL_WIDTH, y))
        y += image.height
    return sheet


def render(out: Path) -> dict[str, Path]:
    out.mkdir(parents=True, exist_ok=True)
    sheets = {}
    for form in FORMS:
        for palette in PALETTES:
            rows = render_rows(form, palette, out)
            name = f"{form}-{palette}.png"
            stitch(rows, form, palette).save(out / name)
            for _, path in rows:
                path.unlink()
            sheets[name] = out / name
    return sheets


def changed_share(before: Path, after: Path, diff_to: Path | None = None) -> float:
    a, b = Image.open(before).convert("RGB"), Image.open(after).convert("RGB")
    if a.size != b.size:
        return 1.0
    delta = ImageChops.difference(a, b)
    mask = delta.point(lambda v: 255 if v > TOLERANCE else 0).convert("L")
    mask = mask.point(lambda v: 255 if v else 0)
    changed = sum(1 for v in mask.getdata() if v)
    if diff_to is not None and changed:
        overlay = Image.blend(a, Image.new("RGB", a.size, "#000000"), 0.6)
        overlay.paste(Image.new("RGB", a.size, "#ff2a6d"), mask=mask)
        overlay.save(diff_to)
    return changed / (a.width * a.height)


def check(sheets: dict[str, Path], out: Path) -> list[str]:
    problems = []
    for name, after in sheets.items():
        before = RECORD / name
        if not before.exists():
            problems.append(f"{name}: no stored sheet (tools/catalogue.py --update)")
            continue
        stem = name.removesuffix(".png")
        share = changed_share(before, after, out / f"{stem}.diff.png")
        with Image.open(after) as image:
            pixels = round(share * image.width * image.height)
        if pixels > THRESHOLD:
            shutil.copy(before, out / f"{stem}.before.png")
            problems.append(f"{name}: {pixels} pixels changed (before / after / diff in {out})")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("out", type=Path, nargs="?")
    parser.add_argument("--check", action="store_true", help="compare with tests/catalogue/")
    parser.add_argument("--update", action="store_true", help="record today's sheets in tests/catalogue/")
    parser.add_argument("--rough", action="store_true", help="render the rough days instead (for review)")
    args = parser.parse_args()
    if args.update:
        RECORD.mkdir(exist_ok=True)
        render(RECORD)
        print(f"recorded {len(FORMS) * len(PALETTES)} sheets in {RECORD.relative_to(ROOT)}")
        return 0
    if args.out is None:
        parser.error("OUT_DIR is needed unless --update")
    if args.rough:
        images, errors = render_rough(args.out.resolve())
        print("\n".join(str(path) for path in images.values()))
        print("\n".join(errors) or "no QML errors")
        return 1 if errors else 0
    sheets = render(args.out.resolve())
    print("\n".join(str(path) for path in sheets.values()))
    if args.check:
        problems = check(sheets, args.out.resolve())
        print("\n".join(problems) or "no change above the threshold")
        return 1 if problems else 0
    return 0


if __name__ == "__main__":
    sys.exit(main())
