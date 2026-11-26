"""Clock.formatSeconds (view/ui/Clock.qml): m:ss under an hour, h:mm:ss past it with the hours uncapped, so a week's
countdown reads 167:59:59 (owner, 25 Nov), whole seconds and never negative; and Clock.formatAt,
an end time with its day when it isn't today."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from smoke import prepare  # noqa: E402

HARNESS = '''import QtQuick
import Quickshell
import qs.view.ui
ShellRoot {
    Timer {
        interval: 50; running: true
        onTriggered: {
            console.log("FORMAT " + JSON.stringify([0, 59.4, 83, 3599, 3600, 3661, 36000, 604799, 604800, -5]
                .map(s => Clock.formatSeconds(s))));
            const now = new Date(2026, 10, 26, 22, 30);   // Thu 26 Nov 2026, 22:30
            console.log("WHEN " + JSON.stringify([0, 60, 2 * 3600, 26 * 3600, 604799].map(s => Clock.formatAt(now.getTime() + s * 1000, now))));
            Qt.quit();
        }
    }
}
'''


@unittest.skipUnless(shutil.which("qs"), "needs Quickshell")
class FormatSeconds(unittest.TestCase):
    def test_minutes_then_hours(self):
        with tempfile.TemporaryDirectory() as tmp:
            env, _, _ = prepare(Path(tmp), HARNESS)
            run = subprocess.run(["qs", "-n", "--no-color", "-p", str(Path(tmp) / "bundle/Harness.qml")], env=env,
                                 capture_output=True, text=True, timeout=60)
        output = run.stdout + run.stderr
        lines = [line for line in output.splitlines() if "FORMAT [" in line]
        self.assertTrue(lines, output[-2000:])
        self.assertEqual(json.loads(lines[0].split("FORMAT ", 1)[1]),
                         ["0:00", "0:59", "1:23", "59:59", "1:00:00", "1:01:01", "10:00:00", "167:59:59", "168:00:00", "0:00"])
        # Clock.formatAt: today's time alone, then "tomorrow", then the day (a week's countdown ends next Thursday).
        at = [line for line in output.splitlines() if "WHEN [" in line]
        self.assertTrue(at, output[-2000:])
        self.assertEqual(json.loads(at[0].split("WHEN ", 1)[1]),
                         ["22:30", "22:31", "tomorrow 00:30", "Sat 28 Nov 00:30", "Thu 3 Dec 22:29"])


if __name__ == "__main__":
    unittest.main()
