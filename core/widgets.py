"""Desktop widgets' layout (Z46, Z85, Z86): where each widget sits on each monitor, per layout preset.

Stored in the state directory as widgets.json. A pose is on the display's 12-column grid: the first column (0-11),
the span in columns, the centre's height as a share of the screen's height, and the angle in degrees. Layouts are
named presets ("Default" first); each holds a pose per monitor (by connector name) and widget. A monitor with no
saved pose shows the widget at its default pose. `shown` turns them all off and on, keeping every pose. Face settings are kept beside the layouts and are never changed
by placing a widget (resetting the face keeps the pose).

`board` is Fluid's control centre (Impasto's arranged blocks): a list of {key, id, col, row, size}, plus `tiles` (the
toggles chosen for a toggles block, in order) where set, or None for the shipped default. The core checks only the shape; the view drops blocks it has no face for and settles overlaps.
"""
from __future__ import annotations

import logging
import re
from pathlib import Path

from core.errors import bad_args
from core.store import read_json, write_json

log = logging.getLogger("fart.widgets")

COLUMNS = 12
DEFAULT_POSE = {"column": 2, "span": 8, "y": 0.42, "angle": 0}  # the clock's
# Each widget's smallest span and default pose. The music widget (Z245, shown while a player is) sits centred under
# the clock: four columns (605 × 252 on 1920 × 1080; six were too big, owner 29 Nov), its centre at 71 %.
WIDGETS = {"clock": {"minSpan": 3, "pose": DEFAULT_POSE},
           "music": {"minSpan": 3, "pose": {"column": 4, "span": 4, "y": 0.71, "angle": 0}},
           # Angular desktop notes (Z245, Astra's face): top right, clear of the clock and the island.
           "notes": {"minSpan": 2, "pose": {"column": 9, "span": 3, "y": 0.16, "angle": 0}}}
# The ink is "auto" (owner, 25 Nov): the palette's ink or background, whichever reads on the wallpaper.
FACE = {"spacing": "original", "date": "full", "hours": 24, "ink": "auto"}
VERSION = 2
DEFAULT_LAYOUT = "Default"
MAX_LAYOUTS = 12
MAX_MONITORS = 16
NAME = re.compile(r"[^\x00-\x1f]{1,32}")
MONITOR = re.compile(r"[A-Za-z0-9_.:-]{1,64}")
BLOCK_NAME = re.compile(r"[a-z0-9-]{1,32}")
BLOCK_SIZE = re.compile(r"[1-8]x[1-8]")
MAX_BLOCKS = 48  # a 6 × 8 board of 1 × 1 blocks
MAX_TILES = 32  # far more toggles than any block shows


def clean_pose(widget: str, pose) -> dict | None:
    """A saved or sent pose, checked; None when it isn't one."""
    if not isinstance(pose, dict):
        return None
    column, span, y, angle = (pose.get(k) for k in ("column", "span", "y", "angle"))
    if not (isinstance(column, int) and isinstance(span, int) and isinstance(angle, int)):
        return None
    if any(isinstance(v, bool) for v in (column, span, angle, y)) or not isinstance(y, (int, float)):
        return None
    if not (WIDGETS[widget]["minSpan"] <= span <= COLUMNS and 0 <= column <= COLUMNS - span):
        return None
    if not (0.0 <= y <= 1.0 and -180 <= angle <= 180):
        return None
    return {"column": column, "span": span, "y": round(float(y), 4), "angle": angle}


def clean_board(rows) -> list | None:
    """A saved or sent control-centre board, checked; None when it isn't one."""
    if not isinstance(rows, list) or len(rows) > MAX_BLOCKS:
        return None
    kept, keys = [], set()
    for row in rows:
        if not isinstance(row, dict):
            return None
        key, block, col, line, size = (row.get(k) for k in ("key", "id", "col", "row", "size"))
        if not all(isinstance(v, str) for v in (key, block, size)) or not BLOCK_NAME.fullmatch(key) \
                or not BLOCK_NAME.fullmatch(block) or not BLOCK_SIZE.fullmatch(size) or key in keys:
            return None
        if any(isinstance(v, bool) or not isinstance(v, int) or not 0 <= v < 8 for v in (col, line)):
            return None
        tiles = row.get("tiles")
        if tiles is not None and (not isinstance(tiles, list) or len(tiles) > MAX_TILES
                                  or not all(isinstance(t, str) and BLOCK_NAME.fullmatch(t) for t in tiles)
                                  or len(set(tiles)) < len(tiles)):
            return None
        keys.add(key)
        kept.append({"key": key, "id": block, "col": col, "row": line, "size": size} | ({"tiles": list(tiles)} if tiles is not None else {}))
    return kept


