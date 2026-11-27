"""The study log (STUDENT_PLAN S4, core/study/log.py): a pomodoro's subject, a line in study-log.jsonl and one in the
day's daily note for each focus phase that runs to its end. Every vault here is a temporary folder."""
from datetime import datetime
import json
from pathlib import Path
import tempfile
import unittest

import core_fakes
from core.app import Core
from core.errors import OpError
from core.study import log as study_log
from core.study.log import StudyLog
from core.timers import Timers


class Base:
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.dir = Path(temp.name)
        self.state = self.dir / "state"
        self.state.mkdir()
        self.vault = self.dir / "Notes"
        self.vault.mkdir()
        self.clock, self.scheduler, self.profile, self.host = core_fakes.fakes()

    def timers(self, vault=True):
        timers = Timers(self.clock, self.scheduler, self.host, self.state)
        self.log = StudyLog(self.state, self.vault if vault else None)
        timers.subjects = lambda subject, topic: (study_log.subject_arg(subject), study_log.topic_arg(topic))
        timers.on_focus_end.append(self.log.focus_ended)
        return timers

    def day(self):
        return datetime.fromtimestamp(self.clock.real).astimezone().strftime("%Y-%m-%d")

    def note(self):
        path = self.vault / "Daily" / f"{self.day()}.md"
        return path.read_text() if path.exists() else None


class StudyLogTests(Base, unittest.TestCase):
    def test_a_finished_focus_phase_is_logged_and_noted(self):
        timers = self.timers()
        timers.start("pomodoro", subject="physics", topic="rotational dynamics")
        self.assertEqual((timers.snapshot()["pomodoro"]["subject"], timers.snapshot()["pomodoro"]["topic"]),
                         ("Physics", "rotational dynamics"))
        self.clock.advance(1500)
        entries = self.log.entries()
        self.assertEqual(len(entries), 1)
        self.assertEqual({k: entries[0][k] for k in ("day", "seconds", "subject", "topic")},
                         {"day": self.day(), "seconds": 1500, "subject": "Physics", "topic": "rotational dynamics"})
        self.assertEqual(entries[0]["end"], round(self.clock.real * 1000))
        self.assertEqual(self.note(), "- 25 min Physics · rotational dynamics\n")

    def test_breaks_are_not_logged_and_the_next_focus_is(self):
        timers = self.timers()
        timers.start("pomodoro", subject="JEE maths")
        self.clock.advance(1500)  # focus ends
        self.clock.advance(300)  # break ends
        self.assertEqual(len(self.log.entries()), 1)
        self.clock.advance(1500)  # the second focus ends
        self.assertEqual([e["subject"] for e in self.log.entries()], ["JEE Maths", "JEE Maths"])
        self.assertEqual(self.note(), "- 25 min JEE Maths\n- 25 min JEE Maths\n")

    def test_a_reset_or_paused_focus_is_not_logged(self):
        timers = self.timers()
        timers.start("pomodoro", subject="Chemistry")
        self.clock.advance(600)
        timers.reset("pomodoro")
        self.clock.advance(3000)
        timers.start("pomodoro", subject="Chemistry")
        timers.toggle("pomodoro")
        self.clock.advance(3000)
        self.assertEqual(self.log.entries(), [])
        self.assertIsNone(self.note())

    def test_without_a_subject_it_is_focus(self):
        timers = self.timers()
        timers.start("pomodoro", focus=60)
        self.clock.advance(60)
        self.assertIsNone(self.log.entries()[0]["subject"])
        self.assertEqual(self.note(), "- 1 min focus\n")

    def test_subject_and_topic_are_checked(self):
        timers = self.timers()
        for kwargs in [{"subject": "Maths"}, {"subject": "biology"}, {"subject": 3}, {"topic": "a\nb"},
                       {"topic": "x" * 81}, {"topic": 5}]:
            with self.assertRaises(OpError, msg=kwargs):
                timers.start("pomodoro", **kwargs)
        with self.assertRaises(OpError):
            timers.start("countdown", 60, subject="Physics")
        timers.start("pomodoro", subject="  olympiad maths ")
        self.assertEqual(timers.snapshot()["pomodoro"]["subject"], "Olympiad Maths")  # Olympiad and JEE stay apart

    def test_the_subject_survives_a_restart(self):
        self.timers().start("pomodoro", subject="Astrophysics", topic="HR diagram")
        again = self.timers()
        self.assertEqual((again.snapshot()["pomodoro"]["subject"], again.snapshot()["pomodoro"]["topic"]),
                         ("Astrophysics", "HR diagram"))
        self.clock.advance(1500)
        self.assertEqual(self.log.entries()[0]["topic"], "HR diagram")

    def test_the_owners_last_line_is_never_joined(self):
        (self.vault / "Daily").mkdir()
        (self.vault / "Daily" / f"{self.day()}.md").write_text("# Today\nread Irodov ch. 1")
        timers = self.timers()
        timers.start("pomodoro", subject="Physics")
        self.clock.advance(1500)
        self.assertEqual(self.note(), "# Today\nread Irodov ch. 1\n- 25 min Physics\n")

    def test_no_vault_or_a_missing_one_gets_no_note(self):
        timers = self.timers(vault=False)
        timers.start("pomodoro", subject="Physics")
        self.clock.advance(1500)
        self.assertEqual(len(self.log.entries()), 1)
        self.assertFalse((self.vault / "Daily").exists())
        gone = StudyLog(self.state, self.dir / "nowhere")
        gone.focus_ended(0, 60, "Physics", None)
        self.assertFalse((self.dir / "nowhere").exists())  # the vault itself is never created

    def test_a_failing_log_never_stops_the_timer(self):
        timers = self.timers()
        timers.on_focus_end.insert(0, lambda *args: 1 / 0)
        timers.start("pomodoro", subject="Physics")
        with self.assertLogs("fart.timers", "ERROR"):
            self.clock.advance(1500)
        self.assertEqual(timers.snapshot()["pomodoro"]["phase"], "break")
        self.assertEqual(len(self.log.entries()), 1)

    def test_a_damaged_log_line_is_skipped(self):
        log = StudyLog(self.state, None)
        log.focus_ended(1000, 60, "Physics", None)
        with (self.state / "study-log.jsonl").open("a") as f:
            f.write("{not json\n[]\n")
        log.focus_ended(2000, 60, "Chemistry", None)
        self.assertEqual([e["subject"] for e in log.entries()], ["Physics", "Chemistry"])


class CoreTests(Base, unittest.IsolatedAsyncioTestCase):
    async def no_spawn(self):
        raise OSError("no view in this test")

    async def test_a_core_built_without_a_vault_never_writes_notes(self):
        # Only fartd passes the vault (FART_VAULT or ~/Notes): a test's core can't reach the owner's notes.
        core = Core(self.clock, self.scheduler, self.host, self.state, spawn=self.no_spawn)
        self.assertIsNone(core.vault)
        self.assertIsNone(core.study_log.vault)

    async def test_the_core_wires_subjects_and_the_log(self):
        core = Core(self.clock, self.scheduler, self.host, self.state, spawn=self.no_spawn, vault=self.vault)
        core.timers.start("pomodoro", subject="physics")
        self.clock.advance(1500)
        self.assertEqual(self.note(), "- 25 min Physics\n")
        self.assertEqual(json.loads((self.state / "study-log.jsonl").read_text())["subject"], "Physics")


if __name__ == "__main__":
    unittest.main()
