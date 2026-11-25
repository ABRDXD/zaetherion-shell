"""Keyboard room switches take the short path (Z233): no flight through the orbit, the room slides in along the
index on Motion's step role, and a burst of keys lands on the last room. Clicks and the orbit still fly."""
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
import qs.core.client
import qs.view.cues
import qs.view.shell
import qs.view.ui
Scope {
    id: root
    CoreClient { id: core }
    FixtureAdapter { id: fixture }
    ShellContext { id: context; panelOpen: true; core: core }
    function say(name, ok, got) { console.log((ok ? "KEY_PASS " : "KEY_FAIL ") + name + " " + JSON.stringify(got ?? null)); }
    Component.onCompleted: { Host.adapter = fixture; Design.source = fixture.palette; }
    FloatingWindow {
        implicitWidth: 1360; implicitHeight: 860; visible: true
        Shell { id: dashboard; anchors.fill: parent; host: fixture; shell: context; core: core }
    }
    property int step: 0
    property double t0: 0
    property real flewMax: 0
    property real arrivedAt: -1
    FrameAnimation {
        running: root.t0 > 0
        onTriggered: {
            if (Motion.activeNames.includes("orbit.transfer")) root.flewMax = 1;
            if (root.arrivedAt < 0 && dashboard.loadedPage === dashboard.currentPage && !Motion.activeNames.includes("shell.entrance")
                && Date.now() - root.t0 > 20) root.arrivedAt = Date.now() - root.t0;
        }
    }
    Timer {
        interval: 1500; repeat: true; running: true
        onTriggered: {
            switch (root.step++) {
            case 0:
                root.t0 = Date.now(); root.flewMax = 0; root.arrivedAt = -1;
                dashboard.navigate("media", "key");
                root.say("down the index rises from below", dashboard.stepDirection === 1, dashboard.stepDirection);
                break;
            case 1:
                root.say("no flight", root.flewMax === 0, Motion.activeNames);
                root.say("arrives quickly", dashboard.currentPage === "media" && root.arrivedAt > 0 && root.arrivedAt < 600, root.arrivedAt);
                dashboard.stepRoom(-1);
                root.say("up the index drops from above", dashboard.stepDirection === -1 && dashboard.currentPage === "home", [dashboard.stepDirection, dashboard.currentPage]);
                break;
            case 2:
                // A burst of keys: each retargets; it lands on the last one.
                dashboard.stepRoom(1); dashboard.stepRoom(1); dashboard.stepRoom(1);
                break;
            case 3:
                root.say("a burst lands on the last room", dashboard.currentPage === dashboard.navigationPages[3].id
                    && dashboard.loadedPage === dashboard.currentPage, [dashboard.currentPage, dashboard.loadedPage]);
                root.t0 = Date.now(); root.flewMax = 0;
                dashboard.navigate("home");
                root.say("a click is not a step", dashboard.stepDirection === 0, dashboard.stepDirection);
                break;
            case 4:
                root.say("a click still flies", root.flewMax === 1, null);
                console.log("KEY_DONE"); Qt.quit();
            }
        }
    }
}
'''
CHECKS = ("down the index rises from below", "no flight", "arrives quickly", "up the index drops from above",
          "a burst lands on the last room", "a click is not a step", "a click still flies")


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
class KeyboardSwitch(unittest.TestCase):
    def test_short_path(self):
        with tempfile.TemporaryDirectory(prefix="zaetherion-key-switch-") as tmp:
            base = Path(tmp)
            env, _, _ = prepare(base, HARNESS)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env.update(XDG_RUNTIME_DIR=str(runtime))
            run = subprocess.run(["qs", "--no-color", "--log-rules", "qml.debug=true", "-p", env["FART_VIEW_ENTRY"]],
                                 env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60)
        out = run.stdout + run.stderr
        self.assertIn("KEY_DONE", out, out[-3000:])
        self.assertNotIn("KEY_FAIL", out, "\n".join(l for l in out.splitlines() if "KEY_" in l))
        for name in CHECKS:
            self.assertIn("KEY_PASS " + name + " ", out)
        for error in ("TypeError", "ReferenceError", "Binding loop"):
            self.assertNotIn(error, out)


if __name__ == "__main__":
    unittest.main()
