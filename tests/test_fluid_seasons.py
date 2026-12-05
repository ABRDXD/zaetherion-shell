"""view/fluid/Seasons.js: the 72 micro-seasons for the lock's no-music poster, under Node."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]


def run(expression):
    body = "\n".join(l for l in (ROOT / "view/fluid/Seasons.js").read_text().splitlines() if not l.startswith(".pragma"))
    out = subprocess.run(["node", "-e", body + f"\nprocess.stdout.write(JSON.stringify({expression}));"],
                         capture_output=True, text=True, check=True)
    return json.loads(out.stdout)


@unittest.skipUnless(shutil.which("node"), "needs Node")
class Seasons(unittest.TestCase):
    def test_there_are_seventy_two_in_order_through_the_year(self):
        self.assertEqual(run("KOU.length"), 72)
        # From 立春 (4 Feb) round to 大寒's last; each starts after the one before, one wrap at the new year.
        self.assertEqual(run("KOU.filter((k, i) => i > 0 && k[0] * 100 + k[1] < KOU[i - 1][0] * 100 + KOU[i - 1][1]).length"), 1)
        self.assertEqual(run("new Set(KOU.map(k => k[2])).size"), 72)

    def test_today_and_the_edges(self):
        self.assertEqual(run("at(12, 3).kanji"), "橘始黄")
        self.assertEqual(run("at(12, 2).kanji"), "橘始黄")   # its first day
        self.assertEqual(run("at(12, 1).kanji"), "朔風払葉")  # the day before
        self.assertEqual(run("at(12, 3).term"), "小雪　末候")

    def test_the_new_year_wraps(self):
        self.assertEqual(run("at(1, 2).kanji"), "雪下出麦")  # started 31 Dec
        self.assertEqual(run("at(2, 3).kanji"), "鶏始乳")    # the last before 立春
        self.assertEqual(run("at(2, 4).kanji"), "東風解凍")

    def test_each_runs_to_the_day_before_the_next(self):
        self.assertEqual(run("at(12, 3).until"), {"month": 12, "day": 6})
        self.assertEqual(run("at(11, 29).until"), {"month": 12, "day": 1})    # across a month
        self.assertEqual(run("at(12, 31).until"), {"month": 1, "day": 4})     # across the new year
        self.assertEqual(run("at(2, 25, 2028).until"), {"month": 2, "day": 29})  # a leap year's February
        self.assertEqual(run("at(2, 25).until"), {"month": 2, "day": 28})


if __name__ == "__main__":
    unittest.main()
