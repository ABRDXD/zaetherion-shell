"""tools/frontend (Z240, Z249): the switch between ZÆTHERION's frontend, DMS's own and Impasto's own, planned without
running anything.

The plan is pure, so every case is checked here: which settings the core restarts with, the lock's order (DMS's own
lock before the restart; ours after it), refusals, and the saved choice that tools/session-start reads at login.
"""
from importlib.machinery import SourceFileLoader
import importlib.util
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
_loader = SourceFileLoader("frontend", str(ROOT / "tools/frontend"))
_spec = importlib.util.spec_from_loader("frontend", _loader)
assert _spec is not None
frontend = importlib.util.module_from_spec(_spec)
_loader.exec_module(frontend)

QUIET = Path("/state/zaetherion/dms-quiet")
OURS_ENV = {"FART_RESIDENT_VIEW": "1", "FART_RESIDENT_DIR": str(QUIET), "FART_NOTIFICATION_SERVER": "1",
            "FART_VIEW_ENTRY": str(ROOT / "shell-dms.qml"), "FART_HOST": "serpantinum", "FART_SUPERVISE": "dms"}
DMS_ENV = {"FART_HOST": "serpantinum", "FART_SUPERVISE": "dms"}
IMPASTO_ENV = {"FART_HOST": "serpantinum", "FART_SUPERVISE": "none", "FART_FRONTEND": "impasto",
               "FART_VIEW_ENTRY": str(ROOT / "shell-dms.qml")}
NOTHING = {"frontend": "zaetherion", "lock": ""}


def plan(target, core_env, lock_on=False, previous=NOTHING, fits=(True, ""), stock=False):
    return frontend.plan(target, core_env, lock_on, previous, QUIET, fits, stock)


class Plan(unittest.TestCase):
    def test_to_dms_gives_the_lock_back_first_and_clears_our_settings(self):
        p = plan("dms", dict(OURS_ENV, FART_LOCK="own"), lock_on=True)
        self.assertEqual(p["before"], [[sys.executable, str(ROOT / "tools/lock_switch.py"), "off"]])
        self.assertEqual(sorted(p["restart"]), sorted([f"FART_VIEW_ENTRY={ROOT / 'shell-dms.qml'}", "FART_RESIDENT_VIEW=",
                                                       "FART_RESIDENT_DIR=", "FART_NOTIFICATION_SERVER=", "FART_LOCK=",
                                                       "FART_FRONTEND=dms", "FART_SUPERVISE="]))
        self.assertEqual(p["after"], [])
        self.assertEqual(p["save"], {"frontend": "dms", "lock": "own"})

    def test_to_dms_without_our_lock_touches_no_lock(self):
        p = plan("dms", OURS_ENV)
        self.assertEqual(p["before"], [])
        self.assertEqual(p["save"], {"frontend": "dms", "lock": ""})

    def test_back_restores_what_login_sets_and_our_lock_after_the_restart(self):
        p = plan("zaetherion", DMS_ENV, previous={"frontend": "dms", "lock": "own"})
        self.assertEqual(p["before"], [])
        self.assertEqual(p["restart"], [f"FART_VIEW_ENTRY={ROOT / 'shell-dms.qml'}", "FART_RESIDENT_VIEW=1",
                                        f"FART_RESIDENT_DIR={QUIET}", "FART_NOTIFICATION_SERVER=1", "FART_LOCK=own",
                                        "FART_FRONTEND=", "FART_SUPERVISE="])
        self.assertEqual(p["after"], [[sys.executable, str(ROOT / "tools/lock_switch.py"), "on"]])
        self.assertEqual(p["save"], {"frontend": "zaetherion", "lock": "own"})

    def test_back_without_our_lock_keeps_dms_lock(self):
        p = plan("zaetherion", DMS_ENV)
        self.assertIn("FART_LOCK=", p["restart"])
        self.assertEqual(p["after"], [])

    def test_the_settings_match_session_start(self):
        """The settings are exactly the ones tools/session-start exports for each frontend."""
        start = (ROOT / "tools/session-start").read_text()
        resident = next(l for l in start.splitlines() if "export FART_RESIDENT_VIEW=1" in l)
        names = sorted(["FART_VIEW_ENTRY"] + [part.split("=", 1)[0] for part in resident.split()[1:]])
        self.assertEqual(names, sorted(frontend.OURS))
        self.assertIn('export FART_VIEW_ENTRY="$ROOT/shell-dms.qml"\n', start)  # every branch, before the choice
        self.assertIn("    export FART_FRONTEND=dms\n", start)
        back = plan("zaetherion", DMS_ENV)["restart"]
        self.assertEqual(sorted(a.split("=", 1)[0] for a in back),
                         sorted(frontend.OURS + ("FART_LOCK", "FART_FRONTEND", "FART_SUPERVISE")))
        self.assertIn("    export FART_FRONTEND=impasto FART_SUPERVISE=none\n", start)
        self.assertIn('[ "$FRONTEND" != impasto ] && python3 "$ROOT/tools/lock_switch.py" is-on', start)
        self.assertIn('python3 -I "$ROOT/tools/frontend" start-impasto', start)

    def test_dms_mode_never_falls_back_to_the_serpantinum_shell(self):
        # 26 Nov: with the entry cleared, the core started shell.qml; its Serpantinum adapter started Serpantinum.
        restart = plan("dms", OURS_ENV)["restart"]
        self.assertIn(f"FART_VIEW_ENTRY={ROOT / 'shell-dms.qml'}", restart)
        self.assertNotIn("FART_VIEW_ENTRY=", restart)

    def test_already_there_changes_nothing_and_never_drops_the_lock(self):
        # Found by a dry run on the live core (26 Nov): "zaetherion" while on it would have cleared FART_LOCK.
        self.assertEqual(plan("zaetherion", dict(OURS_ENV, FART_LOCK="own"), lock_on=True), {"already": "zaetherion"})
        self.assertEqual(plan("dms", DMS_ENV), {"already": "dms"})

    def test_refusals(self):
        self.assertIn("refused", plan("dms", None))
        self.assertIn("refused", plan("plasma", OURS_ENV))
        self.assertIn("quiet copy", plan("zaetherion", DMS_ENV, fits=(False, "dms 1.5 changed"))["refused"])
        self.assertIn("stock-notifications", plan("zaetherion", DMS_ENV, stock=True)["refused"])

    def test_to_impasto_stops_dms_and_our_view_then_starts_impasto_on_its_keys(self):
        p = plan("impasto", dict(OURS_ENV, FART_LOCK="own"), lock_on=True)
        self.assertEqual(p["before"], [])  # DMS won't run, so its lock command doesn't matter
        self.assertEqual(sorted(p["restart"]), sorted([f"FART_VIEW_ENTRY={ROOT / 'shell-dms.qml'}", "FART_RESIDENT_VIEW=",
                                                       "FART_RESIDENT_DIR=", "FART_NOTIFICATION_SERVER=", "FART_LOCK=",
                                                       "FART_FRONTEND=impasto", "FART_SUPERVISE=none"]))
        self.assertEqual(p["after"], frontend.RELOAD + frontend.IMPASTO_UP)  # keys first, then the shell
        self.assertEqual(p["save"], {"frontend": "impasto", "lock": "own"})  # kept for the way back
        self.assertEqual(plan("impasto", DMS_ENV)["after"], frontend.RELOAD + frontend.IMPASTO_UP)

    def test_leaving_impasto_stops_it_first_and_gives_the_keys_back(self):
        for target, env in (("zaetherion", IMPASTO_ENV), ("dms", IMPASTO_ENV)):
            p = plan(target, env, previous={"frontend": "impasto", "lock": "own"})
            self.assertEqual(p["before"][0], frontend.IMPASTO_DOWN[0], target)
            self.assertEqual(p["after"][0], frontend.RELOAD[0], target)
            self.assertIn("FART_SUPERVISE=", p["restart"])  # DMS supervised again
        back = plan("zaetherion", IMPASTO_ENV, previous={"frontend": "impasto", "lock": "own"})
        self.assertEqual(back["after"][-1], [sys.executable, str(ROOT / "tools/lock_switch.py"), "on"])
        # A refusal stops nothing: Impasto stays up.
        self.assertEqual(set(plan("zaetherion", IMPASTO_ENV, fits=(False, "x"))), {"refused"})
        self.assertEqual(plan("impasto", IMPASTO_ENV), {"already": "impasto"})

    def test_impasto_is_stopped_by_its_config_only(self):
        # `qs kill` with no config selects the default one (~/.config/quickshell): never DMS's or ours.
        self.assertIn("qs kill ", frontend.IMPASTO_DOWN[0][-1])
        self.assertNotIn("pkill -x qs", frontend.IMPASTO_DOWN[0][-1])
        self.assertNotIn("pkill -x quickshell", frontend.IMPASTO_DOWN[0][-1])

    def test_running_reads_the_resident_view(self):
        self.assertEqual(frontend.running(IMPASTO_ENV), "impasto")
        self.assertEqual(frontend.running(OURS_ENV), "zaetherion")
        self.assertEqual(frontend.running(DMS_ENV), "dms")
        self.assertIsNone(frontend.running(None))


