// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   B O A R D
// │   the control centre's blocks on their grid · sizes, collisions, moves
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: ControlsService's catalogue, BLOCKS, COLLISIONS and WRITING sections as pure
// functions: each takes the rows and the grid ({ columns, rows }) and returns new rows, and the core keeps them
// (widgets.board). Only the blocks ZÆTHERION has a face for are offered. Tested by tests/test_fluid_board.py.

.pragma library

// Sizes are columns × rows it has a face for, smallest first (cells are wider than tall).
var CATALOGUE = [
    { id: "toggles",       name: "Toggles",       icon: "󰨚", sizes: ["2x2", "2x3", "2x4", "3x2", "3x3", "4x2", "4x3"] },
    { id: "volume",        name: "Volume",        icon: "󰕾", sizes: ["2x1", "3x1", "4x1"] },
    { id: "brightness",    name: "Brightness",    icon: "󰃠", sizes: ["2x1", "3x1", "4x1"] },
    { id: "appearance",    name: "Appearance",    icon: "󰏘", sizes: ["2x2", "2x3", "2x4", "3x3", "4x2"] },
    { id: "media",         name: "Media",         icon: "󰝚", sizes: ["2x2", "2x3", "3x2", "4x2"] },
    { id: "weather",       name: "Weather",       icon: "󰖐", sizes: ["2x1", "2x2", "2x3", "4x2"] },
    { id: "calendar",      name: "Calendar",      icon: "󰃭", sizes: ["2x3", "2x4", "3x4"] },
    { id: "notifications", name: "Notifications", icon: "󰂚", sizes: ["3x2", "3x3", "2x4", "3x4", "2x6", "2x8", "3x8"] }
];
// Toggles, sliders and appearance on the left; media, weather and calendar in the middle; notifications on the right.
var DEFAULT = [
    { key: "toggles", id: "toggles", col: 0, row: 0, size: "2x3" },
    { key: "volume", id: "volume", col: 0, row: 3, size: "2x1" },
    { key: "brightness", id: "brightness", col: 0, row: 4, size: "2x1" },
    { key: "appearance", id: "appearance", col: 0, row: 5, size: "2x3" },
    { key: "media", id: "media", col: 2, row: 0, size: "2x2" },
    { key: "weather", id: "weather", col: 2, row: 2, size: "2x2" },
    { key: "calendar", id: "calendar", col: 2, row: 4, size: "2x4" },
    { key: "notifications", id: "notifications", col: 4, row: 0, size: "2x8" }
];
// The toggles a toggles block can carry (TogglesBlock draws them), in the shipped order; a block shows its chosen
// ones in order, as many as its cells hold.
var TILES = [
    { key: "wifi",       name: "Wi-Fi",      icon: "󰖩" },
    { key: "bluetooth",  name: "Bluetooth",  icon: "󰂯" },
    { key: "power",      name: "Power",      icon: "󰗑" },
    { key: "focus",      name: "Focus",      icon: "󰂛" },
    { key: "microphone", name: "Microphone", icon: "󰍬" },
    { key: "airplane",   name: "Airplane",   icon: "󰀝" }
];
// A drag handle's pointer is pulled back this far into the cell before choosing a size (DesktopService's rule).
var HANDLE_INSET = 0.35;

