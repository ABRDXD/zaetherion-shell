"""The desktop music widget (Z245): Astra's face on the desktop stage, fed from the host's player and lyrics."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import cuetest  # noqa: E402

CHECKS = ("no.player.no.widget", "a.short.clip.is.not.music", "no.title.is.not.music", "a.stream.is.music", "a.player.shows.it", "leases.while.playing", "under.the.clock.at.its.ratio",
          "first.line.lands", "next.line.sweeps", "a.jump.lands.directly", "paused.rests.the.spectrum",
          "reduced.motion.lands.directly", "player.gone.releases.all")


class DesktopMusic(unittest.TestCase):
    def test_desktop_music(self):
        output = cuetest.run("DesktopMusicTest.qml", timeout=120)
        self.assertIn("CUE_DONE", output, output[-2000:])
        self.assertEqual([l for l in output.splitlines() if "CUE_FAIL" in l], [])
        for name in CHECKS:
            self.assertIn(f"CUE_PASS {name}", output)
        self.assertFalse([e for e in ("ReferenceError:", "TypeError:", "Binding loop") if e in output], output[-2000:])


if __name__ == "__main__":
    unittest.main()
