"""core/dock.py: the Fluid dock's pins (Z250), in order, kept across a restart."""
import json
import os
import tempfile
import unittest
from pathlib import Path

import core_fakes  # noqa: F401  (puts the repository on sys.path)
from core.dock import DEFAULT_PINS, MAX_PINS, Dock
from core.errors import OpError

APPS = {"firefox", "org.gnome.Nautilus", "kitty", "org.gnome.Calculator", "code-oss"}


class DockTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.dir = Path(temp.name)
        self.path = self.dir / "dock.json"

    def dock(self, apps=APPS):
        return Dock(self.dir, known=lambda app_id: app_id in apps)

    def test_a_first_run_has_the_three_default_pins_and_writes_nothing(self):
        self.assertEqual(self.dock().snapshot(), {"pins": list(DEFAULT_PINS), "shown": True})
        self.assertEqual(DEFAULT_PINS, ("firefox", "org.gnome.Nautilus", "kitty"))
        self.assertFalse(self.path.exists())

    def test_pins_keep_their_order_and_survive_a_restart(self):
        d = self.dock()
        published = []
        d.on_change = lambda: published.append(1)
        d.pin("code-oss")
        d.move("code-oss", 0)
        d.unpin("org.gnome.Nautilus")
        self.assertEqual(published, [1, 1, 1])
        self.assertEqual(self.dock().snapshot()["pins"], ["code-oss", "firefox", "kitty"])
        self.assertEqual(json.loads(self.path.read_text()), {"version": 1, "pins": ["code-oss", "firefox", "kitty"], "shown": True})
        self.assertEqual(self.path.stat().st_mode & 0o777, 0o600)

    def test_the_dock_turns_off_and_on_and_remembers_it_with_the_pins(self):
        d = self.dock()
        published = []
        d.on_change = lambda: published.append(1)
        self.assertEqual(d.show(False), {"pins": list(DEFAULT_PINS), "shown": False})
        self.assertEqual(d.show(False)["shown"], False)  # again: no change
        self.assertEqual(published, [1])
        self.assertEqual(self.dock().snapshot()["shown"], False)
        d.pin("code-oss")  # pinning while it's off keeps it off
        self.assertEqual(self.dock().snapshot(), {"pins": list(DEFAULT_PINS) + ["code-oss"], "shown": False})
        self.assertTrue(d.show(True)["shown"])
        self.assertTrue(self.dock().snapshot()["shown"])

    def test_show_takes_only_true_or_false(self):
        for bad in ("no", 0, None):
            with self.assertRaises(OpError):
                self.dock().show(bad)
        self.path.write_text('{"version": 1, "pins": ["kitty"], "shown": "no"}')
        self.assertEqual(self.dock().snapshot(), {"pins": ["kitty"], "shown": True})

    def test_move_takes_the_pin_out_and_puts_it_at_the_place(self):
        d = self.dock()
        self.assertEqual(d.move("firefox", 2)["pins"], ["org.gnome.Nautilus", "kitty", "firefox"])
        self.assertEqual(d.move("firefox", 1)["pins"], ["org.gnome.Nautilus", "firefox", "kitty"])
        self.assertEqual(d.move("kitty", 0)["pins"], ["kitty", "org.gnome.Nautilus", "firefox"])

    def test_no_change_writes_nothing_and_publishes_nothing(self):
        d = self.dock()
        published = []
        d.on_change = lambda: published.append(1)
        d.pin("kitty")  # already pinned
        d.unpin("code-oss")  # not pinned
        d.move("firefox", 0)  # already there
        self.assertEqual(published, [])
        self.assertFalse(self.path.exists())

    def test_a_pinned_app_is_never_pinned_twice(self):
        d = self.dock()
        d.pin("code-oss")
        d.pin("code-oss")
        self.assertEqual(d.snapshot()["pins"].count("code-oss"), 1)

    def test_pinning_needs_an_app_the_list_holds(self):
        d = self.dock(apps=set())
        with self.assertRaises(OpError) as caught:
            d.pin("code-oss")
        self.assertEqual(caught.exception.code, "unknown-app")
        self.assertFalse(self.path.exists())

    def test_a_pin_whose_app_has_gone_keeps_its_place_and_can_be_moved_and_unpinned(self):
        self.path.write_text(json.dumps({"version": 1, "pins": ["gone", "kitty"]}))
        d = self.dock()
        self.assertEqual(d.snapshot()["pins"], ["gone", "kitty"])
        self.assertEqual(d.move("gone", 1)["pins"], ["kitty", "gone"])
        self.assertEqual(d.unpin("gone")["pins"], ["kitty"])

    def test_bad_ids_and_places_are_refused_at_the_socket(self):
        d = self.dock()
        for bad in (None, 5, "", " kitty", "a b", "a/b", "../x", "-kitty", "é", "a" * 129, ["kitty"]):
            for call in (lambda: d.pin(bad), lambda: d.unpin(bad), lambda: d.move(bad, 0)):
                with self.subTest(bad=bad), self.assertRaises(OpError) as caught:
                    call()
                self.assertEqual(caught.exception.code, "bad-args")
        for to in (-1, 3, True, 1.0, "1", None):
            with self.subTest(to=to), self.assertRaises(OpError):
                d.move("kitty", to)
        with self.assertRaises(OpError):
            d.move("code-oss", 0)  # not pinned
        self.assertEqual(d.snapshot()["pins"], list(DEFAULT_PINS))
        self.assertFalse(self.path.exists())

    def test_at_most_max_pins(self):
        apps = {f"app{n}" for n in range(MAX_PINS + 1)}
        d = self.dock(apps)
        for pin in list(d.pins):
            d.unpin(pin)
        for n in range(MAX_PINS):
            d.pin(f"app{n}")
        with self.assertRaises(OpError):
            d.pin(f"app{MAX_PINS}")

    def test_a_saved_file_loses_repeats_and_bad_entries_and_keeps_its_order(self):
        self.path.write_text(json.dumps({"version": 1, "pins": ["kitty", "kitty", 5, "a b", None, "firefox"]}))
        self.assertEqual(self.dock().snapshot()["pins"], ["kitty", "firefox"])

    def test_an_empty_saved_list_stays_empty(self):
        d = self.dock()
        for pin in list(d.pins):
            d.unpin(pin)
        self.assertEqual(self.dock().snapshot()["pins"], [])

    def test_a_corrupt_file_shows_the_defaults_and_is_left_alone(self):
        for text in ("{not json", "[" * 100000, "[]", '{"pins": "kitty"}', "null", '"x"'):
            with self.subTest(text=text[:12]):
                self.path.write_text(text)
                with self.assertLogs("fart.dock", "WARNING"):
                    self.assertEqual(self.dock().snapshot()["pins"], list(DEFAULT_PINS))
                self.assertEqual(self.path.read_text(), text)

    def test_a_write_replaces_the_file_whole(self):
        d = self.dock()
        d.pin("code-oss")
        leftovers = [name for name in os.listdir(self.dir) if name.endswith(".tmp")]
        self.assertEqual(leftovers, [])


if __name__ == "__main__":
    unittest.main()
