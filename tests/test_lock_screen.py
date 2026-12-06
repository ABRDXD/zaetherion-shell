"""The lock screen (S7, docs/LOCK.md §5 F8, F12, F13), offscreen with a stand-in host: the deck face (Z253, both
forms since Z255) loads with the field holding the keyboard; it is given the mask length, never the text; Enter hands
the text to the host and clears it; a refusal shows; power runs on the second press; if no face can load a plain card
still asks; no property anywhere in the face ever holds the secret. The real PAM and session lock run in the nested check (tools/lock_nested_check.py)."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

HARNESS = '''import QtQuick
import Quickshell
import qs.view.lock
import qs.view.cues
Scope {
    id: harness
    function say(name, value) { console.log("LOCKS " + JSON.stringify([name, value])); }
    function deep(item, name) {
        if (!item) return null;
        if (item.objectName === name) return item;
        for (const k of Array.from(item.children ?? [])) { const h = deep(k, name); if (h) return h; }
        return null;
    }
    function props(item) {
        const out = [];
        for (const k in item) { try { const v = item[k]; if (typeof v === "string") out.push(v); } catch (e) {} }
        for (const k of Array.from(item.children ?? [])) out.push(...props(k));
        return out;
    }
    QtObject {
        id: host
        property url faceSource: Qt.resolvedUrl("view/lock/PasswordLockFace.qml")
        property bool leaving: false
        property int maskLength: 0
        property int attempts: 0
        property real rejectionMs: -1
        property string notice: ""
        property real holdProgress: 0
        property string wallpaper: ""
        property var track: ({ title: "Low Moon", artist: "Vesper Field", playing: true })
        property real batteryFraction: 0.76
        property var submitted: []
        property bool powerChoice: false
        property var powered: []
        function power(a) { powered = powered.concat([a]); powerChoice = false; }
        function typing(n) { maskLength = n; }
        function submit(s) { submitted = submitted.concat([s.length]); attempts += 1; rejectionMs = 320; }
        function media(a) {}
        function holdStart() {}
        function holdEnd() {}
    }
    QtObject {
        id: broken
        property url faceSource: Qt.resolvedUrl("view/lock/Nope.qml")
        property int maskLength: 3
        property int attempts: 1
        property real rejectionMs: 320
        property string notice: ""
        property real holdProgress: 0
        property string wallpaper: ""
        property var track: null
        property real batteryFraction: -1
        property bool powerChoice: false
        function power(a) {}
        function typing(n) {}
        function submit(s) {}
        function media(a) {}
        function holdStart() {}
        function holdEnd() {}
    }
    FloatingWindow {
        implicitWidth: 1280; implicitHeight: 720; visible: true
        LockScreen { id: screen; anchors.fill: parent; lock: host }
    }
    FloatingWindow {
        implicitWidth: 640; implicitHeight: 360; visible: true
        LockScreen { id: plain; anchors.fill: parent; lock: broken; deckSource: Qt.resolvedUrl("view/lock/Nope.qml") }
    }
    property int step: 0
    Timer {
        interval: 300; running: true; repeat: true
        onTriggered: {
            switch (harness.step++) {
            case 0: break;
            case 1:
                harness.say("faceLoaded", screen.faceLoaded);
                screen.field.forceActiveFocus();
                harness.say("fieldFocus", screen.focus && screen.field.focus);  // active focus needs the active window: nested check
                screen.field.text = "hunter2-secret";
                break;
            case 2: {
                const face = harness.deep(screen, "fluidLock");
                harness.say("maskLength", harness.deep(face, "lockCells").count);
                harness.say("secretInFace", harness.props(face).some(v => v.indexOf("hunter2") >= 0));
                screen.field.accepted();
                break;
            }
            case 3: {
                const face = harness.deep(screen, "fluidLock");
                harness.say("afterEnter", [screen.field.text, host.submitted, face.failed, harness.deep(face, "lockCells").count]);
                harness.say("plainCard", [plain.faceLoaded, harness.deep(plain, "plainCard").visible]);
                if (Quickshell.env("LOCK_SHOT")) screen.grabToImage(r => r.saveToFile(Quickshell.env("LOCK_SHOT")));
                break;
            }
            case 4: {
                const key = harness.deep(screen, "lockPower-powerOff");
                key.clicked();
                harness.say("armed", [host.powered, key.latched]);
                break;
            }
            case 5: {
                harness.deep(screen, "lockPower-powerOff").clicked();
                harness.say("powered", host.powered);
                break;
            }
            case 6: {
                const pull = harness.deep(screen, "clockPull");
                harness.say("noClock", [pull.usable, pull.traveling]);
                // A captured tile at a non-default position on this output.
                screen.frame = { origin: { width: screen.width, height: screen.height,
                    tile: Qt.rect(130, 80, 100, 100), hours: Qt.rect(138, 142, 20, 19),
                    minutes: Qt.rect(164, 142, 21, 19), fill: "black" }, board: { url: "" } };
                Motion.reduced = false;
                harness.deep(screen, "fluidLock").rest();
                host.rejectionMs = -1;
                pull.begin();
                harness.say("atTile", [pull.traveling, pull.hoursFigure.moving.x, pull.minutesFigure.moving.x]);
                break;
            }
            case 7: {
                const pull = harness.deep(screen, "clockPull");
                harness.say("separating", pull.hoursFigure.moving.x < 138 && pull.minutesFigure.moving.x > 164);
                harness.deep(screen, "fluidLock").wake();
                break;
            }
            case 8: {
                const pull = harness.deep(screen, "clockPull");
                harness.say("wakeLanded", [pull.awake, pull.traveling]);
                host.leaving = true;
                break;
            }
            case 9: {
                const pull = harness.deep(screen, "clockPull");
                harness.say("return", [pull.release, pull.traveling, pull.t < 1280]);
                Motion.reduced = true;
                harness.say("reduced", pull.traveling);
                break;
            }
            case 10:
                harness.say("done", true);
                Qt.quit();
            }
        }
    }
}
'''


def run_harness(shot=None):
    from smoke import prepare
    with tempfile.TemporaryDirectory() as tmp:
        env, _, _ = prepare(Path(tmp), HARNESS)
        if shot:
            env["LOCK_SHOT"] = shot
        run = subprocess.run(["qs", "-n", "--no-color", "-p", str(Path(tmp) / "bundle/Harness.qml")], env=env,
                             capture_output=True, text=True, timeout=90)
    output = run.stdout + run.stderr
    return output, {k: v for k, v in (json.loads(line.split("LOCKS ", 1)[1]) for line in output.splitlines() if "LOCKS [" in line)}


@unittest.skipUnless(shutil.which("qs"), "needs Quickshell")
class LockScreenRun(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        import os
        cls.output, cls.said = run_harness(os.environ.get("LOCK_SHOT"))

    def heard(self, name):
        if name not in self.said:
            self.fail(f"the harness never said {name!r}:\n{self.output[-3000:]}")
        return self.said[name]

    def test_the_face_loads_and_the_field_has_the_keyboard(self):
        self.assertTrue(self.heard("faceLoaded"))
        self.assertTrue(self.heard("fieldFocus"))

    def test_the_face_gets_the_length_never_the_secret(self):
        self.assertEqual(self.heard("maskLength"), len("hunter2-secret"))
        self.assertFalse(self.heard("secretInFace"))
        self.assertNotIn("hunter2", self.output)

    def test_enter_hands_it_over_and_a_refusal_shows(self):
        self.assertEqual(self.heard("afterEnter"), ["", [14], True, 0])

    def test_a_face_that_cannot_load_leaves_a_plain_card(self):
        self.assertEqual(self.heard("plainCard"), [False, True])

    def test_power_runs_on_the_second_press(self):
        self.assertEqual(self.heard("armed"), [[], True])
        self.assertEqual(self.heard("powered"), ["poweroff"])

    def test_clock_origins_interrupt_and_authenticated_return(self):
        self.assertEqual(self.heard("noClock"), [False, False])
        self.assertEqual(self.heard("atTile"), [True, 138, 164])
        self.assertTrue(self.heard("separating"))
        self.assertEqual(self.heard("wakeLanded"), [True, False])
        self.assertEqual(self.heard("return"), [1, True, True])
        self.assertFalse(self.heard("reduced"))

    def test_ran_clean(self):
        self.assertTrue(self.heard("done"))
        for problem in ("ReferenceError", "TypeError", "Cannot assign", "is not a type", "Unable to assign"):
            self.assertNotIn(problem, self.output)


if __name__ == "__main__":
    unittest.main()
