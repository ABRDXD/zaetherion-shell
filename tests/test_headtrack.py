"""The overview black hole's head tracking (core/headtrack.py): what the camera sees → where the eye goes."""
import os, subprocess, sys, tempfile, unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from core import headtrack  # noqa: E402


class HeadTrackTests(unittest.TestCase):
    def test_a_centred_face_is_straight_on(self):
        self.assertEqual(headtrack.face_position((140, 100, 40, 40), 320, 240), (0.0, 0.0))

    def test_the_camera_is_a_mirror(self):
        # The viewer moves to their right: the camera sees them on its left, and the eye goes right.
        x, _ = headtrack.face_position((20, 100, 40, 40), 320, 240)
        self.assertGreater(x, 0)

    def test_up_is_up(self):
        _, y = headtrack.face_position((140, 10, 40, 40), 320, 240)
        self.assertLess(y, 0)

    def test_the_eye_is_measured_from_the_resting_head_and_stays_in_the_window(self):
        self.assertEqual(headtrack.eye_of((0.3, 0.3), (0.3, 0.3)), (0.0, 0.0))
        self.assertEqual(headtrack.eye_of((0.9, -0.9), (0.0, 0.0)), (1.0, -1.0))

    def test_the_filter_holds_a_still_head_still(self):
        f = headtrack.DoubleExponential()
        values = [f(0.2 + (0.01 if i % 2 else -0.01)) for i in range(50)]
        self.assertLess(max(values[25:]) - min(values[25:]), 0.02)

    def test_the_filter_follows_a_move_without_lagging_far(self):
        f = headtrack.DoubleExponential()
        for _ in range(10):
            f(0.0)
        for _ in range(8):
            v = f(0.8)
        self.assertGreater(v, 0.7)

    def test_a_single_far_jump_is_ignored_and_a_repeated_one_believed(self):
        gate = headtrack.Gate()
        self.assertTrue(gate((0.1, 0.0), (0.0, 0.0)))
        self.assertFalse(gate((0.9, 0.0), (0.0, 0.0)))
        self.assertTrue(gate((0.05, 0.0), (0.0, 0.0)))
        self.assertFalse(gate((0.9, 0.0), (0.0, 0.0)))
        self.assertFalse(gate((0.9, 0.0), (0.0, 0.0)))
        self.assertTrue(gate((0.9, 0.0), (0.0, 0.0)))

    def test_the_face_nearest_the_head_is_followed(self):
        faces = [(20, 100, 80, 80), (200, 100, 30, 30)]
        self.assertEqual(headtrack.nearest(faces, None, 320, 240), faces[0])
        near = headtrack.face_position(faces[1], 320, 240)
        self.assertEqual(headtrack.nearest(faces, near, 320, 240), faces[1])

    def test_switched_off_it_never_opens_the_camera(self):
        with tempfile.TemporaryDirectory() as tmp:
            (Path(tmp) / "zaetherion").mkdir()
            (Path(tmp) / "zaetherion" / "headtrack").write_text("off\n")
            run = subprocess.run([sys.executable, "-I", str(ROOT / "core/headtrack.py")], env=dict(os.environ, XDG_CONFIG_HOME=tmp,
                                 FART_HEADTRACK_CAMERA="99"), capture_output=True, text=True, timeout=10)
        self.assertEqual(run.stdout.strip(), "off")

    def test_with_no_camera_it_says_off_and_leaves(self):
        with tempfile.TemporaryDirectory() as tmp:
            run = subprocess.run([sys.executable, "-I", str(ROOT / "core/headtrack.py")], env=dict(os.environ, XDG_CONFIG_HOME=tmp,
                                 FART_HEADTRACK_CAMERA="99"), capture_output=True, text=True, timeout=20)
        self.assertEqual(run.stdout.strip(), "off")

    def test_the_switch(self):
        with tempfile.TemporaryDirectory() as tmp:
            env = dict(os.environ, XDG_CONFIG_HOME=tmp)
            tool = str(ROOT / "tools/headtrack")
            self.assertEqual(subprocess.run([tool, "status"], env=env, capture_output=True, text=True).stdout.strip(), "on")
            subprocess.run([tool, "off"], env=env, check=True, capture_output=True)
            self.assertEqual(subprocess.run([tool, "status"], env=env, capture_output=True, text=True).stdout.strip(), "off")
            subprocess.run([tool, "on"], env=env, check=True, capture_output=True)
            self.assertEqual(subprocess.run([tool, "status"], env=env, capture_output=True, text=True).stdout.strip(), "on")


if __name__ == "__main__":
    unittest.main()
