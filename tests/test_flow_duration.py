"""Fluid's timing rule (POLISH_PLAN P3.2): Motion.flowDuration keeps today's value per surface."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import cuetest  # noqa: E402

CHECKS = ("panel.is.unfold", "pane.is.unfold", "notice.is.navigate", "morph.is.today", "host.profile.applies",
          "reduced.is.zero")


class FlowDuration(unittest.TestCase):
    def test_today(self):
        output = cuetest.run("FlowDurationTest.qml", timeout=60)
        self.assertIn("CUE_DONE", output, output[-2000:])
        self.assertEqual([l for l in output.splitlines() if "CUE_FAIL" in l], [])
        for name in CHECKS:
            self.assertIn(f"CUE_PASS {name}", output)
        self.assertFalse([e for e in ("ReferenceError:", "TypeError:") if e in output], output[-2000:])


if __name__ == "__main__":
    unittest.main()
