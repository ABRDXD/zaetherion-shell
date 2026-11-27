"""Offcut's auto ink reads its own screen's wallpaper (B's 26 Nov note): under DMS's one-wallpaper-per-screen mode
each screen's desktop stage gets that screen's picture from the host; otherwise the core's applied one.
Also adapters/dms/DmsWallpaperMap.js's byScreen under Node."""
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
import qs.view.widgets
Scope {
    id: harness
    function say(name, value) { console.log("WALL " + JSON.stringify([name, value])); }
    readonly property string screen: Quickshell.screens[0]?.name ?? ""
    QtObject {
        id: spaces
        property var workspaces: [{ id: "1", monitor: harness.screen, active: true, windowCount: 0 }]
    }
    QtObject {
        id: core
        property var wallpaperData: ({ applied: "/w/core.jpg" })
        property var widgetsData: ({ layout: "Default", layouts: ["Default"], columns: 12, shown: true,
            monitors: ({}), defaults: { clock: { column: 2, span: 8, y: 0.42, angle: 0 } },
            face: { spacing: "original", date: "full", hours: 24, ink: "auto" } })
    }
    QtObject {
        id: host
        property var byScreen: ({})
    }
    DesktopWidgets { id: desktop; fixture: true; workspaces: spaces; core: core; hostWallpaper: host }
    Timer {
        interval: 300; running: true; repeat: true
        property int step: 0
        onTriggered: {
            const stage = desktop.stages[0] ?? null;
            switch (step++) {
            case 0: break;
            case 1:
                harness.say("one picture for all", stage?.wallpaper ?? null);
                host.byScreen = { [harness.screen]: "/w/own.jpg", "elsewhere": "/w/other.jpg" };
                break;
            case 2:
                harness.say("its own picture", stage?.wallpaper ?? null);
                host.byScreen = { "elsewhere": "/w/other.jpg" };
                break;
            case 3:
                harness.say("not listed", stage?.wallpaper ?? null);
                Qt.quit();
            }
        }
    }
}
'''


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
class PerScreenWallpaper(unittest.TestCase):
    def test_each_screen_inks_against_its_own_picture(self):
        from smoke import prepare
        with tempfile.TemporaryDirectory() as tmp:
            env, _, _ = prepare(Path(tmp), HARNESS)
            run = subprocess.run(["qs", "-n", "--no-color", "-p", str(Path(tmp) / "bundle/Harness.qml")], env=env,
                                 capture_output=True, text=True, timeout=60)
        output = run.stdout + run.stderr
        seen = dict(json.loads(line.split("WALL ", 1)[1]) for line in output.splitlines() if "WALL [" in line)
        self.assertEqual(seen, {"one picture for all": "/w/core.jpg", "its own picture": "/w/own.jpg",
                                "not listed": "/w/core.jpg"}, output[-2000:])
        for error in ("ReferenceError", "TypeError"):
            self.assertNotIn(error, output, output[-2000:])


def by_screen(text):
    body = "\n".join(l for l in (ROOT / "adapters/dms/DmsWallpaperMap.js").read_text().splitlines()
                     if not l.startswith(".pragma"))
    script = body + f"\nprocess.stdout.write(JSON.stringify(byScreen({json.dumps(text)})));"
    return json.loads(subprocess.run(["node", "-e", script], capture_output=True, text=True, check=True).stdout)


@unittest.skipUnless(shutil.which("node"), "needs Node")
class ByScreen(unittest.TestCase):
    def test_per_screen_on(self):
        data = {"wallpaperPath": "/w/rain.jpg", "perMonitorWallpaper": True,
                "monitorWallpapers": {"eDP-1": "/w/a.jpg", "HDMI-A-1": "/w/b.jpg", "DP-2": "#101010", "DP-3": 4}}
        self.assertEqual(by_screen(json.dumps(data)), {"eDP-1": "/w/a.jpg", "HDMI-A-1": "/w/b.jpg"})

    def test_one_picture_for_all_or_broken(self):
        for text in (json.dumps({"wallpaperPath": "/w/rain.jpg", "monitorWallpapers": {"eDP-1": "/w/a.jpg"}}),
                     json.dumps({"perMonitorWallpaper": True, "monitorWallpapers": ["x"]}),
                     json.dumps({"perMonitorWallpaper": True}), "[]", "not json", ""):
            with self.subTest(text=text):
                self.assertEqual(by_screen(text), {})


if __name__ == "__main__":
    unittest.main()
