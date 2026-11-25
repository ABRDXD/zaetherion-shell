#!/usr/bin/env python3
"""The palette derivation study's side-by-side sheets (audit F21; docs/studies/palette-derivation/README.md).

    python3 tools/palette_study/render.py [OUT_DIR] [--presets Mocha Latte ...] [--forms angular fluid]

For each preset and form: the catalogue sheet (tools/catalogue.py) on the preset's own roles ("today", mapped as
tools/shots.py maps them), beside the same sheet on the roles Derive.js makes from the preset's background and
accent alone ("derived", view/ui/Derive.js: what ATGCL shows), over a strip of the roles with each text role's worst contrast. Presets are read from the
host's theme folder at run time; nothing of it is stored but the renders and derived.json. OUT_DIR defaults to
docs/studies/palette-derivation/.
"""
import argparse
import json
from pathlib import Path
import subprocess
import sys

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import catalogue  # noqa: E402
from shots import preset_colors  # noqa: E402
from smoke import ROOT  # noqa: E402

DEFAULT_OUT = ROOT / "docs/studies/palette-derivation"
PRESETS = ("Mocha", "Latte", "Flexoki Light", "Rose Pine Dawn", "Nord")
ROLES = ("background", "surface", "surfaceRaised", "line", "highlight", "text", "textMuted", "textFaint")
STATUS = ("warm", "danger", "success")
STRIP = 64
GAP = 12


def node_lib() -> str:
    """Contrast.js, then Derive.js, as plain Node code (their QML `.pragma` and `.import` lines dropped)."""
    plain = lambda name: "\n".join(line for line in (ROOT / "view/ui" / name).read_text().splitlines()
                                   if not line.startswith((".pragma", ".import")))
    return plain("Contrast.js") + "\nconst Contrast = { contrast, readable, TEXT_CONTRAST };\n" + plain("Derive.js")


def derive(today: dict) -> dict:
    """The derived roles under the catalogue's names, the host's status colours kept."""
    status = {k: today[k] for k in STATUS if k in today}
    script = node_lib() + (f"console.log(JSON.stringify(asPalette(derive({json.dumps(today['background'])}, "
                           f"{json.dumps(today['accent'])}), {json.dumps(status)})));")
    run = subprocess.run(["node", "-e", script], capture_output=True, text=True, timeout=30, check=True)
    return json.loads(run.stdout)


def worst_contrast(palettes: dict) -> dict:
    """Each text role's lowest contrast on background, surface and raised surface, per palette."""
    script = node_lib() + f'''
        const out = {{}};
        for (const [name, p] of Object.entries({json.dumps(palettes)})) {{
            const grounds = [p.background, p.surface, p.surfaceRaised];
            out[name] = {{}};
            for (const role of ["text", "textMuted", "textFaint"])
                out[name][role] = Math.min(...grounds.map(g => contrast(p[role], g)));
            out[name].line = contrast(p.line, p.background);
        }}
        console.log(JSON.stringify(out));'''
    run = subprocess.run(["node", "-e", script], capture_output=True, text=True, timeout=30, check=True)
    return json.loads(run.stdout)


def strip(colors: dict, scores: dict, width: int) -> Image.Image:
    image = Image.new("RGB", (width, STRIP), colors["background"])
    draw = ImageDraw.Draw(image)
    cell = width // len(ROLES)
    for i, role in enumerate(ROLES):
        x = i * cell
        draw.rectangle([x + 4, 4, x + cell - 4, 34], fill=colors[role], outline=colors["line"])
        score = scores.get(role)
        note = f"{role}" + (f"  {score:.2f}:1" if score is not None else "")
        bad = score is not None and score < (3.0 if role == "line" else 4.5)
        draw.text((x + 6, 40), note, fill=colors["danger"] if bad else colors["text"])
    return image


def panel(sheet: Path, colors: dict, scores: dict, title: str) -> Image.Image:
    body = Image.open(sheet).convert("RGB")
    out = Image.new("RGB", (body.width, 24 + STRIP + body.height), colors["background"])
    ImageDraw.Draw(out).text((8, 6), title, fill=colors["accent"])
    out.paste(strip(colors, scores, body.width), (0, 24))
    out.paste(body, (0, 24 + STRIP))
    return out


def side_by_side(left: Image.Image, right: Image.Image) -> Image.Image:
    out = Image.new("RGB", (left.width + GAP + right.width, max(left.height, right.height)), "#808080")
    out.paste(left, (0, 0))
    out.paste(right, (left.width + GAP, 0))
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("out", type=Path, nargs="?", default=DEFAULT_OUT)
    parser.add_argument("--presets", nargs="+", default=list(PRESETS))
    parser.add_argument("--forms", nargs="+", default=list(catalogue.FORMS))
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    record = {}
    for preset in args.presets:
        today = preset_colors(preset)
        derived = derive(today)
        record[preset] = {"today": today, "derived": derived}
        catalogue.PALETTES[f"{preset} today"] = today
        catalogue.PALETTES[f"{preset} derived"] = derived
    scores = worst_contrast({name: p for name, p in catalogue.PALETTES.items() if name.endswith(("today", "derived"))})
    for preset in args.presets:
        record[preset]["contrast"] = {"today": scores[f"{preset} today"], "derived": scores[f"{preset} derived"]}
        for form in args.forms:
            halves = []
            for side in ("today", "derived"):
                name = f"{preset} {side}"
                rows = catalogue.render_rows(form, name, out)
                sheet = out / f".sheet-{form}-{side}.png"
                catalogue.stitch(rows, form, name).save(sheet)
                for _, path in rows:
                    path.unlink()
                halves.append(panel(sheet, catalogue.PALETTES[name], scores[name],
                                    f"{preset} · {form} · {'today: the host roles' if side == 'today' else 'derived from background + accent'}"))
                sheet.unlink()
            target = out / f"{form}-{preset.lower().replace(' ', '-')}.png"
            side_by_side(*halves).save(target, optimize=True)
            print(target)
    (out / "derived.json").write_text(json.dumps(record, indent=2) + "\n")
    print(out / "derived.json")
    return 0


if __name__ == "__main__":
    sys.exit(main())
