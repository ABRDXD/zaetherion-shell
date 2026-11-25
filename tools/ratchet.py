#!/usr/bin/env python3
"""The literal ratchet (POLISH_PLAN P2.2, audit S7): count the hard-coded motion and look values in each view folder.

    python3 tools/ratchet.py            # print today's counts against the recorded ones
    python3 tools/ratchet.py --update   # record today's counts (only after they fell, or with a reason in review)

tests/test_ratchet.py fails when any count goes **up**: new work takes its values from `Design` / `Motion` roles.
Counts may only fall. A literal stays legal with a reason on its line, `// scale: <why>`, and isn't counted.
Comments aren't counted either, nor the token homes (Design, Motion, FluidTokens), where values belong. The kinds:

- duration: `duration: 220`, a Cue's `enter: 200` / `exit: 140`, `Motion.scaled(180)`
- easing:   `Easing.OutCubic` written in place of a role's easing
- colour:   `"#rrggbb"` and the other hex forms
- spacing:  `spacing` / margins / padding of 2 px or more
- alpha:    `Qt.alpha(x, 0.35)`, `opacity: 0.4`
- family:   a font family named in place (`font.family: "Noto Sans"`)
"""
import argparse
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
RECORD = ROOT / "tests/ratchet.json"
KINDS = {
    "duration": re.compile(r"\b(?:duration|enter|exit)\s*:\s*\d|Motion\.scaled\(\s*\d"),
    "easing": re.compile(r"\bEasing\.[A-Z]\w*"),
    "colour": re.compile(r"""["']#(?:[0-9a-fA-F]{3,4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})["']"""),
    "spacing": re.compile(r"\b(?:spacing|rowSpacing|columnSpacing|margins|(?:left|right|top|bottom)Margin|"
                          r"(?:left|right|top|bottom)?[pP]adding)\s*:\s*(?:[2-9]|\d{2,})"),
    "alpha": re.compile(r"Qt\.alpha\([^,()]+(?:\([^()]*\))?[^,()]*,\s*0?\.\d|\bopacity\s*:\s*0?\.\d"),
    "family": re.compile(r"\b(?:font\.)?family\s*:\s*[\"']"),
}
# The token homes, where values are meant to be written: the roles themselves, not drift.
HOMES = {"view/ui/Design.qml", "view/cues/Motion.qml", "view/fluid/FluidTokens.qml"}
# A `//` that starts a comment: at the line's start or after whitespace (not `http://` inside a string).
COMMENT = re.compile(r"(?:^|\s)//.*$")


def folders():
    return sorted(p for p in (ROOT / "view").iterdir() if p.is_dir() and not p.name.startswith("__"))


def count() -> dict:
    result = {}
    for folder in folders():
        totals = dict.fromkeys(KINDS, 0)
        for qml in sorted(folder.rglob("*.qml")):
            if str(qml.relative_to(ROOT)) in HOMES:
                continue
            for line in qml.read_text().splitlines():
                if "// scale:" in line:
                    continue
                code = COMMENT.sub("", line)
                for kind, pattern in KINDS.items():
                    totals[kind] += len(pattern.findall(code))
        result[folder.name] = totals
    return result


def compare(recorded: dict, today: dict):
    """(rises, falls): lists of (folder, kind, recorded, today)."""
    rises, falls = [], []
    for folder in sorted(set(recorded) | set(today)):
        for kind in KINDS:
            was = recorded.get(folder, {}).get(kind, 0)
            now = today.get(folder, {}).get(kind, 0)
            if now > was:
                rises.append((folder, kind, was, now))
            elif now < was:
                falls.append((folder, kind, was, now))
    return rises, falls


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--update", action="store_true", help="record today's counts")
    args = parser.parse_args()
    today = count()
    if args.update:
        RECORD.write_text(json.dumps(today, indent=1, sort_keys=True) + "\n")
        print(f"recorded {RECORD.relative_to(ROOT)}")
        return 0
    recorded = json.loads(RECORD.read_text()) if RECORD.exists() else {}
    rises, falls = compare(recorded, today)
    for folder, kind, was, now in rises:
        print(f"UP    view/{folder} {kind}: {was} → {now}")
    for folder, kind, was, now in falls:
        print(f"down  view/{folder} {kind}: {was} → {now} (record it: tools/ratchet.py --update)")
    width = max(len(f) for f in today)
    print(f"{'':{width}}  " + " ".join(f"{k:>8}" for k in KINDS))
    for folder, totals in today.items():
        print(f"{folder:{width}}  " + " ".join(f"{totals[k]:>8}" for k in KINDS))
    return 1 if rises else 0


if __name__ == "__main__":
    sys.exit(main())
