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
