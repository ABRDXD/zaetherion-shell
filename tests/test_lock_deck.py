"""view/lock/Deck.js: the lock deck's tuning scale, scrim, hours weight, counter, lyric fill and kanji date, under Node."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]


def run(expression):
    body = "\n".join(l for l in (ROOT / "view/lock/Deck.js").read_text().splitlines() if not l.startswith(".pragma"))
    out = subprocess.run(["node", "-e", body + f"\nprocess.stdout.write(JSON.stringify({expression}));"],
                         capture_output=True, text=True, check=True)
    return json.loads(out.stdout)


@unittest.skipUnless(shutil.which("node"), "needs Node")
class Deck(unittest.TestCase):
    def test_ticks_every_ten_seconds_long_at_minutes_middle_at_half_minutes(self):
        got = run("ticks(214)")
        self.assertEqual(len(got), 22)  # 0, 10, … 210
        self.assertEqual([t["h"] for t in got[:7]], [18, 6, 6, 11, 6, 6, 18])
        self.assertAlmostEqual(got[6]["at"], 60 / 214)
        self.assertEqual(run("ticks(0)"), [])

    def test_minute_figures_sit_under_the_long_ticks(self):
        self.assertEqual([f["label"] for f in run("figures(214)")], ["0", "1", "2", "3"])
        self.assertAlmostEqual(run("figures(214)")[2]["at"], 120 / 214)

    def test_needle_stays_on_the_scale(self):
        self.assertEqual(run("[needle(-3, 100), needle(50, 100), needle(130, 100), needle(5, 0)]"), [0, 0.5, 1, 0])

    def test_scrim_follows_brightness_inside_its_clamp(self):
        self.assertEqual(run("[scrimFor(0), scrimFor(0.35), scrimFor(1), scrimFor(NaN)]"), [0.3, 0.3, 0.6, 0.45])
        self.assertAlmostEqual(run("scrimFor(0.55)"), 0.45)
        self.assertAlmostEqual(run("scrimFor(0.75)"), 0.6)

    def test_tones_are_curves_the_shader_can_take(self):
        got = run("['toned', 'print', 'poster', 'bright'].map(tone)")
        for t in got:
            for c in (t["curve"], t["lens"] or [0, 1]):
                self.assertTrue(2 <= len(c) <= 12)  # locktone.frag takes 12 values
                self.assertEqual(c, sorted(c))  # never inverts
                self.assertTrue(all(0 <= v <= 1 for v in c))
        self.assertEqual(run("tone('nope')"), run("tone('print')"))
        self.assertTrue(run("tone('poster').steps"))

    def test_line_is_css_contrast_then_brightness(self):
        for got, want in zip(run("line(1, 1)"), [i / 10 for i in range(11)]):
            self.assertAlmostEqual(got, want)
        got = run("line(1.35, 1.08)")
        self.assertEqual((got[0], got[1], got[10]), (0, 0, 1))  # clipped at both ends
        self.assertAlmostEqual(got[5], 0.54)

    def test_hours_light_at_night_heavy_at_noon(self):
        self.assertEqual(run("[weight(0), weight(720), stepped(weight(0)), stepped(weight(720))]"), [300, 900, 300, 900])
        self.assertEqual(run("stepped(weight(21 * 60 + 30))"), 500)  # 300 + 600·sin(π·1290/1440) ≈ 493

    def test_counter_has_four_figures(self):
        self.assertEqual(run("[counter(52), counter(214.9), counter(-1)]"), [list("0052"), list("0334"), list("0000")])

    def test_latin_line_without_timing_splits_its_time_by_word(self):
        got = run('tokens({time: 10, end: 14, text: "we left the light"}, null, 12.1)')
        self.assertEqual([t["text"] for t in got], ["we ", "left ", "the ", "light"])
        self.assertEqual([t["time"] for t in got], [10, 11, 12, 13])
        self.assertEqual([t["sung"] for t in got], [True, True, True, False])

    def test_japanese_line_fills_by_character_up_to_the_next_line(self):
        got = run('tokens({time: 0, text: "夜の端"}, {time: 3}, 1.5)')
        self.assertEqual([t["text"] for t in got], ["夜", "の", "端"])
        self.assertEqual([t["sung"] for t in got], [True, True, False])

    def test_word_timing_wins_when_the_line_has_it(self):
        got = run('tokens({time: 0, end: 9, text: "a b", words: [{time: 0, end: 1, text: "a"}, {time: 7, end: 9, text: "b"}]}, null, 5)')
        self.assertEqual([[t["text"], t["sung"]] for t in got], [["a ", True], ["b", False]])
        ja = run('tokens({time: 0, text: "夜光", words: [{time: 2, end: 4, text: "夜光"}]}, null, 3.1)')
        self.assertEqual([[t["text"], t["time"], t["sung"]] for t in ja], [["夜", 2, True], ["光", 3, True]])

    def test_vertical_runs_stand_kanji_upright_and_lay_latin_down(self):
        self.assertEqual(run('runs("夜光　Minase Sora")'), [{"text": "夜", "upright": True}, {"text": "光", "upright": True},
                                                          {"text": "　", "upright": True}, {"text": "Minase Sora", "upright": False}])
        self.assertEqual(run('runs("")'), [])
        # Japanese punctuation and full-width forms stand upright too (the vert feature then turns ー and moves 、。).
        self.assertEqual([r["upright"] for r in run('runs("ト、夜。ー！")')], [True] * 6)
        self.assertEqual([r["text"] for r in run('runs("「夜、光。」")')], ["﹁", "夜", "︑", "光", "︒", "﹂"])

    def test_kanji_date(self):
        self.assertEqual(run("tateDate(new Date(2026, 11, 3))"), "十二月三日　木曜日")
        self.assertEqual(run("[kanji(10), kanji(20), kanji(31)]"), ["十", "二十", "三十一"])


    def test_the_wrong_password_shakes_through_the_keyframes_and_settles(self):
        self.assertEqual(run("[0, 0.2, 0.4, 0.6, 0.8, 1].map(shake)"), [0, -14, 12, -8, 4, 0])
        self.assertAlmostEqual(run("shake(0.1)"), -7)
        self.assertEqual(run("[shake(-1), shake(2)]"), [0, 0])

    def test_the_wallpaper_lens_brightens(self):
        got = run("WALL_LENS")
        self.assertEqual(len(got), 11)
        self.assertEqual(got[0], 0)
        self.assertGreater(got[5], 0.8)  # the midtone comes up 1.7×
        self.assertEqual(got[10], 1)

    def test_a_season_span_names_one_month_or_both(self):
        months = '["January","February","March","April","May","June","July","August","September","October","November","December"]'
        self.assertEqual(run(f"span({{month: 12, day: 2, until: {{month: 12, day: 6}}}}, {months})"), "2–6 December")
        self.assertEqual(run(f"span({{month: 11, day: 27, until: {{month: 12, day: 1}}}}, {months})"), "27 November – 1 December")

if __name__ == "__main__":
    unittest.main()
