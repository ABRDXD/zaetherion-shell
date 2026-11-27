"""The menu row (POLISH_PLAN P3.4): flash, then chosen; the skin seam; a menu opening from its origin."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import cuetest  # noqa: E402

CHECKS = ("today.wears.the.wipe", "chosen.at.once", "disabled.never.chosen", "flash.first", "then.chosen.once",
          "reduced.at.once", "skin.seam", "open.from.origin", "open.is.today")


class MenuRow(unittest.TestCase):
    def test_row(self):
        output = cuetest.run("MenuRowTest.qml", timeout=120)
        self.assertIn("CUE_DONE", output, output[-2000:])
        self.assertEqual([l for l in output.splitlines() if "CUE_FAIL" in l], [])
        for name in CHECKS:
            self.assertIn(f"CUE_PASS {name}", output)
        self.assertFalse([e for e in ("ReferenceError:", "TypeError:", "Binding loop") if e in output], output[-2000:])


if __name__ == "__main__":
    unittest.main()
