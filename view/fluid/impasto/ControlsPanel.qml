// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C O N T R O L S   P A N E L                                            │
// │   control centre · shortcut row and block grid                           │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: ControlsService's default board, fixed (arranging comes later); blocks read
// the host's domains and the core; appearance asks for ZÆTHERION's wallpaper settings.

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.contract
import qs.core.client
import qs.view.ui
import qs.view.fluid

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
    // ControlsService.defaultBlocks: toggles, sliders and appearance on the left; media, weather and calendar in
    // the middle; notifications on the right.
    readonly property var blocks: [
        { id: "toggles", col: 0, row: 0, cols: 2, rows: 3 },
        { id: "volume", col: 0, row: 3, cols: 2, rows: 1 },
        { id: "brightness", col: 0, row: 4, cols: 2, rows: 1 },
        { id: "appearance", col: 0, row: 5, cols: 2, rows: 3 },
        { id: "media", col: 2, row: 0, cols: 2, rows: 2 },
        { id: "weather", col: 2, row: 2, cols: 2, rows: 2 },
        { id: "calendar", col: 2, row: 4, cols: 2, rows: 4 },
        { id: "notifications", col: 4, row: 0, cols: 2, rows: 8 }
    ]
    readonly property var output: host.audio.output
    readonly property int volume: Math.round((output?.volume ?? 0) * 100)
    readonly property var battery: host.power.battery
    readonly property int brightness: Math.round((host.power.brightness?.level ?? 0) * 100)
    spacing: rowGap
    Keys.onEscapePressed: root.closed()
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
        Layout.preferredWidth: root.boardWidth
        Layout.preferredHeight: root.boardHeight
        Repeater {
            model: root.blocks
            Loader {
                id: block
                required property var modelData
                objectName: "controlsBlock-" + modelData.id
                x: modelData.col * (root.cellWidth + root.gutter)
                y: modelData.row * (root.cellHeight + root.gutter)
                width: modelData.cols * root.cellWidth + (modelData.cols - 1) * root.gutter
                height: modelData.rows * root.cellHeight + (modelData.rows - 1) * root.gutter
                sourceComponent: ({ toggles: togglesBlock, volume: volumeBlock, brightness: brightnessBlock,
                                    appearance: appearanceBlock, media: mediaBlock, weather: weatherBlock,
                                    calendar: calendarBlock, notifications: notificationsBlock })[modelData.id]
            }
        }
    }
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
    Component { id: togglesBlock; TogglesBlock { host: root.host; cols: 2; rows: 3; onPageRequested: page => root.pageRequested(page) } }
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
