// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D E T A I L   M E T R I C S
// │   the shared page measures · heading, sections, rows
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: Theme.qml's detail block, as a singleton-free helper the island sizes pages from.

.pragma library

// Theme.detail*: a heading, then titled sections of rows; every bar on a page starts at `label`.
var header = 38;
var title = 24;
var row = 36;
var rowGap = 4;
var gap = 14;
var label = 128;
var width = 440;  // AudioService / SystemService panelWidth
var padding = 20; // Theme.panelPadding
// DynamicIsland.panelSizes wifi / bluetooth: a fixed list page, plus the tabs strip.
var listWidth = 420;
var listHeight = 500;
var segment = 28; // Theme.segmentHeight
var tabs = segment + gap; // DynamicIsland.connectivityTabsHeight
var mark = 44; // Theme.cardMark
var entry = 48; // a network or device row

// The height of a titled section of `rows` rows, with its gap above.
function section(rows) {
    return gap + title + rows * row + Math.max(0, rows - 1) * rowGap;
}
// A page: padding, the heading, then its sections (each a row count; 0 leaves it out).
function page(sections) {
    return 2 * padding + header + sections.filter(function (n) { return n > 0; })
        .reduce(function (sum, n) { return sum + section(n); }, 0);
}
// TrayService's menu: a header, its rule and the gaps either side, then a row per entry, capped at maxHeight.
var menuWidth = 300;
var menuRow = 34;
var menuRowGap = 2;
var menuHeader = 34;
var menuMax = 560;
function menu(count) {
    return Math.min(menuMax, 2 * padding + menuHeader + 1 + 2 * menuRowGap + Math.max(0, count * (menuRow + menuRowGap) - menuRowGap));
}
// Theme.card*: a module's detail (ModuleCard) opened from the bar. The island's rim round it, its own padding,
// a heading on a mark, then rows of one height, so a card's height is known from its count of rows.
var cardInset = 4;
var cardPadding = 16;
var cardGap = 14;
var cardRow = 22;
var cardRowGap = 8;
var cardLabel = 84;
var cardWidth = 380;
var cardFigure = 24;
// Theme.cardHeight: a card with `rows` rows under its heading and `extra` pixels of anything taller.
function cardHeight(rows, extra) {
    var body = rows * cardRow + Math.max(0, rows - 1) * cardRowGap + (extra || 0);
    return 2 * (cardInset + cardPadding) + mark + (body > 0 ? cardGap + body : 0);
}
// A track's time as m:ss (MediaPanel.clock).
function clock(seconds) {
    var whole = Math.max(0, Math.floor(seconds || 0));
    var rest = whole % 60;
    return Math.floor(whole / 60) + ":" + (rest < 10 ? "0" : "") + rest;
}
// The lyrics for the track playing now, else none (LyricsDomain answers for the track it last looked up).
function lyricLines(lyrics) {
    return lyrics && lyrics.status === "ok" && lyrics.trackKey === lyrics.currentKey ? lyrics.lines : [];
}
// The line being sung at `position` seconds: the last that has started, -1 before the first.
function sungLine(lines, position) {
    return lines.reduce(function (last, line, i) { return line.time <= position ? i : last; }, -1);
}
// AudioService.icon: an endpoint's glyph by its level, crossed out when muted or missing.
function volumeGlyph(endpoint) {
    if (!endpoint || endpoint.muted) return "󰝟";
    var level = Math.round(endpoint.volume * 100);
    return level === 0 ? "󰕿" : level < 50 ? "󰖀" : "󰕾";
}
// Clear: every kept notification dismissed through the host.
function dismissAll(notifications) {
    notifications.items.forEach(function (item) { notifications.dismiss(String(item.id)); });
}
// SystemService.powerProfiles: power-profiles-daemon's names with Impasto's glyphs and labels.
var profiles = { "power-saver": ["󰌪", "Saver"], balanced: ["󰗑", "Balanced"], performance: ["󰓅", "Performance"] };
// The notifications card's rows before its list scrolls.
var cardListRows = 6;
