"""Z252: a shell's own word, alone, switches to it (`zaetherion`, fish's `impasto`); with words, it's that shell's tool."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
RECORDER = "#!/bin/sh\necho \"$(basename \"$0\") $*\" >> \"$RECORD\"\n"


class FrontendWords(unittest.TestCase):
    def setUp(self):
        self.home = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.home)
        self.repo = self.home / "src/zaetherion-shell"
        (self.repo / "tools").mkdir(parents=True)
        (self.home / "bin").mkdir()
        shutil.copy(ROOT / "zaetherion", self.repo / "zaetherion")
        # Stand-ins that only write down how they were called.
        for path in (self.repo / "tools/frontend", self.home / "bin/impasto", self.home / "bin/python3"):
            path.write_text(RECORDER)
            path.chmod(0o755)
        self.record = self.home / "record"
        self.env = dict(os.environ, HOME=str(self.home), RECORD=str(self.record),
                        PATH=f"{self.home / 'bin'}:{os.environ['PATH']}")

    def calls(self):
        return self.record.read_text().splitlines() if self.record.exists() else []

    def test_zaetherion_alone_switches_to_zaetherion(self):
        subprocess.run([self.repo / "zaetherion"], env=self.env, check=True)
        self.assertEqual(self.calls(), ["frontend zaetherion"])

    def test_zaetherion_with_words_is_the_cli(self):
        subprocess.run([self.repo / "zaetherion", "status"], env=self.env, check=True)
        self.assertEqual(self.calls(), [f"python3 {self.repo / 'tools/zaetherion.py'} status"])

    def fish(self, *words):
        source = ROOT / "session/fish/functions/impasto.fish"
        subprocess.run(["fish", "--no-config", "-c", f"source {source}; impasto $argv", "--", *words],
                       env=self.env, check=True)
        return self.calls()

    @unittest.skipUnless(shutil.which("fish"), "fish isn't installed")
    def test_impasto_alone_switches_to_impasto(self):
        self.assertEqual(self.fish(), ["frontend impasto"])

    @unittest.skipUnless(shutil.which("fish"), "fish isn't installed")
    def test_impasto_with_words_is_impastos_own_tool(self):
        self.assertEqual(self.fish("timer", "start", "25m"), ["impasto timer start 25m"])


if __name__ == "__main__":
    unittest.main()
