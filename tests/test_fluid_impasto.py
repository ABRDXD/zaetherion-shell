"""The attached island must reverse in place without stranding focus or a media lease."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(shutil.which("qs"), "Quickshell required")
class FluidIsland(unittest.TestCase):
    def test_input_and_reversal(self):
        with tempfile.TemporaryDirectory() as output:
            result = subprocess.run(
                [ROOT/"tools/fluid-impasto/preview", "--mode", "check", "--output", output],
                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=40)
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertIn("FLUID_DONE", result.stdout)
        for error in ("FLUID_FAIL", "TypeError", "ReferenceError", "Binding loop", "Unable to assign"):
            self.assertNotIn(error, result.stdout)


DESK = '''import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.view.ui
import qs.view.widgets
ShellRoot {
    id: root
    FixtureAdapter { id: fixture }
    function say(name, value) { console.log("DESK " + JSON.stringify([name, value])); }
    function state() {
        return [!!desk.children.find(k => k.objectName === "impastoDesktop")?.item, desk.clock.visible,
                !!desk.children.find(k => k.objectName === "desktopMusic")?.active];
    }
    FloatingWindow {
        implicitWidth: 1920; implicitHeight: 1080
        DesktopStage { id: desk; anchors.fill: parent; host: fixture; media: fixture.media; lyrics: fixture.lyrics }
        DesktopStage { id: bare; anchors.fill: parent }
    }
    Component.onCompleted: { Design.source = fixture.palette; Design.form = "fluid"; }
    Timer {
        interval: 400; running: true
        onTriggered: {
            root.say("fluid", root.state());
            // Clock pull's origin on the Fluid board: the tile's own digits, hours left of minutes, both inside the tile.
            const o = desk.lockOrigin();
            const inside = r => r.x >= o.tile.x && r.x + r.width <= o.tile.x + o.tile.width
                && r.y >= o.tile.y && r.y + r.height <= o.tile.y + o.tile.height;
            root.say("origin", o ? [o.digits.join(":") === Qt.formatTime(new Date(), "HH:mm"),
                                     o.hours.x + o.hours.width <= o.minutes.x, inside(o.hours), inside(o.minutes)] : null);
            root.say("no host", [!!bare.children.find(k => k.objectName === "impastoDesktop")?.item, bare.clock.visible]);
            Design.form = "angular";
            Qt.callLater(() => { root.say("angular", root.state()); Qt.quit(); });
        }
    }
}
'''


@unittest.skipUnless(shutil.which("qs"), "Quickshell required")
class FluidDesk(unittest.TestCase):
    """Fluid with a host draws Impasto's board instead of the clock and music card; Angular keeps its own."""

    def test_board_only_in_fluid(self):
        import json
        import sys
        sys.path.insert(0, str(ROOT / "tools"))
        from smoke import prepare
        with tempfile.TemporaryDirectory() as tmp:
            env, _, _ = prepare(Path(tmp), DESK)
            run = subprocess.run(["qs", "-n", "--no-color", "-p", str(Path(tmp) / "bundle/Harness.qml")], env=env,
                                 capture_output=True, text=True, timeout=60)
        output = run.stdout + run.stderr
        said = dict(json.loads(line.split("DESK ", 1)[1]) for line in output.splitlines() if "DESK [" in line)
        self.assertEqual(said.get("fluid"), [True, False, False], output[-3000:])
        self.assertEqual(said.get("no host"), [False, True], output[-3000:])
        self.assertEqual(said.get("origin"), [True, True, True, True], output[-3000:])
        self.assertEqual(said.get("angular")[:2], [False, True], output[-3000:])
        for problem in ("ReferenceError", "TypeError", "Binding loop", "Unable to assign", "is not a type"):
            self.assertNotIn(problem, output)
