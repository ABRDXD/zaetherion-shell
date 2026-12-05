"""The Fluid dock's pinned apps (Z250): Impasto's `dockPinned`, kept by the core so they outlive the view.

Stored in the state directory as dock.json: {"version": 1, "pins": [app id, …], "shown": bool}, pins in the dock's
order; `shown` is the desktop menu's Hide dock / Show dock (Impasto's `dockEnabled`), on unless saved off. Ids are the
launcher's (core/launcher.py, a desktop entry's id). A first run, or a file that can't be read, shows DEFAULT_PINS
and writes nothing until the pins change. Pinning needs an app the launcher's list holds; a pin whose app has gone
keeps its place (Impasto's rule), so it can still be moved and unpinned.
"""
from __future__ import annotations

import logging
import re
from pathlib import Path

from core.errors import OpError, bad_args
from core.store import read_json, write_json

log = logging.getLogger("fart.dock")

VERSION = 1
# Astra's preview pins (3 Dec): the browser, the file manager, the terminal.
DEFAULT_PINS = ("firefox", "org.gnome.Nautilus", "kitty")
APP_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.+-]{0,127}")
MAX_PINS = 32  # far more than a 1920 px dock holds at 44 px


def valid_id(value) -> bool:
    return isinstance(value, str) and APP_ID.fullmatch(value) is not None


def clean_pins(value) -> list | None:
    """Saved pins, checked: unknown entries and repeats dropped, order kept; None when it isn't a list."""
    if not isinstance(value, list):
        return None
    pins: list = []
    for entry in value:
        if valid_id(entry) and entry not in pins and len(pins) < MAX_PINS:
            pins.append(entry)
    return pins


class Dock:
    def __init__(self, state_dir: Path, known=lambda app_id: True):
        self.path = state_dir / "dock.json"
        self.known = known  # app id → whether the launcher's list holds it
        self.on_change = lambda: None
        missing = object()
        try:
            saved = read_json(self.path, missing)
        except ValueError as error:
            log.warning("%s; using the default pins", error)
            saved = missing
        pins = clean_pins(saved.get("pins")) if isinstance(saved, dict) else None
        if saved is not missing and pins is None:
            log.warning("dock.json: no list of pins; using the default pins")
        self.pins = list(DEFAULT_PINS) if pins is None else pins
        shown = saved.get("shown") if isinstance(saved, dict) else None
        self.shown = shown if isinstance(shown, bool) else True

    def snapshot(self) -> dict:
        return {"pins": list(self.pins), "shown": self.shown}

    def _commit(self, pins: list, shown: bool) -> dict:
        if pins != self.pins or shown != self.shown:
            self.pins, self.shown = pins, shown
            write_json(self.path, {"version": VERSION, "pins": pins, "shown": shown})
            self.on_change()
        return self.snapshot()

    def show(self, on) -> dict:
        """The dock on or off on every screen; the pins are kept either way."""
        if not isinstance(on, bool):
            raise bad_args("on must be true or false")
        return self._commit(self.pins, on)

    @staticmethod
    def _id(app_id) -> str:
        if not valid_id(app_id):
            raise bad_args("id must be an app id: letters, digits and _ . + -, at most 128")
        return app_id

    def pin(self, app_id) -> dict:
        """Kept at the end, as Impasto's menu does; pinning a pinned app changes nothing."""
        app_id = self._id(app_id)
        if app_id in self.pins:
            return self.snapshot()
        if not self.known(app_id):
            raise OpError("unknown-app", f"no app {app_id!r} in the list")
        if len(self.pins) >= MAX_PINS:
            raise bad_args(f"at most {MAX_PINS} pins")
        return self._commit(self.pins + [app_id], self.shown)

    def unpin(self, app_id) -> dict:
        app_id = self._id(app_id)
        return self._commit([pin for pin in self.pins if pin != app_id], self.shown)

    def move(self, app_id, to) -> dict:
        """A pin to another place in the pinned run (a drag's drop), the others closing up behind it."""
        app_id = self._id(app_id)
        if app_id not in self.pins:
            raise bad_args(f"{app_id!r} isn't pinned")
        if isinstance(to, bool) or not isinstance(to, int) or not 0 <= to < len(self.pins):
            raise bad_args(f"to must be a place 0-{len(self.pins) - 1}")
        pins = [pin for pin in self.pins if pin != app_id]
        pins.insert(to, app_id)
        return self._commit(pins, self.shown)
