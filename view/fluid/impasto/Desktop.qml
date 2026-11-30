// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D   E   S   K   T   O   P                                              │
// │   the layer under the windows · widgets on the wallpaper                 │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-11-30: mount the October Modern and Analogue grid with ZÆTHERION domains.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.contract
import qs.view.ui
import qs.view.fluid
import qs.view.cues

Item {
    id: desk
    required property HostAdapter host
    property date now: Clock.date
    // Supplementary readings absent from the host contract stay unavailable.
    property string batteryEstimate: ""
    property string energy: ""
    property string usageReading: "—"
    property string usageNote: ""
    property var week: []
    readonly property var battery: host.power.battery
    readonly property var memory: host.system.memory
    readonly property var player: host.media.active
    readonly property var bins: player?.playing && !Motion.reduced ? host.media.spectrum : []
    readonly property var lines: host.lyrics.status === "ok" && host.lyrics.trackKey === host.lyrics.currentKey ? host.lyrics.lines : []
    readonly property int lineIndex: lines.reduce((last, line, i) => line.time <= host.media.position ? i : last, -1)
    HostLease { domain: desk.host.system; feature: "resources"; active: desk.visible }
    HostLease { domain: desk.host.media; feature: "position"; active: desk.visible && !!desk.player }
    HostLease { domain: desk.host.media; feature: "spectrum"; active: desk.visible && !!desk.player?.playing && !Motion.reduced }
    HostLease { domain: desk.host.lyrics; feature: "lyrics"; active: desk.visible && !!desk.player }

    // DesktopService.gridFor, applied to the board below the reserved bar.
    readonly property int gutter: FluidTokens.street
    readonly property real boardHeight: Math.max(1, height - FluidTokens.barHeight)
    readonly property real diff: Math.abs(width - boardHeight)
    readonly property int apart: Math.floor(diff / 104)
    readonly property bool even: apart > 0 && diff / apart - gutter <= 108
    readonly property real stride: even ? diff / apart : 104
    function origin(length) {
        const shortest = Math.min(width, boardHeight)
        const across = Math.max(1, Math.min(Math.floor(shortest / stride), Math.round((shortest - gutter) / stride)))
        const count = even ? across + Math.round((length - shortest) / stride) : Math.floor(length / stride)
        return (length + gutter - count * stride) / 2
    }
    readonly property real inset: origin(width)
    readonly property real floorInset: origin(boardHeight)
    readonly property real square: 2 * stride - gutter
    readonly property real wide: 4 * stride - gutter
    readonly property real rightX: width - inset - wide
    readonly property real floorY: height - floorInset - square
    readonly property real topY: FluidTokens.barHeight + floorInset
    component Tile: Rectangle {
        width: desk.square
        height: desk.square
        radius: FluidTokens.cardRadius
        color: Design.islandFill
        border.color: Design.line
        border.width: 1
    }
    Tile {
        x: desk.inset; y: desk.floorY - 4 * desk.stride
        WidgetFace {
            anchors.fill: parent
            label: Qt.formatDate(desk.now, "MMMM")
            reading: Qt.formatDate(desk.now, "d")
            note: Qt.formatDate(desk.now, "dddd")
            Mark { text: "󰃭" }
        }
    }
    Tile {
        x: desk.inset + 2 * desk.stride; y: desk.floorY - 4 * desk.stride
        WidgetFace {
            anchors.fill: parent
            label: Qt.formatDate(desk.now, "ddd")
            reading: Qt.formatTime(desk.now, "HH:mm")
            note: Qt.formatDate(desk.now, "d MMMM")
            Mark { text: "󰥔" }
        }
    }
    Tile {
        x: desk.inset; y: desk.floorY - 2 * desk.stride; width: desk.wide
        WidgetFace {
            anchors.fill: parent
            label: qsTr("Battery")
            reading: desk.battery.available ? Math.round(desk.battery.level * 100) + "%" : "—"
            note: desk.battery.available ? desk.batteryEstimate : qsTr("No battery")
            extraShare: 0.42
            RingIndicator {
                anchors.fill: parent
                progress: desk.battery.level
                fillColor: desk.batteryTint
                Mark { text: "󰁹"; font.pixelSize: FluidTokens.widgetMinimum }
            }
            extra: Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                spacing: FluidTokens.unit * 2
                UsageBar { width: parent.width; progress: desk.battery.level; fillColor: desk.batteryTint }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignRight
                    text: desk.energy
                    color: FluidTokens.widgetMuted
                    font.family: FluidTokens.sans
                    font.pixelSize: FluidTokens.widgetCaption
                }
            }
        }
    }
    readonly property color batteryTint: !battery.available ? Design.line : battery.charging || battery.level > 0.35
        ? Design.success : battery.level <= 0.15 ? Design.danger : Design.warning
    Tile {
        x: desk.inset; y: desk.floorY
        WidgetFace {
            anchors.fill: parent; label: qsTr("System")
            reading: desk.host.system.cpu.available ? Math.round(100 * desk.host.system.cpu.usage) + "%" : "—"
            note: desk.memory.available && desk.memory.total ? "RAM " + Math.round(100 * desk.memory.used / desk.memory.total) + "%" : ""
            Mark { text: "󰻠" }
        }
    }
    Tile {
        x: desk.inset + 2 * desk.stride; y: desk.floorY
        WidgetFace {
            anchors.fill: parent; label: qsTr("Network")
            reading: desk.host.network.connected ? desk.host.network.name : qsTr("Offline")
            note: desk.host.network.connected ? (desk.host.network.kind === "wifi" ? "Wi-Fi" : desk.host.network.kind) + " · online" : ""
            Mark { text: "󰖩" }
        }
    }
    Tile { x: desk.rightX; y: desk.topY; width: desk.wide; MusicCard { anchors.fill: parent; media: desk.host.media } }
    Tile {
        x: desk.rightX; y: desk.topY + 2 * desk.stride
        WidgetFace {
            anchors.fill: parent; label: "Codex"; reading: "—"; note: qsTr("until Codex runs again")
            Mark { text: "󰆍" }
        }
    }
    Tile {
        x: desk.rightX + 2 * desk.stride; y: desk.topY + 2 * desk.stride
        ListView {
            anchors.fill: parent; anchors.margins: FluidTokens.street
            clip: true; interactive: false
            spacing: FluidTokens.unit * 2
            model: desk.lines; currentIndex: desk.lineIndex
            preferredHighlightBegin: height * 0.38; preferredHighlightEnd: height * 0.62
            highlightRangeMode: ListView.ApplyRange
            highlightMoveDuration: Motion.impastoMorph
            delegate: Text {
                required property var modelData
                required property int index
                width: ListView.view.width; wrapMode: Text.Wrap
                text: modelData.text; font.family: FluidTokens.sans
                font.pixelSize: FluidTokens.widgetMinimum; font.bold: true
                color: index === desk.lineIndex ? FluidTokens.widgetText : FluidTokens.widgetMuted
            }
        }
    }
    Tile {
        x: desk.rightX; y: desk.topY + 4 * desk.stride; width: desk.wide
        WidgetFace {
            anchors.fill: parent; label: qsTr("Screen time"); reading: desk.usageReading; note: desk.usageNote; extraShare: 0.5
            RingIndicator { anchors.fill: parent; anchors.margins: FluidTokens.unit; thickness: 5; fillColor: Design.accent; progress: desk.week.length ? 0.25 : 0 }
            extra: Row {
                anchors.fill: parent; spacing: FluidTokens.unit
                Repeater {
                    model: desk.week
                    Column {
                        required property int index
                        required property real modelData
                        width: (parent.width - 6 * FluidTokens.unit) / 7
                        Rectangle {
                            width: parent.width; height: parent.parent.height - 16
                            color: Qt.alpha(FluidTokens.widgetText, 0.06) // scale: UsageBars track
                            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: parent.height * modelData; color: Design.accent }
                        }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "T W T F S S M".split(" ")[index]; font.pixelSize: 9; color: FluidTokens.widgetMuted } // scale: native Impasto face typography
                    }
                }
            }
        }
    }
    Bands { x: desk.inset; y: desk.floorY - 4 * desk.stride - desk.gutter - height; width: desk.wide; height: desk.stride; bins: desk.bins; tint: Design.accent }
    Bands { anchors.right: parent.right; anchors.rightMargin: desk.inset; anchors.bottom: parent.bottom; anchors.bottomMargin: desk.floorInset; width: Math.min(8 * desk.stride - desk.gutter, desk.width - desk.wide - 3 * desk.inset); height: desk.stride; bins: desk.bins; tint: Design.accent }
    Repeater {
        model: 4
        ScreenCorner {
            required property int index
            x: index === 1 || index === 2 ? desk.width - width : 0
            y: index >= 2 ? desk.height - height : 0
            turn: 90 * index
        }
    }
}
