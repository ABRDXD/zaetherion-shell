"""view/fluid/impasto/Board.js: the control centre's grid rules (Impasto's ControlsService), under Node."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]
GRID = json.dumps({"columns": 6, "rows": 8})


def run(expression):
    body = "\n".join(l for l in (ROOT / "view/fluid/impasto/Board.js").read_text().splitlines() if not l.startswith(".pragma"))
    out = subprocess.run(["node", "-e", body + f"\nconst G = {GRID}, D = normalise(null), at = (b, k) => find(b, k);\nprocess.stdout.write(JSON.stringify({expression}));"],
                         capture_output=True, text=True, check=True)
    return json.loads(out.stdout)


def at(blocks, key):
    return next(b for b in blocks if b["key"] == key)


@unittest.skipUnless(shutil.which("node"), "needs Node")
class Board(unittest.TestCase):
    def test_default_fills_the_six_by_eight_board_without_overlap(self):
        self.assertTrue(run("D.every(b => free(D, b.col, b.row, b.size, b.key, G))"))
        self.assertEqual(run("D.length"), 8)

    def test_saved_rows_are_cleaned(self):
        got = run('normalise([{id: "toggles", col: 1, row: 2, size: "9x9"}, {id: "nope"}, null])')
        self.assertEqual(got, [{"key": "toggles", "id": "toggles", "col": 1, "row": 2, "size": "2x2"}])
        self.assertEqual(run("normalise([])"), [])  # arranged empty stays empty

    def test_a_drop_lands_on_the_nearest_free_cell_or_stays(self):
        # (2, 0) is under media: the volume slider goes to the nearest free fit; the board is full, so it stays.
        self.assertEqual(at(run('place(D, "volume", 2, 0, G)'), "volume")["col"], 0)
        moved = run('place(remove(D, "media"), "volume", 2, 0, G)')
        self.assertEqual((at(moved, "volume")["col"], at(moved, "volume")["row"]), (2, 0))
        self.assertTrue(run('(() => { const b = place(remove(D, "media"), "volume", 3, 1, G); return b.every(x => free(b, x.col, x.row, x.size, x.key, G)); })()'))

    def test_sizes(self):
        self.assertEqual(at(run('setSize(D, "volume", "2x2", G)'), "volume")["size"], "2x1")  # not offered
        self.assertEqual(at(run('setSize(D, "volume", "3x1", G)'), "volume")["size"], "2x1")  # no room
        grown = run('setSize(remove(D, "media"), "weather", "2x3", G)')
        self.assertEqual(at(grown, "weather")["size"], "2x3")
        self.assertEqual(at(run('cycleSize(remove(D, "media"), "weather", 1, G)'), "weather")["size"], "2x3")
        self.assertEqual(run('sizeNearest("weather", 2.1, 1.5)'), "2x2")
        self.assertEqual(run('sizeNearest("weather", 2.1, 1.2)'), "2x1")
        self.assertEqual(run('sizeNearest("weather", 4, 2)'), "4x2")
        self.assertEqual(run('sizeNearest("volume", 1, 1)'), "2x1")

    def test_adding_from_the_tray(self):
        full = run('add(D, "media", -1, -1, G).length')
        self.assertEqual(full, 8)  # the default board is full: nothing added
        added = run('add(remove(D, "media"), "media", 3, 1, G)')
        self.assertEqual(at(added, "media-1")["size"], "2x2")
        self.assertEqual((at(added, "media-1")["col"], at(added, "media-1")["row"]), (2, 0))
        twice = run('add(add([], "weather", -1, -1, G), "weather", -1, -1, G)')
        self.assertEqual([(b["key"], b["col"], b["row"]) for b in twice], [("weather-1", 0, 0), ("weather-2", 2, 0)])

    def test_the_tray_packs_every_block_without_overlap(self):
        pieces = run("pack(11)")
        self.assertEqual(len(pieces), 8)
        cells = [(p["col"] + x, p["row"] + y) for p in pieces for x in range(p["cols"]) for y in range(p["rows"])]
        self.assertEqual(len(cells), len(set(cells)))
        self.assertTrue(all(p["col"] + p["cols"] <= 11 for p in pieces))
        self.assertEqual(pieces[0]["id"], "calendar")  # tallest first
        self.assertEqual(run("pack(NaN)"), [])  # before the tray has its size: nothing, rather than a search that never ends

    def test_a_toggles_block_chooses_and_orders_its_tiles(self):
        every = ["wifi", "bluetooth", "power", "focus", "microphone", "airplane"]
        self.assertEqual(run('tilesOf(at(D, "toggles"))'), every)  # never chosen: all of them, shipped order
        self.assertEqual(run('tilesOf({ tiles: ["focus", "nope", "focus", "wifi"] })'), ["focus", "wifi"])
        off = run('tilesOf(at(toggleTile(D, "toggles", "power"), "toggles"))')
        self.assertEqual(off, [k for k in every if k != "power"])
        self.assertEqual(run('tilesOf(at(toggleTile(toggleTile(D, "toggles", "power"), "toggles", "power"), "toggles"))')[-1], "power")
        self.assertEqual(run('tilesOf(at(moveTile(D, "toggles", "power", -1), "toggles"))')[:3], ["wifi", "power", "bluetooth"])
        self.assertEqual(run('moveTile(D, "toggles", "wifi", -1) === D'), True)  # first already
        self.assertEqual(run('toggleTile(D, "toggles", "nope") === D'), True)
        self.assertEqual(run('normalise([{ id: "toggles", tiles: ["focus"] }])[0].tiles'), ["focus"])  # kept across a restart
