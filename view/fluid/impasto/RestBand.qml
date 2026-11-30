// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D Y N A M I C   I S L A N D                                            │
// │   morphing centre capsule · hosts every island layer                     │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-11-30: lay out the October workspace, activity and status lanes.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.contract
import qs.view.fluid
import qs.view.cues
import qs.view.ui

Item {
    id: rest
    required property HostAdapter host
    required property date now
    readonly property var player: host.media.active
    Row {
        x: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 7 // scale: October workspace pips
        Repeater {
            model: rest.host.workspaces.workspaces
            Rectangle {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                width: modelData.active ? 22 : 7; height: 6; radius: height / 2
                color: modelData.active ? Design.accent : Design.hover
            }
        }
        RingIndicator {
            width: 34; height: width; thickness: 2
            progress: rest.player?.length ? rest.host.media.position / rest.player.length : 0
            Image { anchors.centerIn: parent; width: 20; height: width; source: rest.player?.artUrl || ""; fillMode: Image.PreserveAspectFit }
        }
    }
    Text { id: time; anchors.centerIn: parent; text: Qt.formatTime(rest.now, "HH:mm"); font.family: FluidTokens.sans; font.pixelSize: 14; font.weight: Font.DemiBold; color: FluidTokens.widgetText } // scale: native Impasto face typography
    Image { anchors.verticalCenter: parent.verticalCenter; anchors.horizontalCenter: parent.horizontalCenter; anchors.horizontalCenterOffset: -67; width: 20; height: width; source: rest.player?.artUrl || ""; fillMode: Image.PreserveAspectCrop }
    Bands { anchors.verticalCenter: parent.verticalCenter; anchors.horizontalCenter: parent.horizontalCenter; anchors.horizontalCenterOffset: 68; width: 32; height: 8; count: 8; tint: FluidTokens.widgetText; bins: rest.player?.playing && !Motion.reduced ? rest.host.media.spectrum : [] }
    Row {
        anchors.right: parent.right; anchors.rightMargin: 14 // scale: clear the right fillet
        anchors.verticalCenter: parent.verticalCenter; spacing: 6 // scale: status marks
        Repeater {
            model: rest.host.tray.items
            Item {
                required property var modelData
                width: 22; height: 28
                Mark { text: modelData.glyph || "󰀻"; font.pixelSize: FluidTokens.widgetBody }
            }
        }
        Item { width: 48; height: 28; Mark { text: "󰂚   " + (rest.host.network.connected ? "󰖩" : "󰖪"); font.pixelSize: FluidTokens.widgetBody } }
        RingIndicator { width: 28; height: width; thickness: 2; progress: rest.host.audio.output?.volume ?? 0; fillColor: FluidTokens.widgetText; Mark { text: "󰕾"; font.pixelSize: 12 } } // scale: native Impasto face typography
        RingIndicator { width: 28; height: width; thickness: 2; progress: rest.host.power.battery.level; fillColor: Design.success; Mark { text: "󰁹"; font.pixelSize: 12 } } // scale: native Impasto face typography
    }
}
