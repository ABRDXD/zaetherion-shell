import QtQuick
import qs.view.ui

// The desktop's colours, families and sizes in one place (POLISH_PLAN P4.1, audit S6/F2), as LockLook is the lock's.
// Today every value is still the desktop study's own literal (Z86, EditorStudy.qml), so nothing changes on screen;
// each now has a role name. Astra maps them onto Design roles and the type scale (12 · 15 · 16 · 26 · 34 · 42 · 72):
// the audit's start is paper → ink or surface, stock → surface or islandFill, quiet → muted, the four rule greys →
// Design.line, the families → Design.sans / FluidTokens.sans. The accent already follows the theme (24 Nov).
// Read by DesktopMenu, DesktopSheet, DesktopEditor, MarginPanel and SettingGauge. The Day index and its press
// mark keep their cream and charcoal plates (the audit's "leave alone").
QtObject {
    required property bool fluid

    // Type.
    readonly property string sans: fluid ? "Noto Sans" : "Roboto Condensed"
    readonly property string mono: "DejaVu Sans Mono"
    // The gauge's figures: Fluid's sans, Angular's mono.
    readonly property string figures: fluid ? sans : mono
    readonly property int titleSize: 30
    readonly property int wordSize: 17
    readonly property int fineSize: 13
    readonly property int menuLabelSize: fluid ? 17 : 19
    readonly property int endSize: 12 // the gauge's range labels
    // The Margin panel's own title and tool names.
    readonly property int panelTitleSize: 32
    readonly property int toolSize: 22

    // Ink on the accent (and on any colour): dark or light by contrast, as the lock does.
    readonly property color darkInk: "#25232f"
    readonly property color lightInk: "#f3efdc"
    function readable(c) { return Design.inkOn(c, darkInk, lightInk); }
    readonly property color accent: Design.accent

    // The menu (Z86): its plate, its labels, Angular's top rule and row dividers, Fluid's current node.
    readonly property color menuStock: fluid ? "#2d273e" : "#20232b"
    readonly property color menuPaper: fluid ? "#f3efff" : "#f3efdc"
    readonly property color menuRule: "#60616a"
    readonly property color menuDivider: "#464952"
    readonly property color menuNode: "#f5efff"

    // The editor: its plate, its text, its quiet text, and the screen preview's desk.
    readonly property color stock: fluid ? "#242334" : "#1d2027"
    readonly property color paper: fluid ? "#efedf8" : "#f3efdc"
    readonly property color quiet: fluid ? "#c4c0d4" : "#bcc1c0"
    readonly property color desk: "#16191e"
    // The preview's grid: a column's guide line, its tick, the tick's pin, the pose's frame and its corners.
    // Angular draws most of them in paper or the accent; Fluid has its own lilac greys.
    readonly property color guide: fluid ? "#463f60" : "#d7d8d1"
    readonly property color tick: fluid ? "#49425d" : paper
    readonly property color pin: fluid ? "#373147" : paper
    readonly property color frame: fluid ? "#524567" : accent
    readonly property color corner: fluid ? "#54496e" : accent

    // The Margin panel (Fluid's placement sheet, and Angular's): its sheet, its rule, an unchosen control, its note.
    readonly property color sheet: fluid ? "#e9e5f2" : "#e4dfcc"
    readonly property color sheetRule: "#858489"
    readonly property color sheetControl: "#494750"
    readonly property color sheetNote: "#48454e"

    // The setting gauge: its rule and ticks, its handle, its range labels.
    readonly property color gaugeRule: "#777479"
    readonly property color gaugeHandle: "#332f40"
    readonly property color gaugeEnd: "#48454e"
}
