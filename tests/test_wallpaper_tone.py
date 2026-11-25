"""The wallpaper's brightness where the desktop clock sits (audit F3, view/widgets/WallpaperTone.qml + Tone.js), for
Offcut's "auto" ink: dark and light synthetic pictures measure dark and light, a region reads only its own part of a
picture cropped to the screen, and the contrast rule then picks a light ink on the dark one and a dark ink on the
light one."""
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

DARK_INK, LIGHT_INK = "#30294d", "#f3efdc"  # two inks for the contrast rule's pick

HARNESS = '''import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.view.ui
import qs.view.widgets
ShellRoot {
    id: root
    FixtureAdapter { id: fixture }
    property string dir: Quickshell.env("TONE_DIR") ?? ""
    function say(name, value) { console.log("TONE " + JSON.stringify([name, value])); }
    FloatingWindow {
        implicitWidth: 100; implicitHeight: 100
        // A 1920 × 1080 screen; the pictures are 1600 × 1200, so the host crops their top and bottom.
        WallpaperTone { id: dark; source: root.dir + "/dark.png"; screen: Qt.size(1920, 1080) }
        WallpaperTone { id: light; source: root.dir + "/light.png"; screen: Qt.size(1920, 1080) }
        WallpaperTone { id: leftHalf; source: root.dir + "/split.png"; screen: Qt.size(1920, 1080); region: Qt.rect(100, 400, 600, 200) }
        WallpaperTone { id: rightHalf; source: root.dir + "/split.png"; screen: Qt.size(1920, 1080); region: Qt.rect(1200, 400, 600, 200) }
        WallpaperTone { id: missing; source: root.dir + "/nothing.png"; screen: Qt.size(1920, 1080) }
    }
    // The desk itself, in Fluid: Offcut on the dark picture, ink "auto" (opt-in), and a second desk left at "original".
    FloatingWindow {
        implicitWidth: 960; implicitHeight: 540
        DesktopStage {
            id: autoDesk; anchors.fill: parent; wallpaper: root.dir + "/dark.png"
            widgets: ({ defaults: { clock: { column: 2, span: 8, y: 0.42, angle: 0 } }, face: { ink: "auto" } })
        }
        DesktopStage {
            id: plainDesk; anchors.fill: parent; wallpaper: root.dir + "/dark.png"
            widgets: ({ defaults: { clock: { column: 2, span: 8, y: 0.42, angle: 0 } }, face: { ink: "original" } })
        }
    }
    function find(item, name) {
        if (!item) return null;
        if (item.objectName === name) return item;
        for (const k of Array.from(item.children ?? [])) { const hit = find(k, name); if (hit) return hit; }
        return null;
    }
    Component.onCompleted: { Design.source = fixture.palette; Design.form = "fluid"; }
    property int step: 0
    Timer {
        interval: 300; repeat: true; running: true
        onTriggered: {
            if (root.step++ < 6 && !(dark.measured && light.measured && leftHalf.measured && rightHalf.measured
                                     && autoDesk.wallpaperTone >= 0)) return;
            root.say("desk", [autoDesk.wallpaperTone, root.find(autoDesk.clock, "weekday")?.color.toString(),
                              plainDesk.wallpaperTone, root.find(plainDesk.clock, "weekday")?.color.toString(),
                              Design.background.toString(), Design.ink.toString()]);
            root.say("tones", [dark.tone, light.tone, leftHalf.tone, rightHalf.tone, missing.tone]);
            root.say("inks", [Design.inkOn(dark.ground, "%s", "%s").toString(), Design.inkOn(light.ground, "%s", "%s").toString()]);
            // A new picture forgets the old reading until it is measured again.
            dark.source = root.dir + "/light.png";
            root.say("forgets", dark.measured);
            Qt.callLater(() => { root.say("done", true); Qt.quit(); });
        }
    }
}
''' % (DARK_INK, LIGHT_INK, DARK_INK, LIGHT_INK)


def lum8(v: int) -> float:
    c = v / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def node(script: str):
    run = subprocess.run(["node", "-e", script], capture_output=True, text=True, timeout=30, cwd=ROOT)
    if run.returncode:
        raise AssertionError(run.stderr)
    return json.loads(run.stdout)


