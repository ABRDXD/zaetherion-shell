"""The palette's grain (owner, 6 Dec 2026: "add a grain texture to really sell it"): Sumi carries the lock's 0.14,
normalize keeps only a sane strength, Design and PaletteGrain follow it (tools/cuetest/GrainTest.qml), and the panel
and the bare desktop lay it."""
from pathlib import Path
import shutil
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from core.palette_catalog import SUMI, normalize  # noqa: E402


class PaletteGrain(unittest.TestCase):
    def test_sumi_carries_the_locks_grain_and_normalize_keeps_only_a_sane_one(self):
        self.assertEqual(normalize(SUMI)["grain"], 0.14)
        for bad in (0, -0.1, 0.5, True, "0.1", None):
            self.assertNotIn("grain", normalize(dict(SUMI, grain=bad)), bad)
        # Depth: Sumi raises its surfaces fully; past 1 or not a number, none.
        self.assertEqual(normalize(SUMI)["relief"], 1.0)
        for bad in (0, 1.5, False, "1"):
            self.assertNotIn("relief", normalize(dict(SUMI, relief=bad)), bad)

    def test_captures_get_the_textures_too(self):
        # tools/shots.py once dropped `relief`, so the depth was never in the captures the owner judged.
        sys.path.insert(0, str(ROOT / "tools"))
        from shots import preset_colors
        colours = preset_colors("zaetherion:sumi")
        self.assertEqual((colours.get("grain"), colours.get("relief")), (0.14, 1.0))

    def test_the_panel_and_the_desktop_lay_it(self):
        self.assertIn("PaletteFinish", (ROOT / "view/shell/PanelBody.qml").read_text())
        self.assertIn("PaletteFinish", (ROOT / "view/widgets/DesktopLayer.qml").read_text())
        self.assertIn("PaletteGrain", (ROOT / "view/strata/PaletteFinish.qml").read_text())

    @unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
    def test_design_and_the_grain_follow_the_palette(self):
        sys.path.insert(0, str(ROOT / "tools"))
        import cuetest
        output = cuetest.run("GrainTest.qml", timeout=120)
        self.assertIn("CUE_DONE", output, output[-2000:])
        self.assertEqual([line for line in output.splitlines() if "CUE_FAIL" in line], [])
        for check in ("grain.follows", "grain.software", "grain.clamped", "grain.absent", "relief.raised", "relief.lit", "relief.absent",
                      "relief.flat", "relief.sink", "tilt.toward", "tilt.big", "tilt.flat", "tilt.rest"):
            self.assertIn(f"CUE_PASS {check}", output)
        self.assertFalse([e for e in ("ReferenceError:", "TypeError:", "Cannot assign", "Binding loop") if e in output], output[-2000:])


if __name__ == "__main__":
    unittest.main()
