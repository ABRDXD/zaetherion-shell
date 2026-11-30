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
                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=20)
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertIn("FLUID_DONE", result.stdout)
        for error in ("FLUID_FAIL", "TypeError", "ReferenceError", "Binding loop", "Unable to assign"):
            self.assertNotIn(error, result.stdout)
