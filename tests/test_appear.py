"""The appear part (POLISH_PLAN P3.3, view/ui/Appear.qml; Z247 carry): present at once, arrives over its verb duration
and reports itself while it moves, rises from its distance, leaves quicker than it came, and settles at once under
reduced motion. "Arrived" is the end of its run (with weight, opacity reaches 1 well before it has landed)."""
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
import qs.adapters.fixture
import qs.view.cues
import qs.view.ui
ShellRoot {
    id: root
    FixtureAdapter { id: fixture }
    function say(name, ok, got) { console.log((ok ? "APPEAR_PASS " : "APPEAR_FAIL ") + name + " " + JSON.stringify(got ?? null)); }
    property double t0: 0
    property int step: 0
    property real arrivedAt: -1
    property real leftAt: -1
    FloatingWindow { implicitWidth: 100; implicitHeight: 100; Item { id: scene; anchors.fill: parent } }
    Appear { id: a; scope: scene; name: "test.appear" }
    Component.onCompleted: { Design.source = fixture.palette; Design.form = "fluid"; }
    FrameAnimation {
        running: true
        onTriggered: {
            if (root.t0 && a.shown && a.cue.value === 1 && root.arrivedAt < 0) root.arrivedAt = Date.now() - root.t0;
            if (root.t0 && !a.shown && a.cue.value === 0 && root.leftAt < 0) root.leftAt = Date.now() - root.t0;
        }
    }
    Timer {
        interval: 700; repeat: true; running: true  // room for a loaded suite run; arrival is checked against its own clock
        onTriggered: {
            switch (root.step++) {
            case 0:
                root.say("hidden at rest", !a.present && a.value === 0, a.value);
                root.t0 = Date.now(); a.shown = true;
                root.say("present at once", a.present, null);
                Qt.callLater(() => root.say("reports while moving", Motion.activeNames.includes("test.appear"), Motion.activeNames));
                root.say("rises in fluid", Math.abs(a.shift.y - (a.speaking ? a.distance : Motion.roles.navigate.travel)) < 0.5, a.shift.y);
                break;
            case 1:
                root.say("arrives on its duration", a.value === 1 && a.shift.y === 0 && root.arrivedAt > 0
                    && root.arrivedAt < a.enter + 200, [root.arrivedAt, a.enter]);
                root.say("settled reports nothing", !Motion.activeNames.includes("test.appear"), Motion.activeNames);
                root.t0 = Date.now(); a.shown = false;
                root.say("present while leaving", a.present, null);
                break;
            case 2:
                root.say("leaves quicker", !a.present && root.leftAt > 0 && root.leftAt < root.arrivedAt + 10, [root.leftAt, root.arrivedAt]);
                Motion.reduced = true; a.shown = true;
                root.say("reduced settles at once", a.value === 1, a.value);
                Motion.reduced = false;
                console.log("APPEAR_DONE"); Qt.quit();
            }
        }
    }
}
'''
CHECKS = ("hidden at rest", "present at once", "reports while moving", "rises in fluid", "arrives on its duration",
          "settled reports nothing", "present while leaving", "leaves quicker", "reduced settles at once")


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
class AppearPart(unittest.TestCase):
    def test_part(self):
        with tempfile.TemporaryDirectory(prefix="zaetherion-appear-") as tmp:
            base = Path(tmp)
            env, _, _ = prepare(base, HARNESS)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env.update(XDG_RUNTIME_DIR=str(runtime))
            run = subprocess.run(["qs", "--no-color", "--log-rules", "qml.debug=true", "-p", env["FART_VIEW_ENTRY"]],
                                 env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=30)
        out = run.stdout + run.stderr
        self.assertIn("APPEAR_DONE", out, out[-2000:])
        self.assertNotIn("APPEAR_FAIL", out, "\n".join(l for l in out.splitlines() if "APPEAR_" in l))
        for name in CHECKS:
            self.assertIn("APPEAR_PASS " + name + " ", out)


if __name__ == "__main__":
    unittest.main()
