"""KeyedModel (view/ui): a list kept in step with an array by key applies only the differences, so rows that stay
keep their delegate (and the list its place), and order, updates, moves and duplicate keys come out right."""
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
    id: root
    FixtureAdapter { id: fixture }
    function say(name, ok, got) { console.log((ok ? "KM_PASS " : "KM_FAIL ") + name + " " + JSON.stringify(got ?? null)); }
    property int made: 0
    property var list: [{ id: "a", v: 1 }, { id: "b", v: 1 }, { id: "c", v: 1 }]
    function ids() { const out = []; for (let i = 0; i < keyed.count; i++) out.push(keyed.get(i).modelData.id); return out.join(""); }
    FloatingWindow {
        implicitWidth: 200; implicitHeight: 400
        ListView {
            id: view
            anchors.fill: parent
            model: KeyedModel { id: keyed; source: root.list }
            add: ListArrive {}
            remove: ListLeave {}
            displaced: ListShift {}
            delegate: Item {
                required property var modelData
                width: 200; height: 20
                Component.onCompleted: root.made++
            }
        }
    }
    property int step: 0
    Timer {
        interval: 300; repeat: true; running: true
        onTriggered: {
            switch (root.step++) {
            case 0:
                Design.source = fixture.palette;
                root.say("first fill", root.ids() === "abc" && root.made === 3, [root.ids(), root.made]);
                view.currentIndex = 2;
                root.list = [{ id: "a", v: 1 }, { id: "c", v: 1 }, { id: "d", v: 1 }];
                root.say("only the differences", root.ids() === "acd", root.ids());
                break;
            case 1:
                root.say("rows that stay keep their delegate", root.made === 4, root.made);
                root.say("the list keeps its place", view.currentIndex === 1 && view.currentItem.modelData.id === "c", view.currentIndex);
                root.list = [{ id: "d", v: 1 }, { id: "a", v: 2 }, { id: "c", v: 1 }];
                root.say("moves and updates", root.ids() === "dac" && keyed.get(1).modelData.v === 2, [root.ids(), keyed.get(1).modelData.v]);
                root.list = [{ id: "x" }, { id: "x" }, { id: "y" }];
                root.say("duplicate keys", root.ids() === "xxy" && keyed.count === 3, root.ids());
                root.list = null;
                root.say("nothing", keyed.count === 0, keyed.count);
                console.log("KM_DONE"); Qt.quit();
            }
        }
    }
}
'''
CHECKS = ("first fill", "only the differences", "rows that stay keep their delegate", "the list keeps its place",
          "moves and updates", "duplicate keys", "nothing")


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
class KeyedModelTests(unittest.TestCase):
    def test_model(self):
        with tempfile.TemporaryDirectory(prefix="zaetherion-keyed-") as tmp:
            base = Path(tmp)
            env, _, _ = prepare(base, HARNESS)
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env.update(XDG_RUNTIME_DIR=str(runtime))
            run = subprocess.run(["qs", "--no-color", "--log-rules", "qml.debug=true", "-p", env["FART_VIEW_ENTRY"]],
                                 env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=30)
        out = run.stdout + run.stderr
        self.assertIn("KM_DONE", out, out[-2000:])
        self.assertNotIn("KM_FAIL", out, "\n".join(l for l in out.splitlines() if "KM_" in l))
        for name in CHECKS:
            self.assertIn("KM_PASS " + name + " ", out)


if __name__ == "__main__":
    unittest.main()
