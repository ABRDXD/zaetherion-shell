"""The state rule (POLISH_PLAN P3.1, Design.stateOf / reachOf / focused): one state shows, highest first; a control's
fill goes as far as its furthest live state; disabled controls don't react; previewState forces a state."""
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
import qs.view.ui
ShellRoot {
    FixtureAdapter { id: fixture }
    function say(name, ok, got) { console.log((ok ? "RULE_PASS " : "RULE_FAIL ") + name + " " + JSON.stringify(got)); }
    Component.onCompleted: Design.source = fixture.palette
    Timer { interval: 100; running: true; onTriggered: run() }
    function run() {
        const c = (more) => Object.assign({ enabled: true, hovered: false, down: false, pressed: false,
                                            activeFocus: false, dragging: false, previewState: "" }, more);
        say("rest", Design.stateOf(c({})) === "rest" && Design.reachOf(c({})) === 0, Design.stateOf(c({})));
        say("hover", Design.stateOf(c({ hovered: true })) === "hover" && Design.reachOf(c({ hovered: true })) === Design.reach.hover, 0);
        say("press beats focus and hover", Design.stateOf(c({ hovered: true, activeFocus: true, down: true })) === "press", 0);
        say("drag beats press", Design.stateOf(c({ dragging: true, down: true })) === "drag", 0);
        say("focus beats hover, reach is the furthest", Design.stateOf(c({ hovered: true, activeFocus: true })) === "focus"
            && Design.reachOf(c({ hovered: true, activeFocus: true })) === Math.max(Design.reach.focus, Design.reach.hover), 0);
        say("focused", Design.focused(c({ activeFocus: true, hovered: true })) && !Design.focused(c({ hovered: true })), 0);
        say("disabled doesn't react", Design.stateOf(c({ enabled: false, hovered: true, down: true })) === "disabled"
            && Design.reachOf(c({ enabled: false, hovered: true })) === 0, 0);
        say("preview forces a state", Design.stateOf(c({ previewState: "hover" })) === "hover"
            && Design.stateOf(c({ previewState: "rest", hovered: true })) === "rest", 0);
        say("no control", Design.stateOf(null) === "rest" && Design.reachOf(null) === 0, 0);
        console.log("RULE_DONE");
        Qt.quit();
    }
}
'''
CHECKS = ("rest", "hover", "press beats focus and hover", "drag beats press", "focus beats hover, reach is the furthest",
          "focused", "disabled doesn't react", "preview forces a state", "no control")


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
class StateRule(unittest.TestCase):
    def test_rule(self):
        with tempfile.TemporaryDirectory(prefix="zaetherion-state-") as tmp:
            base = Path(tmp)
            env, _, _ = prepare(base, HARNESS)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env.update(XDG_RUNTIME_DIR=str(runtime))
            run = subprocess.run(["qs", "--no-color", "--log-rules", "qml.debug=true", "-p", env["FART_VIEW_ENTRY"]],
                                 env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=30)
        out = run.stdout + run.stderr
        self.assertIn("RULE_DONE", out, out[-2000:])
        self.assertNotIn("RULE_FAIL", out, out[-2000:])
        for name in CHECKS:
            self.assertIn("RULE_PASS " + name + " ", out)


if __name__ == "__main__":
    unittest.main()
