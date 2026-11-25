"""The one contrast rule (audit S2): view/ui/Contrast.js agrees with the core's lift (core/palette_catalog.py)."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from core import palette_catalog  # noqa: E402

PAIRS = [("#4c4f69", ["#eff1f5", "#ccd0da"]), ("#89b4fa", ["#1e1e2e"]), ("#7287fd", ["#eff1f5", "#e6e9ef"]),
         ("#eff1f5", ["#7287fd"]), ("#1e1e2e", ["#89b4fa"]), ("#ffcc00", ["#ffffff"]), ("#777777", ["#000000", "#ffffff"])]


def node(script: str):
    run = subprocess.run(["node", "-e", script], capture_output=True, text=True, timeout=30, cwd=ROOT)
    if run.returncode:
        raise AssertionError(run.stderr)
    return json.loads(run.stdout)


@unittest.skipUnless(shutil.which("node"), "needs Node")
class ContrastRule(unittest.TestCase):
    def setUp(self):
        self.lib = (ROOT / "view/ui/Contrast.js").read_text().replace(".pragma library", "")

    def test_readable_matches_the_core(self):
        said = node(self.lib + f"console.log(JSON.stringify({json.dumps(PAIRS)}.map(p => readable(p[0], p[1]))));")
        self.assertEqual(said, [palette_catalog.readable(fg, tuple(grounds)) for fg, grounds in PAIRS])

    def test_contrast_matches_the_core(self):
        said = node(self.lib + f"console.log(JSON.stringify({json.dumps(PAIRS)}.map(p => contrast(p[0], p[1][0]))));")
        for value, (fg, grounds) in zip(said, PAIRS):
            self.assertAlmostEqual(value, palette_catalog.contrast(fg, grounds[0]), places=9)

    def test_ink_on_picks_the_better_ink_and_lifts_it(self):
        said = node(self.lib + '''console.log(JSON.stringify([inkOn("#7287fd", "#eff1f5", "#4c4f69"),
            inkOn("#1e1e2e", "#11111b", "#cdd6f4"), contrast(inkOn("#888888", "#777777", "#999999"), "#888888") >= 4.5,
            readable({ r: 1, g: 1, b: 1 }, "#000000")]));''')
        # Latte's text on its lavender is only about 3:1, so the darker ink is lifted toward black.
        self.assertEqual(said[:2], ["#29292a", "#cdd6f4"])
        self.assertTrue(said[2])
        self.assertEqual(said[3], "#ffffff")


if __name__ == "__main__":
    unittest.main()
