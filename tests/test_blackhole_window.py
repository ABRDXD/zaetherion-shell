"""The overview's black hole as a window (off-axis projection, tools/blackhole-window-study): the eye moves, the screen stays put."""
import shutil, subprocess, sys, tempfile, unittest
from pathlib import Path
from PIL import Image, ImageChops, ImageStat

ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(shutil.which("kwin_wayland") and shutil.which("qs"), "needs the hidden desktop")
class BlackHoleWindowTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        subprocess.run([sys.executable, str(ROOT / "tools/blackhole-window-study/render.py"), cls.tmp.name], check=True,
                       capture_output=True, timeout=90)
        cls.shots = [Image.open(Path(cls.tmp.name) / f"{i}.png").convert("L") for i in range(6)]

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def shadow_centre(self, im):
        w, h = im.size
        xs = ys = n = 0
        for y in range(h // 4, 3 * h // 4, 2):
            for x in range(w // 4, 3 * w // 4, 2):
                if im.getpixel((x, y)) < 6:
                    xs += x; ys += y; n += 1
        self.assertGreater(n, 200)
        return xs / n, ys / n

    def test_every_eye_sees_a_different_hole(self):
        for i in range(1, 6):
            self.assertGreater(ImageStat.Stat(ImageChops.difference(self.shots[0], self.shots[i])).mean[0], 1.0, i)

    def test_the_hole_stays_where_the_orbit_has_it(self):
        w, h = self.shots[0].size
        for i, im in enumerate(self.shots):
            x, y = self.shadow_centre(im)
            # Within half the shadow's radius (70 px): from a new angle the disk covers a different part of the shadow, nothing more.
            self.assertLess(abs(x - w / 2), 35, i)
            self.assertLess(abs(y - h / 2), 35, i)

    def test_the_sky_far_from_the_hole_does_not_tear(self):
        # A ray the hole barely bends reads its own pixel of the Medium, wherever the eye is: the corners keep their light (no shadow
        # reaching them, no sky slid off its edge). The faint lensing left there may move the study's grid lines by a pixel or two.
        corners = [(0, 0, 120, 80), (840, 0, 960, 80), (0, 520, 120, 600), (840, 520, 960, 600)]
        for box in corners:
            straight = ImageStat.Stat(self.shots[0].crop(box)).mean[0]
            for i in range(1, 6):
                self.assertLess(abs(ImageStat.Stat(self.shots[i].crop(box)).mean[0] - straight), 1.5, (box, i))

if __name__ == "__main__":
    unittest.main()
