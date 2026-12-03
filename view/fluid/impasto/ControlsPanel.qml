// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C O N T R O L S   P A N E L                                            │
// │   control centre · shortcut row and block grid                           │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: ControlsService's board; blocks read the host's domains and the core; appearance
// asks for ZÆTHERION's wallpaper settings. 2026-12-02: arranged as upstream (right-click the board: drag to move,
// the corner or the wheel to resize, the badge to remove), kept by the core (widgets.board); rules in Board.js.

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.contract
import qs.core.client
import qs.view.ui
import qs.view.fluid
import qs.view.cues
import "Board.js" as Board

// The control centre: a row of small buttons over a grid of blocks.
ColumnLayout {
    id: root
    required property HostAdapter host
    property CoreClient core: null
    property date now: new Date()
    signal closed()
    signal settingsRequested(string section)
    // A tile or slider asked for its page (power, sound, microphone); the island shows it in the panel's place.
    signal pageRequested(string page)
    // Theme.centre*: six columns of eight rows, 140 × 64 cells, 12 px gutters; the top row and its gap.
    readonly property int columns: 6
    readonly property int rows: 8
    readonly property int cellWidth: 140 // scale: upstream centreCellWidth
    readonly property int cellHeight: 64 // scale: upstream centreCellHeight
    readonly property int gutter: 12 // scale: upstream centreGutter
    readonly property int rowHeight: 28 // scale: upstream ControlsService.rowHeight
    readonly property int rowGap: 14 // scale: upstream ControlsService.rowGap
    readonly property int boardWidth: columns * cellWidth + (columns - 1) * gutter
    readonly property int boardHeight: rows * cellHeight + (rows - 1) * gutter
    readonly property int panelHeight: boardHeight + rowHeight + rowGap
    readonly property int strideX: cellWidth + gutter
    readonly property int strideY: cellHeight + gutter
    readonly property var gridSize: ({ columns: columns, rows: rows })

    // ── LAYOUT ── the core's rows (null: the default); a drag shows its own until it's dropped.
    readonly property var saved: core?.widgetsData?.board
    property var blocks: Board.normalise(saved)
    onSavedChanged: if (dragging === "") blocks = Board.normalise(saved)
    // Keys, reassigned only when the set changes, so a move doesn't rebuild every block.
    property var keys: []
    onBlocksChanged: {
        const next = blocks.map(block => block.key);
        if (next.length !== keys.length || next.some((key, index) => key !== keys[index])) keys = next;
    }
    function write(next): void {
        if (next === blocks) return;
        blocks = next;
        core?.request("widgets.board", { blocks: next }, (ok, result) => { if (!ok) console.warn("widgets.board: " + (result?.message ?? "failed")); });
    }
    function rowOf(key: string): var { return Board.find(blocks, key); }
    function geometry(block): var {
        const shape = Board.parse(Board.sizeOf(block));
        return { x: Math.max(0, Math.min(columns - shape.cols, block.col)) * strideX,
                 y: Math.max(0, Math.min(rows - shape.rows, block.row)) * strideY,
                 width: shape.cols * strideX - gutter, height: shape.rows * strideY - gutter };
    }
    function cellX(position: real): int { return Math.round(position / strideX); }
    function cellY(position: real): int { return Math.round(position / strideY); }
    function nearestFree(col: int, row: int, size: string, key: string): var { return Board.nearestFree(blocks, col, row, size, key, gridSize); }
    function place(key: string, col: int, row: int): void { write(Board.place(blocks, key, col, row, gridSize)); }
    function remove(key: string): void { write(Board.remove(blocks, key)); }
    function setSize(key: string, size: string): void { write(Board.setSize(blocks, key, size, gridSize)); }
    function cycleSize(key: string, delta: int): void { write(Board.cycleSize(blocks, key, delta, gridSize)); }
    // From the tray: at or near the cell, or (col -1) the first free one.
    function add(id: string, col: int, row: int): void { write(Board.add(blocks, id, col, row, gridSize)); }
    // The inspector's tile list (a toggles block).
    function toggleTile(key: string, tile: string): void { write(Board.toggleTile(blocks, key, tile)); }
    function moveTile(key: string, tile: string, delta: int): void { write(Board.moveTile(blocks, key, tile, delta)); }
    // The tray under the island while arranging (Island sets it); a block let go over it is taken off.
    property Item tray: null
    function overTray(scene: point): bool {
        if (!tray) return false;
        const at = tray.mapFromItem(null, scene.x, scene.y);
        return at.x >= 0 && at.y >= 0 && at.x <= tray.width && at.y <= tray.height;
    }
    function faceFor(id: string): Component {
        return ({ toggles: togglesBlock, volume: volumeBlock, brightness: brightnessBlock, appearance: appearanceBlock,
                  media: mediaBlock, weather: weatherBlock, calendar: calendarBlock, notifications: notificationsBlock })[id] ?? null;
    }
    // Back to the shipped board.
    function restore(): void {
        blocks = Board.normalise(null);
        core?.request("widgets.board", { blocks: null }, () => {});
    }

    // ── ARRANGING ── not kept: closing the panel ends it.
    property bool editing: false
    property string dragging: ""
    // The cell and size a held block would land on, or null.
    property var landing: null
    // The block the inspector is open on, or "".
    property string selected: ""
    function edit(on: bool): void { editing = on; if (!on) { dragging = ""; landing = null; selected = ""; } }
    readonly property var output: host.audio.output
    readonly property int volume: Math.round((output?.volume ?? 0) * 100)
    readonly property var battery: host.power.battery
    readonly property int brightness: Math.round((host.power.brightness?.level ?? 0) * 100)
    spacing: rowGap
    // Escape leaves arranging first, then the panel.
    Keys.onEscapePressed: editing ? edit(false) : root.closed()
    // The panel takes the keyboard on mount so Escape reaches it.
    Component.onCompleted: root.forceActiveFocus()

    // ── TOP ROW ── the time and the battery on the left, the session's buttons on the right.
    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: root.rowHeight
        spacing: 12 // scale: upstream top row gap
        Row {
            Layout.leftMargin: 4 // scale: upstream top row inset
            Layout.alignment: Qt.AlignVCenter
            spacing: 12 // scale: upstream radiusMedium spacing
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatTime(root.now, "HH:mm")
                font.family: FluidTokens.sans; font.pixelSize: 16; font.weight: Font.DemiBold // scale: upstream fontSizeLarge
                font.features: { "tnum": 1 }
                color: FluidTokens.widgetText
            }
            Row {
                visible: root.battery?.available ?? false
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4 // scale: upstream battery gap
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.battery?.charging ? "󰂄" : "󰁹"
                    font.family: FluidTokens.iconFamily; font.pixelSize: 16 // scale: upstream fontSizeLarge
                    color: FluidTokens.widgetText
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round((root.battery?.level ?? 0) * 100) + "%"
                    font.family: FluidTokens.sans; font.pixelSize: 14; font.weight: Font.DemiBold // scale: upstream fontSizeMedium
                    font.features: { "tnum": 1 }
                    color: FluidTokens.widgetText
                }
            }
        }
        Item { Layout.fillWidth: true; Layout.fillHeight: true }
        TopButtons { power: root.host.power; onRan: root.closed() }
    }

    // ── GRID ──
    Item {
        id: grid
        objectName: "controlsGrid"
        Layout.preferredWidth: root.boardWidth
        Layout.preferredHeight: root.boardHeight
        // A right click on the board toggles arranging: blocks take the left button, so the right one falls through.
        TapHandler {
            acceptedButtons: Qt.RightButton
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: root.edit(!root.editing)
        }
        // A left click on the ground closes the inspector.
        TapHandler {
            enabled: root.selected !== ""
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: root.selected = ""
        }
        // The cells, only while arranging.
        Repeater {
            model: root.editing ? root.columns * root.rows : 0
            Rectangle {
                required property int index
                x: (index % root.columns) * root.strideX; y: Math.floor(index / root.columns) * root.strideY
                width: root.cellWidth; height: root.cellHeight
                radius: 8 // scale: upstream radiusSmall
                color: "transparent"
                border.color: Design.line; border.width: 1
            }
        }
        // Where a held block lands, lit before the drop; it appears in place and then moves from cell to cell.
        Rectangle {
            id: landingMark
            objectName: "controlsLanding"
            readonly property var spot: root.landing
            property bool showing: false
            visible: root.editing && showing
            radius: 12 // scale: upstream radiusMedium
            color: Qt.alpha(FluidTokens.mark, 0.14) // scale: upstream landing tint
            border.color: FluidTokens.mark; border.width: 2
            onSpotChanged: {
                if (!spot) { showing = false; return; }
                const shape = Board.parse(spot.size);
                slide.enabled = showing && Motion.live(landingMark);
                x = spot.col * root.strideX; y = spot.row * root.strideY;
                width = shape.cols * root.strideX - root.gutter; height = shape.rows * root.strideY - root.gutter;
                slide.enabled = Motion.live(landingMark);
                showing = true;
            }
            Tween on x { id: slide; scope: landingMark; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
            Tween on y { scope: landingMark; enabled: slide.enabled; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
            Tween on width { scope: landingMark; enabled: slide.enabled; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
            Tween on height { scope: landingMark; enabled: slide.enabled; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
        }
        Repeater {
            model: root.keys
            ControlsBlock {
                board: root
                face: root.faceFor(block?.id ?? "")
            }
        }
        BlockInspector { anchors.fill: parent; z: 3; board: root }
    }
    readonly property alias grid: grid
    Component {
        id: volumeBlock
        Item {
            SliderRow {
                anchors.centerIn: parent
                width: parent.width; height: Math.min(parent.height, 48) // scale: upstream slider block height
                label: qsTr("Volume")
                icon: !root.output || root.output.muted ? "󰝟" : root.volume === 0 ? "󰕿" : root.volume < 50 ? "󰖀" : "󰕾"
                value: root.volume
                available: !!root.output
                dimmed: root.output?.muted ?? false
                onMoved: value => root.host.audio.setVolume(root.output.id, value / 100)
                onIconClicked: if (root.output) root.host.audio.setMuted(root.output.id, !root.output.muted)
                expandable: true
                onExpandClicked: root.pageRequested("sound")
            }
        }
    }
    Component {
        id: brightnessBlock
        Item {
            SliderRow {
                anchors.centerIn: parent
                width: parent.width; height: Math.min(parent.height, 48) // scale: upstream slider block height
                label: qsTr("Brightness")
                icon: root.brightness < 34 ? "󰃞" : root.brightness < 67 ? "󰃟" : "󰃠"
                value: root.brightness
                available: root.host.power.brightness?.available ?? false
                onMoved: value => root.host.power.setBrightness(value / 100)
            }
        }
    }
    Component { id: togglesBlock; TogglesBlock { host: root.host; onPageRequested: page => root.pageRequested(page) } }
    Component { id: mediaBlock; MediaCard { media: root.host.media } }
    Component { id: notificationsBlock; NotificationList { notifications: root.host.notifications } }
    Component {
        id: appearanceBlock
        AppearanceCard {
            wallpaper: root.host.wallpaper.current || (root.core?.wallpaperData?.applied ?? "")
            paletteName: root.core?.paletteData?.name ?? ""
            onRequested: root.settingsRequested("wallpaper")
        }
    }
    Component { id: weatherBlock; WeatherCard { weather: root.host.weather } }
    Component { id: calendarBlock; CalendarCard { today: root.now } }
}
