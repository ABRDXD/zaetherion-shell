"""adapters/dms/DmsIdleMap.js: DMS's idle settings → Z38's four stages, and Stay awake from its session, under Node."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]


def call(expression):
    body = "\n".join(l for l in (ROOT / "adapters/dms/DmsIdleMap.js").read_text().splitlines()
                     if not l.startswith(".pragma"))
    script = body + f"\nprocess.stdout.write(JSON.stringify({expression}));"
    return json.loads(subprocess.run(["node", "-e", script], capture_output=True, text=True, check=True).stdout)


def schedule(settings, on_battery=False):
    return call(f"schedule({json.dumps(json.dumps(settings))}, {json.dumps(on_battery)})")


Z38 = {"acLockTimeout": 150, "fadeToLockGracePeriod": 150, "acMonitorTimeout": 450, "acSuspendTimeout": 600,
       "batteryLockTimeout": 60, "batteryMonitorTimeout": 120, "batterySuspendTimeout": 0}


@unittest.skipUnless(shutil.which("node"), "needs Node")
class IdleMap(unittest.TestCase):
    def test_z38_as_set_on_this_machine(self):
        # Z245: the fade from the lock timeout over the grace period is the dim; the lock lands at its end.
        self.assertEqual(schedule(Z38), [150, 300, 450, 600])

    def test_battery_values_on_battery(self):
        self.assertEqual(schedule(Z38, on_battery=True), [60, 210, 120, 0])

    def test_dms_defaults_are_all_off(self):
        self.assertEqual(schedule({}), [0, 0, 0, 0])

    def test_without_the_fade_there_is_no_dim(self):
        self.assertEqual(schedule({**Z38, "fadeToLockEnabled": False}), [0, 150, 450, 600])

    def test_default_grace_is_five_seconds(self):
        self.assertEqual(schedule({"acLockTimeout": 60}), [60, 65, 0, 0])

    def test_unreadable_settings(self):
        self.assertEqual(call('schedule("{not json", false)'), [0, 0, 0, 0])

    def test_stay_awake(self):
        self.assertTrue(call(f"stayAwake({json.dumps(json.dumps({'idleInhibited': True}))})"))
        self.assertFalse(call('stayAwake("")'))
        self.assertFalse(call(f"stayAwake({json.dumps(json.dumps({'idleInhibited': 'yes'}))})"))


if __name__ == "__main__":
    unittest.main()
