"""Angular desktop notes (Z245) on the desk: Astra's face shows only in Angular and only with entries from the host
(null hides it, an empty list is the empty collection); a click turns to the next entry with the margin sweep."""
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
import QtTest
import Quickshell
import qs.adapters.fixture
import qs.view.cues
import qs.view.ui
import qs.view.widgets
ShellRoot {
    id: root
    FixtureAdapter { id: fixture }
    function say(name, value) { console.log("NOTES " + JSON.stringify([name, value])); }
    function face(stage) { return stage.children.find(k => k.objectName === "desktopNotes")?.item ?? null; }
    readonly property var entries: [{ id: "a", title: "Studio list", body: "Strings, rosin" },
                                    { id: "b", title: "Binding notes", body: "Glue at noon" }]
    FloatingWindow {
        id: window
        implicitWidth: 1920; implicitHeight: 1080
        DesktopStage { id: desk; anchors.fill: parent; notes: root.entries }
        DesktopStage { id: empty; anchors.fill: parent; notes: [] }
        DesktopStage { id: none; anchors.fill: parent }
    }
    TestEvent { id: input }
    Component.onCompleted: { Design.source = fixture.palette; Design.form = "angular"; }
    Timer {
        interval: 400; running: true
        onTriggered: {
            const f = root.face(desk);
            root.say("shown", [!!f, f?.note?.title, f?.note?.ordinal, f?.note?.count, [!!root.face(empty), root.face(empty)?.note ?? null],
                               !!root.face(none), [desk.notesRect.x, desk.notesRect.y, desk.notesRect.width, desk.notesRect.height]]);
            input.mouseClick(f, f.width / 2, f.height / 2, Qt.LeftButton, Qt.NoModifier, 0);
            root.say("turned", [desk.note.title, f.moving]);
            desk.noteIndex++;
            root.say("wraps", desk.note.ordinal);
            Design.form = "fluid";
            Qt.callLater(() => { root.say("fluid", !!root.face(desk)); Qt.quit(); });
        }
    }
}
'''


@unittest.skipUnless(shutil.which("qs"), "needs Quickshell")
class DesktopNotes(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with tempfile.TemporaryDirectory() as tmp:
            env, _, _ = prepare(Path(tmp), HARNESS)
            run = subprocess.run(["qs", "-n", "--no-color", "-p", str(Path(tmp) / "bundle/Harness.qml")], env=env,
                                 capture_output=True, text=True, timeout=60)
        cls.output = run.stdout + run.stderr
        cls.said = dict(json.loads(line.split("NOTES ", 1)[1]) for line in cls.output.splitlines() if "NOTES [" in line)

    def heard(self, name):
        if name not in self.said:
            self.fail(f"the harness never said {name!r}:\n{self.output[-3000:]}")
        return self.said[name]

    def test_shown_with_entries_only(self):
        shown, title, ordinal, count, empty, none, rect = self.heard("shown")
        self.assertEqual([shown, title, ordinal, count], [True, "Studio list", 1, 2])
        self.assertEqual(empty, [True, None])  # the empty collection, not hidden
        self.assertFalse(none)
        x, y, w, h = rect
        self.assertGreater(x, 1276)  # right of the island
        self.assertGreater(y, 40)  # under the 40 px band
        self.assertAlmostEqual(h / w, 178 / 338, places=3)

    def test_click_turns_with_the_sweep_and_wraps(self):
        self.assertEqual(self.heard("turned"), ["Binding notes", True])
        self.assertEqual(self.heard("wraps"), 1)

    def test_angular_only_and_clean(self):
        self.assertFalse(self.heard("fluid"))
        for problem in ("ReferenceError", "TypeError", "Binding loop", "Unable to assign", "is not a type"):
            self.assertNotIn(problem, self.output)


if __name__ == "__main__":
    unittest.main()
