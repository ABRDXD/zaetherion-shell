"""TeXImage (STUDENT_PLAN S2): the picture when the core renders it, the source as typed on one line otherwise."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import cuetest  # noqa: E402

CHECKS = ("no.core.shows.the.source", "asks.in.the.ink", "ready.shows.the.picture", "failed.shows.the.source",
          "empty.takes.no.room", "devanagari.line.kept", "stale.answer.ignored")


class TeXImage(unittest.TestCase):
    def test_tex_image(self):
        output = cuetest.run("TeXImageTest.qml", timeout=120)
        self.assertIn("CUE_DONE", output, output[-2000:])
        self.assertEqual([l for l in output.splitlines() if "CUE_FAIL" in l], [])
        for name in CHECKS:
            self.assertIn(f"CUE_PASS {name}", output)
        self.assertFalse([e for e in ("ReferenceError:", "TypeError:", "Binding loop") if e in output], output[-2000:])


if __name__ == "__main__":
    unittest.main()
