"""The literal ratchet (POLISH_PLAN P2.2): hard-coded motion and look values per view folder may only fall."""
import json
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import ratchet  # noqa: E402


class Ratchet(unittest.TestCase):
    def test_no_count_goes_up(self):
        recorded = json.loads(ratchet.RECORD.read_text())
        rises, falls = ratchet.compare(recorded, ratchet.count())
        if falls:
            print("ratchet: counts fell; record them with tools/ratchet.py --update:",
                  ", ".join(f"view/{f} {k} {a}→{b}" for f, k, a, b in falls), file=sys.stderr)
        self.assertEqual(rises, [], "new literals: take the value from a Design / Motion role, "
                         "or give it a `// scale: <why>` reason on its line")

    def test_every_folder_is_recorded(self):
        recorded = json.loads(ratchet.RECORD.read_text())
        self.assertEqual(sorted(recorded), [f.name for f in ratchet.folders()])

    def test_the_patterns_see_what_they_should(self):
        line = lambda text: {k: len(p.findall(ratchet.COMMENT.sub("", text))) for k, p in ratchet.KINDS.items()}
        self.assertEqual(line('NumberAnimation { duration: 220; easing.type: Easing.OutCubic }'),
                         dict(duration=1, easing=1, colour=0, spacing=0, alpha=0, family=0))
        self.assertEqual(line('color: Qt.alpha(Design.accent, 0.35); border.color: "#373147"'),
                         dict(duration=0, easing=0, colour=1, spacing=0, alpha=1, family=0))
        self.assertEqual(line('spacing: 10; anchors.leftMargin: 2; topPadding: 1; font.family: "Noto Sans"'),
                         dict(duration=0, easing=0, colour=0, spacing=2, alpha=0, family=1))
        self.assertEqual(line('enter: Motion.scaled(180); exit: Motion.scaled(root.ms)'),
                         dict(duration=1, easing=0, colour=0, spacing=0, alpha=0, family=0))
        self.assertEqual(line('duration: Motion.swap  // was duration: 180, "#ffffff"'),
                         dict(duration=0, easing=0, colour=0, spacing=0, alpha=0, family=0))


if __name__ == "__main__":
    unittest.main()