class Widgets:
    def __init__(self, state_dir: Path):
        self.path = state_dir / "widgets.json"
        self.on_change = lambda: None
        try:
            saved = read_json(self.path, {}) or {}
        except ValueError as error:
            log.warning("%s; using defaults", error)
            saved = {}
        if not isinstance(saved, dict):
            saved = {}
        layouts: dict = {}
        saved_layouts = saved.get("layouts")
        for name, monitors in (saved_layouts.items() if isinstance(saved_layouts, dict) else ()):
            if not (isinstance(name, str) and NAME.fullmatch(name)) or not isinstance(monitors, dict) or len(layouts) >= MAX_LAYOUTS:
                continue
            kept = {}
            for monitor, poses in monitors.items():
                if not (isinstance(monitor, str) and MONITOR.fullmatch(monitor)) or not isinstance(poses, dict):
                    continue
                good = {w: p for w, p in ((w, clean_pose(w, p)) for w, p in poses.items() if w in WIDGETS) if p}
                if good and len(kept) < MAX_MONITORS:
                    kept[monitor] = good
            layouts[name] = kept
        layouts.setdefault(DEFAULT_LAYOUT, {})
        layout = saved.get("layout")
        face = saved.get("face")
        face = face if isinstance(face, dict) else {}
        # Version 1 files hold "original" as the old default ink: no control ever offered another, so it moves to
        # the new default ("auto"). Copper and tide, set by hand, stay.
        if saved.get("version", 1) == 1 and face.get("ink") == "original":
            face = {**face, "ink": "auto"}
        shown = saved.get("shown")
        board = clean_board(saved.get("board"))
        if saved.get("board") is not None and board is None:
            log.warning("widgets.json: the control centre's board isn't valid; using the default")
        self.state = {
            "version": VERSION,
            "shown": shown if isinstance(shown, bool) else True,
            "layout": layout if isinstance(layout, str) and layout in layouts else DEFAULT_LAYOUT,
            "layouts": layouts,
            "face": {k: face[k] if face.get(k) in self._face_choices(k) else v for k, v in FACE.items()},
            "board": board,
        }

    @staticmethod
    def _face_choices(key):
        return {"spacing": ("close", "original", "wide"), "date": ("full", "short"), "hours": (12, 24),
                "ink": ("original", "copper", "tide", "auto")}[key]

    def snapshot(self) -> dict:
        layout = self.state["layouts"][self.state["layout"]]
        return {"shown": self.state["shown"], "layout": self.state["layout"], "layouts": list(self.state["layouts"]),
                "monitors": {m: dict(p) for m, p in layout.items()}, "defaults": {w: dict(spec["pose"]) for w, spec in WIDGETS.items()},
                "columns": COLUMNS, "minSpan": {w: spec["minSpan"] for w, spec in WIDGETS.items()},
                "face": dict(self.state["face"]),
                "board": [dict(row) for row in self.state["board"]] if self.state["board"] is not None else None}

    def pose(self, monitor: str, widget: str = "clock") -> dict:
        return dict(self.state["layouts"][self.state["layout"]].get(monitor, {}).get(widget, WIDGETS.get(widget, {}).get("pose", DEFAULT_POSE)))

    def _commit(self):
        write_json(self.path, self.state)
        self.on_change()

    def place(self, monitor, widget, column, span, y, angle) -> dict:
        if widget not in WIDGETS:
            raise bad_args(f"widget: {widget!r} is not one of " + ", ".join(WIDGETS))
        if not isinstance(monitor, str) or not MONITOR.fullmatch(monitor):
            raise bad_args("monitor must be a connector name")
        pose = clean_pose(widget, {"column": column, "span": span, "y": y, "angle": angle})
        if pose is None:
            raise bad_args(f"a {widget} pose is column 0-{COLUMNS - 1}, span {WIDGETS[widget]['minSpan']}-{COLUMNS} "
                           f"within the grid, y 0-1 and angle -180 to 180")
        layout = self.state["layouts"][self.state["layout"]]
        if monitor not in layout and len(layout) >= MAX_MONITORS:
            raise bad_args(f"at most {MAX_MONITORS} monitors in a layout")
        if layout.get(monitor, {}).get(widget) != pose:
            layout.setdefault(monitor, {})[widget] = pose
            self._commit()
        return self.snapshot()

    def show(self, on) -> dict:
        """Widgets on or off on every screen (owner, 24 Nov: from the desktop menu and the editor). Poses are kept."""
        if not isinstance(on, bool):
            raise bad_args("on must be true or false")
        if on != self.state["shown"]:
            self.state["shown"] = on
            self._commit()
        return self.snapshot()

    def use_layout(self, name) -> dict:
        """Switch to a layout preset; a new name starts as a copy of the current one."""
        if not isinstance(name, str) or not NAME.fullmatch(name.strip()):
            raise bad_args("a layout name is 1-32 characters")
        name = name.strip()
        layouts = self.state["layouts"]
        if name not in layouts:
            if len(layouts) >= MAX_LAYOUTS:
                raise bad_args(f"at most {MAX_LAYOUTS} layouts")
            current = layouts[self.state["layout"]]
            layouts[name] = {m: {w: dict(p) for w, p in poses.items()} for m, poses in current.items()}
        elif name == self.state["layout"]:
            return self.snapshot()
        self.state["layout"] = name
        self._commit()
        return self.snapshot()

    def reset_face(self) -> dict:
        """The face's defaults; every pose stays as it is."""
        if self.state["face"] != FACE:
            self.state["face"] = dict(FACE)
            self._commit()
        return self.snapshot()

    def set_board(self, blocks) -> dict:
        """Fluid's control centre as arranged; None goes back to the shipped default."""
        board = None if blocks is None else clean_board(blocks)
        if blocks is not None and board is None:
            raise bad_args(f"a board is at most {MAX_BLOCKS} blocks of {{key, id, col 0-7, row 0-7, size like \"2x3\", tiles?}}, "
                           "each key once")
        if board != self.state["board"]:
            self.state["board"] = board
            self._commit()
        return self.snapshot()
