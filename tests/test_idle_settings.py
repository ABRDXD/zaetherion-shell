"""Settings › Idle (Z245): Astra's page (IdleSettingsTest) and its host wiring (IdleSectionTest)."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import cuetest  # noqa: E402

SECTION = ("active.counts.from.dim", "quiet.200s.waits.for.lock", "media.holds.the.reading", "release.reads.again",
           "timers.off.no.reading", "an.off.stage.is.skipped", "stay.awake.goes.to.the.host", "stay.awake.holds")


class IdleSettings(unittest.TestCase):
    def run_cue(self, name):
        output = cuetest.run(name, timeout=120)
        self.assertIn("CUE_DONE", output, output[-2000:])
        self.assertEqual([l for l in output.splitlines() if "CUE_FAIL" in l], [])
        self.assertFalse([e for e in ("ReferenceError:", "TypeError:", "Binding loop") if e in output], output[-2000:])
        return output

    def test_the_page(self):
        output = self.run_cue("IdleSettingsTest.qml")
        self.assertGreaterEqual(output.count("CUE_PASS"), 24)

    def test_the_host_wiring(self):
        output = self.run_cue("IdleSectionTest.qml")
        for name in SECTION:
            self.assertIn(f"CUE_PASS {name}", output)


if __name__ == "__main__":
    unittest.main()
