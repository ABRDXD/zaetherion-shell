"""view/fluid/impasto/dock/Shelf.js: Impasto's DockService and Dock arithmetic (Z250), under Node."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]
APPS = [
    {"id": "firefox", "name": "Firefox", "icon": "/i/firefox.svg", "exec": "/usr/lib/firefox/firefox %u"},
    {"id": "org.gnome.Nautilus", "name": "Files", "icon": "/i/files.svg", "exec": "nautilus --new-window %U"},
    {"id": "kitty", "name": "kitty", "icon": "/i/kitty.svg", "exec": "kitty"},
    {"id": "org.kde.okular", "name": "Okular", "icon": "", "exec": "okular %U"},
    # A browser and one of its web apps share a StartupWMClass: the browser's own id wins it.
    {"id": "brave-browser", "name": "Brave", "startupClass": "brave-browser", "exec": "brave"},
    {"id": "brave-app-mail", "name": "Mail", "startupClass": "brave-browser", "exec": "brave --app=mail"},
]
WINDOWS = [
    {"id": "a1", "title": "Manual", "appId": "firefox", "workspaceId": "2", "focused": True, "fullscreen": False},
    {"id": "a2", "title": "Library", "appId": "firefox", "workspaceId": "4", "focused": False, "fullscreen": False},
    {"id": "b1", "title": "", "appId": "okular", "workspaceId": "4", "focused": False, "fullscreen": True},
    {"id": "c1", "title": "Thing", "appId": "Unknown-Tool", "workspaceId": "3", "focused": False},
    {"id": "d1", "title": "No class", "appId": "", "workspaceId": "3", "focused": False},
]
WORKSPACES = [{"id": "2", "monitor": "DP-1", "active": True}, {"id": "4", "monitor": "HDMI-A-1", "active": True},
              {"id": "3", "monitor": "DP-1", "active": False}, {"id": "5", "monitor": "eDP-1", "active": True}]


def run(expression):
    body = "\n".join(l for l in (ROOT / "view/fluid/impasto/dock/Shelf.js").read_text().splitlines()
                     if not l.startswith(".pragma"))
    prelude = (f"const APPS = {json.dumps(APPS)}, WINDOWS = {json.dumps(WINDOWS)}, SPACES = {json.dumps(WORKSPACES)};\n"
               "const M = metrics(44), I = items(['firefox', 'kitty', 'gone'], APPS, WINDOWS, true);\n"
               "const shape = (count, pinned, launcher) => ({m: M, count: count, pinnedCount: pinned, hasLauncher: launcher});\n")
    out = subprocess.run(["node", "-e", body + "\n" + prelude + f"process.stdout.write(JSON.stringify({expression}));"],
                         capture_output=True, text=True, check=True)
    return json.loads(out.stdout)


@unittest.skipUnless(shutil.which("node"), "needs Node")
class Shelf(unittest.TestCase):
    def test_it_shows_where_wanted_in_fluid_unless_turned_off(self):
        self.assertEqual(run("[shown(true, true, null), shown(true, true, {shown: true}), shown(true, true, {shown: false})]"),
                         [True, True, False])
        self.assertEqual(run("[shown(false, true, null), shown(true, false, null)]"), [False, False])

    def test_metrics_are_impastos_at_44(self):
        m = run("M")
        self.assertEqual((m["launcher"], m["thickness"], m["margin"], m["gap"]), (31, 56, 18, 8))

    def test_window_classes_find_their_app(self):
        self.assertEqual(run("idFor(classIndex(APPS), 'firefox')"), "firefox")
        self.assertEqual(run("idFor(classIndex(APPS), 'org.gnome.Nautilus')"), "org.gnome.Nautilus")
        self.assertEqual(run("idFor(classIndex(APPS), 'nautilus')"), "org.gnome.Nautilus")  # by Exec
        self.assertEqual(run("idFor(classIndex(APPS), 'OKULAR')"), "org.kde.okular")  # last dotted segment
        self.assertEqual(run("idFor(classIndex(APPS), 'brave-browser')"), "brave-browser")
        self.assertEqual(run("idFor(classIndex(APPS), 'nothing')"), "")

    def test_pins_first_in_order_then_running_apps_in_window_order(self):
        self.assertEqual(run("I.map(i => i.key)"), ["firefox", "kitty", "gone", "org.kde.okular", "class:unknown-tool"])
        self.assertEqual(run("I.map(i => [i.pinned, i.running, i.known])"),
                         [[True, True, True], [True, False, True], [True, False, False], [False, True, True], [False, True, False]])
        self.assertEqual(run("I[0].windows.map(w => [w.id, w.workspaceId, w.front])"), [["a1", "2", True], ["a2", "4", False]])
        self.assertEqual(run("[I[0].active, I[3].active]"), [True, False])
        self.assertEqual(run("I[3].windows[0].title"), "okular")  # an untitled window shows its class
        self.assertEqual(run("[I[4].name, I[4].iconName, I[0].iconName, I[2].name]"), ["Unknown-Tool", "unknown-tool", "", "gone"])
        self.assertEqual(run("items(['firefox'], APPS, WINDOWS, false).length"), 1)  # running apps off

    def test_fullscreen_and_busy_are_per_screen(self):
        self.assertEqual(run("[coveredOn(SPACES, WINDOWS, 'DP-1'), coveredOn(SPACES, WINDOWS, 'HDMI-A-1')]"), [False, True])
        self.assertEqual(run("[busyOn(SPACES, WINDOWS, 'DP-1'), busyOn(SPACES, WINDOWS, 'eDP-1'), busyOn(SPACES, WINDOWS, 'X')]"),
                         [True, False, False])

    def test_geometry(self):
        # Launcher 31 between two gaps, then three icons a gap apart, a divider's gap before the first unpinned one.
        self.assertEqual(run("[0, 1, 2, 3].map(i => offsetOf(shape(4, 2, true), i))"), [53, 105, 165, 217])
        self.assertEqual(run("length(shape(4, 2, true))"), 267)
        self.assertEqual(run("length(shape(0, 0, true))"), 43)
        self.assertEqual(run("length(shape(0, 0, false))"), 0)
        self.assertEqual(run("box(shape(4, 2, true), 1920, 1080)"), {"x": 826.5, "y": 1006, "width": 267, "height": 56})
        self.assertEqual(run("[divides(shape(3, 3, true)), divides(shape(4, 0, true)), divides(shape(4, 3, true))]"),
                         [False, False, True])

    def test_magnification_peaks_under_the_pointer_and_keeps_it_there(self):
        s = "shape(3, 3, true)"
        gains = run(f"gains({s}, rest({s}), rest({s})[2], 1)")
        self.assertAlmostEqual(gains[2], 0.7)
        self.assertGreater(gains[1], 0)
        self.assertEqual(gains[0] > 0, True)
        self.assertEqual(run(f"gains({s}, rest({s}), rest({s})[2], 0)"), [0, 0, 0, 0])
        self.assertEqual(run(f"gains({s}, rest({s}), -1000, 1)"), [0, 0, 0, 0])
        # The capsule's start moves back by the growth before the pointer, so the icon under it stays put.
        moved = run(f"(() => {{ const r = rest({s}), g = gains({s}, r, r[2], 1), b = before({s}, g);"
                    f" return r[2] + b[2] + sizeOf({s}, 2) * g[2] / 2 - backing({s}, r, g, r[2]) - r[2]; }})()")
        self.assertAlmostEqual(moved, 0, places=6)

    def test_a_drag_shifts_the_others_and_drops_inside_the_pinned_run(self):
        self.assertEqual(run("[0, 1, 2, 3].map(i => shifted(i, 0, 2))"), [0, 0, 1, 3])
        self.assertEqual(run("[0, 1, 2, 3].map(i => shifted(i, 3, 1))"), [0, 2, 3, 3])
        self.assertEqual(run("[0, 1, 2].map(i => shifted(i, -1, -1))"), [0, 1, 2])
        self.assertEqual(run("[slotAt(shape(5, 3, true), 0), slotAt(shape(5, 3, true), 53 + 52 + 22), slotAt(shape(5, 3, true), 900)]"),
                         [0, 1, 2])

    def test_a_click_launches_focuses_or_cycles(self):
        self.assertEqual(run("activate(I[1])"), {"action": "launch"})
        self.assertEqual(run("activate(I[2])"), {"action": "none"})  # a pin whose app has gone
        self.assertEqual(run("activate(I[3]).window.id"), "b1")  # running, not in front
        self.assertEqual(run("activate(I[0]).window.id"), "a2")  # in front with two: the next one
        one = run("activate(items(['firefox'], APPS, [WINDOWS[0]], true)[0])")
        self.assertEqual(one, {"action": "none"})  # in front alone: nothing to minimize to (Z250)

    def test_menu_actions(self):
        self.assertEqual(run("actions(I[0]).map(a => a.label)"), ["New window", "Remove from the dock", "Close all windows"])
        self.assertEqual(run("actions(I[1]).map(a => a.label)"), ["Open", "Remove from the dock"])
        self.assertEqual(run("actions(I[2]).map(a => a.label)"), ["Remove from the dock"])
        self.assertEqual(run("actions(I[3]).map(a => a.label)"), ["New window", "Keep in the dock", "Close"])
        self.assertEqual(run("actions(I[4]).map(a => [a.label, a.warn])"), [["Close", True]])


if __name__ == "__main__":
    unittest.main()
