"""view/rooms/Lead.js: Home's lead story (Z256), under Node."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]


def run(expression):
    body = "\n".join(l for l in (ROOT / "view/rooms/Lead.js").read_text().splitlines() if not l.startswith(".pragma"))
    out = subprocess.run(["node", "-e", body + f"\nprocess.stdout.write(JSON.stringify({expression}));"],
                         capture_output=True, text=True, check=True)
    return json.loads(out.stdout)


CLOCK = '{hour: "21", minute: "51", day: "Saturday 5 December"}'


@unittest.skipUnless(shutil.which("node"), "needs Node")
class Lead(unittest.TestCase):
    def test_a_finished_timer_leads_over_everything(self):
        got = run('pick({timer: {state: "done", note: "Countdown"}, tasks: {open: 7, late: 1}, inbox: {unread: 3}, clock: %s})' % CLOCK)
        self.assertEqual((got["room"], got["headline"], got["alarm"]), ("timers", "Countdown done.", True))

    def test_a_running_timer_leads_over_late_tasks(self):
        got = run('pick({timer: {state: "running", figure: "18:42", note: "Focus 1"}, tasks: {open: 7, late: 1}, clock: %s})' % CLOCK)
        self.assertEqual((got["room"], got["figure"], got["alarm"]), ("timers", "18:42", False))

    def test_late_tasks_lead_over_the_inbox_and_name_the_first(self):
        got = run('pick({timer: {state: "idle"}, tasks: {open: 7, late: 1, firstLate: "Renew the library card"}, inbox: {unread: 2}})')
        self.assertEqual(got["room"], "tasks")
        self.assertEqual(got["figure"], "07")
        self.assertEqual(got["headline"], "Seven open, one late: Renew the library card.")
        self.assertTrue(got["alarm"])

    def test_the_inbox_then_open_tasks(self):
        got = run('pick({tasks: {open: 2, late: 0}, inbox: {unread: 1, summary: "A message from Guest.", app: "Mail"}})')
        self.assertEqual((got["room"], got["figure"], got["kicker"], got["headline"]), ("notifications", "01", "Inbox · Mail", "A message from Guest."))
        got = run('pick({tasks: {open: 14, late: 0, next: "Call home"}, inbox: {unread: 0}})')
        self.assertEqual((got["room"], got["figure"], got["headline"]), ("tasks", "14", "14 open. Next: Call home."))

    def test_held_timers_do_not_lead_and_an_empty_day_shows_the_hour(self):
        got = run('pick({timer: {state: "held", figure: "05:00"}, tasks: {open: 0, late: 0}, inbox: {unread: 0}, clock: %s})' % CLOCK)
        self.assertEqual((got["room"], got["figure"], got["headline"]), ("", "21", "Saturday 5 December. Nothing waiting."))

    def test_nothing_known_is_not_an_error(self):
        self.assertEqual(run("pick({})")["room"], "")


if __name__ == "__main__":
    unittest.main()