@unittest.skipUnless(shutil.which("node"), "needs Node")
class ToneArithmetic(unittest.TestCase):
    LIB = (ROOT / "view/widgets/Tone.js").read_text().replace(".pragma library", "")

    def test_a_region_maps_onto_the_miniature(self):
        said = node(self.LIB + '''const s = 96 / 1920; console.log(JSON.stringify([
            sampleBox({ x: 0, y: 0, width: 1920, height: 1080 }, s, 96, 54),
            sampleBox({ x: 1200, y: 400, width: 610, height: 205 }, s, 96, 54),
            sampleBox({ x: -50, y: -50, width: 100, height: 100 }, s, 96, 54),
            sampleBox({ x: 3000, y: 0, width: 10, height: 10 }, s, 96, 54),
            sampleBox(null, s, 96, 54), sampleBox({ x: 0, y: 0, width: 9, height: 9 }, 0, 0, 0)]));''')
        self.assertEqual(said[0], {"x": 0, "y": 0, "width": 96, "height": 54})
        self.assertEqual(said[1], {"x": 60, "y": 20, "width": 31, "height": 11})  # whole pixels, rounded outward
        self.assertEqual(said[2], {"x": 0, "y": 0, "width": 3, "height": 3})  # clamped inside
        self.assertEqual(said[3:], [None, None, None])

    def test_mean_luminance_and_its_grey(self):
        said = node(self.LIB + '''console.log(JSON.stringify([
            meanLuminance([0, 0, 0, 255, 255, 255, 255, 255]), meanLuminance([255, 0, 0, 0]), meanLuminance([]),
            ground(0), ground(1), ground(0.2159)]));''')
        self.assertAlmostEqual(said[0], 0.5)
        self.assertEqual(said[1:3], [-1, -1])  # transparent pixels don't count
        self.assertEqual(said[3:5], ["#000000", "#ffffff"])
        self.assertEqual(said[5], "#808080")  # luminance 0.2159 is sRGB 128


@unittest.skipUnless(shutil.which("qs"), "needs Quickshell")
class WallpaperToneRun(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        from PIL import Image
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            pictures = base / "pictures"
            pictures.mkdir()
            Image.new("RGB", (1600, 1200), (16, 16, 24)).save(pictures / "dark.png")
            Image.new("RGB", (1600, 1200), (236, 232, 220)).save(pictures / "light.png")
            split = Image.new("RGB", (1600, 1200), (16, 16, 24))
            split.paste((236, 232, 220), (800, 0, 1600, 1200))
            split.save(pictures / "split.png")
            env, _, _ = prepare(base, HARNESS)
            env["TONE_DIR"] = str(pictures)
            run = subprocess.run(["qs", "-n", "--no-color", "-p", str(base / "bundle/Harness.qml")], env=env,
                                 capture_output=True, text=True, timeout=60)
        cls.output = run.stdout + run.stderr
        cls.said = dict(json.loads(line.split("TONE ", 1)[1]) for line in cls.output.splitlines() if "TONE [" in line)

    def heard(self, name):
        if name not in self.said:
            self.fail(f"the harness never said {name!r}:\n{self.output[-3000:]}")
        return self.said[name]

    def test_ran_clean(self):
        self.assertTrue(self.heard("done"))
        for problem in ("ReferenceError", "TypeError", "Cannot assign", "is not a type", "Unable to assign"):
            self.assertNotIn(problem, self.output)

    def test_dark_and_light_pictures(self):
        dark, light, _, _, missing = self.heard("tones")
        expect = lambda rgb: 0.2126 * lum8(rgb[0]) + 0.7152 * lum8(rgb[1]) + 0.0722 * lum8(rgb[2])
        self.assertAlmostEqual(dark, expect((16, 16, 24)), delta=0.003)
        self.assertAlmostEqual(light, expect((236, 232, 220)), delta=0.01)
        self.assertEqual(missing, -1)

    def test_a_region_reads_only_its_part(self):
        _, _, left, right, _ = self.heard("tones")
        self.assertLess(left, 0.01)
        self.assertGreater(right, 0.7)

    def test_offcut_auto_ink_comes_from_the_palette(self):
        tone, ink, plain_tone, plain_ink, background, palette_ink = self.heard("desk")
        self.assertLess(tone, 0.01)
        # On a dark wallpaper: whichever of the palette's background and ink is the lighter (owner, 25 Nov).
        lum = lambda h: 0.2126 * lum8(int(h[1:3], 16)) + 0.7152 * lum8(int(h[3:5], 16)) + 0.0722 * lum8(int(h[5:7], 16))
        self.assertEqual(ink, max(background, palette_ink, key=lum))
        # A hand-set ink is left as it was, and nothing is measured for it.
        self.assertEqual(plain_tone, -1)
        self.assertEqual(plain_ink, "#30294d")

    def test_the_contrast_rule_picks_the_ink(self):
        self.assertEqual(self.heard("inks"), [LIGHT_INK, DARK_INK])
        self.assertFalse(self.heard("forgets"))


if __name__ == "__main__":
    unittest.main()
