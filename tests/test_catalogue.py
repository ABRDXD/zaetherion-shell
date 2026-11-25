"""The catalogue (POLISH_PLAN P2.3): the shared parts' sheets still match the stored ones (tests/catalogue/).

A change to a part shows up here. If it was meant, look at the before/after/diff the failure names, then record
the new sheets with `python3 tools/catalogue.py --update` in the same commit.
"""
from pathlib import Path
import shutil
import sys
import re
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import catalogue  # noqa: E402


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
@unittest.skipUnless(catalogue.RECORD.is_dir(), "no stored sheets")
class Catalogue(unittest.TestCase):
    def test_sheets_match_the_stored_ones(self):
        out = Path(tempfile.mkdtemp(prefix="zaetherion-catalogue-check-"))
        problems = catalogue.check(catalogue.render(out), out)
        if not problems:
            shutil.rmtree(out)
        self.assertEqual(problems, [], "a shared part changed; if meant, record it: tools/catalogue.py --update")

    def test_rough_days_render_without_qml_errors(self):
        # Long names, nothing playing, empty or crowded lists, offline, no sensors, many or one desk (P2.4).
        with tempfile.TemporaryDirectory(prefix="zaetherion-rough-check-") as tmp:
            images, errors = catalogue.render_rough(Path(tmp))
        self.assertEqual(errors, [])
        # Every case in Rough.qml saved its picture in both forms (counted from the file, so new cases count too).
        cases = re.findall(r'\{ room: "[a-z]+", name: "([a-z-]+)"', catalogue.ROUGH.read_text())
        self.assertGreaterEqual(len(cases), 14)
        self.assertEqual(sorted(images), sorted(f"rough-{form}-{name}.png" for form in catalogue.FORMS for name in cases))

    def test_an_unchanged_sheet_reads_as_unchanged(self):
        sheet = catalogue.RECORD / "angular-Mocha.png"
        self.assertEqual(catalogue.changed_share(sheet, sheet), 0.0)


if __name__ == "__main__":
    unittest.main()
