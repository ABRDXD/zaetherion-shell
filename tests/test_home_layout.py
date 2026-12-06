"""Home's layout at a small screen's width and at 1920 (tools/cuetest/HomeLayoutTest.qml): owner, 6 Dec 2026, "the home
looks shit when i scroll down" (stacked rows overlapped upkeep and the deck) and "keep a section for my pfp"."""
from pathlib import Path
import shutil
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
class HomeLayout(unittest.TestCase):
    def test_nothing_overlaps_and_the_resident_is_there(self):
        sys.path.insert(0, str(ROOT / "tools"))
        import cuetest
        output = cuetest.run("HomeLayoutTest.qml", timeout=120)
        self.assertIn("CUE_DONE", output, output[-2000:])
        self.assertEqual([line for line in output.splitlines() if "CUE_FAIL" in line], [])
        for form in ("stacked", "middle", "spread"):
            for check in ("rows", "lead", "resident", "strip"):
                self.assertIn(f"CUE_PASS {form}.{check}", output)
        self.assertFalse([e for e in ("ReferenceError:", "TypeError:", "Cannot assign", "Binding loop") if e in output], output[-2000:])


if __name__ == "__main__":
    unittest.main()