class Saved(unittest.TestCase):
    def test_missing_broken_or_odd_files_mean_zaetherion(self):
        with tempfile.TemporaryDirectory() as tmp:
            env = {"XDG_STATE_HOME": tmp}
            self.assertEqual(frontend.saved(env), NOTHING)
            (Path(tmp) / "zaetherion").mkdir()
            for text in ("{", "[]", '{"frontend": "plasma", "lock": "yes"}'):
                (Path(tmp) / "zaetherion/frontend.json").write_text(text)
                self.assertEqual(frontend.saved(env), NOTHING, text)

    def test_round_trip_and_what_session_start_reads(self):
        with tempfile.TemporaryDirectory() as tmp:
            env = {"XDG_STATE_HOME": tmp}
            frontend.save({"frontend": "impasto", "lock": ""}, env)
            self.assertEqual(frontend.saved(env), {"frontend": "impasto", "lock": ""})
            frontend.save({"frontend": "dms", "lock": "own"}, env)
            self.assertEqual(frontend.saved(env), {"frontend": "dms", "lock": "own"})
            # tools/session-start runs exactly this and compares the output with "impasto" and "dms".
            out = subprocess.run([sys.executable, "-I", str(ROOT / "tools/frontend"), "saved"], capture_output=True,
                                 text=True, env=dict(os.environ, XDG_STATE_HOME=tmp))
            self.assertEqual((out.returncode, out.stdout), (0, "dms\n"))
            start = (ROOT / "tools/session-start").read_text()
            self.assertIn('FRONTEND=$(python3 -I "$ROOT/tools/frontend" saved 2>/dev/null)', start)
            self.assertIn('elif [ "$FRONTEND" = dms ]; then', start)


if __name__ == "__main__":
    unittest.main()