function entry(id) {
    for (var i = 0; i < CATALOGUE.length; i++) if (CATALOGUE[i].id === id) return CATALOGUE[i];
    return null;
}
function sizesFor(id) {
    var item = entry(id);
    return item ? item.sizes : ["2x2"];
}
// "2x3" → { cols: 2, rows: 3 }.
function parse(size) {
    var found = /^(\d+)x(\d+)$/.exec(size || "");
    return found ? { cols: parseInt(found[1]), rows: parseInt(found[2]) } : { cols: 2, rows: 2 };
}
// A size the block doesn't offer falls back to its smallest.
function sizeOf(block) {
    var sizes = sizesFor(block ? block.id : "");
    return block && sizes.indexOf(block.size) >= 0 ? block.size : sizes[0];
}
// Saved rows as the board uses them: unknown blocks dropped, a key on each; null (never arranged) is the default.
function normalise(list) {
    if (list === null || list === undefined) list = DEFAULT;
    var rows = [];
    for (var i = 0; i < (list.length || 0); i++) {
        var kept = list[i];
        if (!kept || entry(kept.id) === null) continue;
        var row = { key: kept.key || kept.id, id: kept.id, col: kept.col || 0, row: kept.row || 0, size: sizeOf(kept) };
        if (Array.isArray(kept.tiles)) row.tiles = kept.tiles.slice();
        rows.push(row);
    }
    return rows;
}
function find(blocks, key) {
    for (var i = 0; i < blocks.length; i++) if (blocks[i].key === key) return blocks[i];
    return null;
}
function overlaps(blocks, col, row, size, exceptKey) {
    var shape = parse(size);
    return blocks.some(function (other) {
        if (other.key === exceptKey) return false;
        var theirs = parse(sizeOf(other));
        return col < other.col + theirs.cols && other.col < col + shape.cols
            && row < other.row + theirs.rows && other.row < row + shape.rows;
    });
}
function free(blocks, col, row, size, exceptKey, grid) {
    var shape = parse(size);
    return col >= 0 && row >= 0 && col + shape.cols <= grid.columns && row + shape.rows <= grid.rows
        && !overlaps(blocks, col, row, size, exceptKey);
}
// The nearest free cell by squared distance, or null if the shape fits nowhere.
function nearestFree(blocks, col, row, size, exceptKey, grid) {
    if (free(blocks, col, row, size, exceptKey, grid)) return { col: col, row: row };
    var best = null, bestDistance = Infinity;
    for (var c = 0; c < grid.columns; c++) {
        for (var r = 0; r < grid.rows; r++) {
            if (!free(blocks, c, r, size, exceptKey, grid)) continue;
            var distance = (c - col) * (c - col) + (r - row) * (r - row);
            if (distance < bestDistance) { bestDistance = distance; best = { col: c, row: r }; }
        }
    }
    return best;
}
function update(blocks, key, changes) {
    return blocks.map(function (block) { return block.key === key ? Object.assign({}, block, changes) : block; });
}
function remove(blocks, key) {
    return blocks.filter(function (block) { return block.key !== key; });
}
function firstFree(blocks, size, grid) {
    for (var r = 0; r < grid.rows; r++)
        for (var c = 0; c < grid.columns; c++)
            if (free(blocks, c, r, size, "", grid)) return { col: c, row: r };
    return null;
}
// A key not on the board yet: "media-1", "media-2", …
function newKey(blocks, id) {
    for (var n = 1; ; n++) if (!find(blocks, id + "-" + n)) return id + "-" + n;
}
// A block from the tray, at its smallest size, at or near the cell given (else the first free one); unchanged when
// it fits nowhere.
function add(blocks, id, col, row, grid) {
    if (!entry(id)) return blocks;
    var size = sizesFor(id)[0];
    var spot = col >= 0 ? nearestFree(blocks, col, row, size, "", grid) : firstFree(blocks, size, grid);
    return spot ? blocks.concat([{ key: newKey(blocks, id), id: id, col: spot.col, row: spot.row, size: size }]) : blocks;
}
// The tray's mosaic (EditTray's packing): every block at its smallest size, tallest first, then widest, then by
// name, each at the first free place from the top in `columns`. Returns [{ id, col, row, cols, rows }].
function pack(columns) {
    if (!(columns >= 3)) return []; // narrower than the widest block, nothing packs (and the search below never ends)
    var order = CATALOGUE.map(function (item) { var shape = parse(item.sizes[0]); return { id: item.id, name: item.name, cols: Math.min(shape.cols, columns), rows: shape.rows }; });
    order.sort(function (a, b) { return b.rows - a.rows || b.cols - a.cols || a.name.localeCompare(b.name); });
    var taken = [];
    return order.map(function (piece) {
        for (var r = 0; ; r++) {
            for (var c = 0; c + piece.cols <= columns; c++) {
                var open = true;
                for (var y = r; y < r + piece.rows && open; y++)
                    for (var x = c; x < c + piece.cols && open; x++) open = !(taken[y] && taken[y][x]);
                if (!open) continue;
                for (y = r; y < r + piece.rows; y++) { taken[y] = taken[y] || []; for (x = c; x < c + piece.cols; x++) taken[y][x] = true; }
                return { id: piece.id, col: c, row: r, cols: piece.cols, rows: piece.rows };
            }
        }
    });
}
// ── TILES ── a toggles block's chosen toggles: its own list (unknown keys dropped), else all of them.
function tile(key) {
    for (var i = 0; i < TILES.length; i++) if (TILES[i].key === key) return TILES[i];
    return null;
}
function tilesOf(block) {
    if (!block || !Array.isArray(block.tiles)) return TILES.map(function (item) { return item.key; });
    return block.tiles.filter(function (key, at) { return tile(key) !== null && block.tiles.indexOf(key) === at; });
}
// Ticked off if carried, else added at the end.
function toggleTile(blocks, key, tileKey) {
    var block = find(blocks, key);
    if (!block || !tile(tileKey)) return blocks;
    var chosen = tilesOf(block), at = chosen.indexOf(tileKey);
    return update(blocks, key, { tiles: at >= 0 ? chosen.filter(function (k) { return k !== tileKey; }) : chosen.concat([tileKey]) });
}
// One place earlier (-1) or later (1); unchanged at either end.
function moveTile(blocks, key, tileKey, delta) {
    var block = find(blocks, key);
    var chosen = tilesOf(block), at = chosen.indexOf(tileKey), to = at + delta;
    if (!block || at < 0 || to < 0 || to >= chosen.length) return blocks;
    chosen[at] = chosen[to]; chosen[to] = tileKey;
    return update(blocks, key, { tiles: chosen });
}
// A drop: the target cell or the nearest free fit; otherwise unchanged.
function place(blocks, key, col, row, grid) {
    var block = find(blocks, key);
    var spot = block && nearestFree(blocks, col, row, sizeOf(block), key, grid);
    return spot ? update(blocks, key, { col: spot.col, row: spot.row }) : blocks;
}
// Resized in place, moving as little as possible; unchanged if it doesn't offer the size or it fits nowhere.
function setSize(blocks, key, size, grid) {
    var block = find(blocks, key);
    if (!block || sizesFor(block.id).indexOf(size) < 0 || sizeOf(block) === size) return blocks;
    var spot = nearestFree(blocks, block.col, block.row, size, key, grid);
    return spot ? update(blocks, key, { size: size, col: spot.col, row: spot.row }) : blocks;
}
// The scroll wheel while arranging: the next size in `delta`'s direction that fits.
function cycleSize(blocks, key, delta, grid) {
    var block = find(blocks, key);
    if (!block) return blocks;
    var sizes = sizesFor(block.id), at = sizes.indexOf(sizeOf(block));
    for (var step = 1; step < sizes.length; step++) {
        var next = sizes[((at + delta * step) % sizes.length + sizes.length) % sizes.length];
        if (nearestFree(blocks, block.col, block.row, next, key, grid)) return setSize(blocks, key, next, grid);
    }
    return blocks;
}
// The size a resize handle picks, given the dragged extent in cells: the smallest offered footprint holding the
// pointer pulled back by HANDLE_INSET, else the nearest corner.
function sizeNearest(id, cols, rows) {
    var offered = sizesFor(id), x = cols - HANDLE_INSET, y = rows - HANDLE_INSET;
    var best = "", bestArea = Infinity, i, shape;
    for (i = 0; i < offered.length; i++) {
        shape = parse(offered[i]);
        if (x <= shape.cols && y <= shape.rows && shape.cols * shape.rows < bestArea) { bestArea = shape.cols * shape.rows; best = offered[i]; }
    }
    if (best !== "") return best;
    var bestDistance = Infinity;
    for (i = 0; i < offered.length; i++) {
        shape = parse(offered[i]);
        var distance = (shape.cols - cols) * (shape.cols - cols) + (shape.rows - rows) * (shape.rows - rows);
        if (distance < bestDistance) { bestDistance = distance; best = offered[i]; }
    }
    return best;
}
