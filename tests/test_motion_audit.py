"""Defects the motion audit fixed (docs/audits/motion-2026-11-30.md), so they stay fixed."""
import re
import shutil
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import cuetest  # noqa: E402

APPEAR = re.compile(r'\bAppear\s*\{')
# The desk's clock and sheet: their windows are made because the Appear is present, so a window can't be their
# scope; they run on the desktop layer, which is on screen whenever they move.
UNSCOPED = {('view/widgets/DesktopWidgets.qml', 'desktop.clock'), ('view/widgets/DesktopWidgets.qml', 'desktop.sheet')}


def appears():
    """(file, name, body) for every Appear under view/."""
    for path in sorted((ROOT / 'view').rglob('*.qml')):
        text = path.read_text()
        for match in APPEAR.finditer(text):
            depth, i = 1, match.end()
            while depth and i < len(text):
                depth += {'{': 1, '}': -1}.get(text[i], 0)
                i += 1
            body = text[match.end():i - 1]
            name = re.search(r'name:\s*"([^"]*)"', body)
            yield str(path.relative_to(ROOT)), name.group(1) if name else '', body


class AppearScopeTests(unittest.TestCase):
    def test_every_appear_names_its_scope(self):
        """CUES rule 3: a finite cue never runs while nobody can see it; with no scope, Appear can't know."""
        missing = [(f, n) for f, n, body in appears() if not re.search(r'\bscope\s*:', body) and (f, n) not in UNSCOPED]
        self.assertEqual(missing, [])

    @unittest.skipUnless(shutil.which('qs'), 'Quickshell is not installed')
    def test_empty_state_lands_when_hidden(self):
        """The Inbox emptying on a hidden panel lands at once; on a shown one it still fades, in both forms."""
        output = cuetest.run('AppearScopeTest.qml')
        self.assertIn('CUE_DONE', output, output[-2000:])
        self.assertEqual([line for line in output.splitlines() if 'CUE_FAIL' in line], [])
        for form in ('angular', 'fluid'):
            self.assertIn(f'CUE_PASS appear.scope.hidden.{form}\n', output + '\n')
        self.assertTrue(cuetest.settled(output), output[-2000:])


if __name__ == '__main__':
    unittest.main()
