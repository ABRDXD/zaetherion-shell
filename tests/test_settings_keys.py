"""The Settings index's numbers are its keys: 1–8 open that section (owner, 25 Nov; design review)."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from smoke import prepare  # noqa: E402

CHECKS = ("a digit does nothing to closed settings", "3 opens the third section", "8 opens the eighth section",
          "9 opens the ninth section", "0 is not a section")


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
class SettingsKeys(unittest.TestCase):
    def test_digits_open_sections(self):
        with tempfile.TemporaryDirectory(prefix="zaetherion-keys-") as tmp:
            base = Path(tmp)
            env, _, _ = prepare(base, (ROOT / "tests/fixtures/settings/DigitKeys.qml").read_text())
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env.update(XDG_RUNTIME_DIR=str(runtime))
            result = subprocess.run(["qs", "--no-color", "--log-rules", "qml.debug=true", "-p", env["FART_VIEW_ENTRY"]],
                                    env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60)
        output = result.stdout + result.stderr
        self.assertNotIn("KEYS_FAIL", output, output[-3000:])
        for name in CHECKS:
            self.assertIn("KEYS_PASS " + name, output, output[-3000:])
        for error in ("ReferenceError", "TypeError"):
            self.assertNotIn(error, output, output[-3000:])


if __name__ == "__main__":
    unittest.main()
