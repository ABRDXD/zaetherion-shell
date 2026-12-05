// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   I S L A N D   S U M M A R Y                                            │
// │   hover summary · one face, and a strip for the rest                     │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-11-30: port the clock and media glance to host domains.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.contract
import qs.view.ui
import qs.view.fluid

Item {
    id: glance
    required property MediaDomain media
    required property date now
    readonly property var player: media.active
    readonly property int inset: 19
    Image {
        id: art
        x: glance.inset; anchors.verticalCenter: parent.verticalCenter
        width: 112; height: width
        source: glance.player?.artUrl || ""
        fillMode: Image.PreserveAspectCrop
    }
    Column {
        visible: !!glance.player
        anchors.left: art.right; anchors.leftMargin: FluidTokens.street
        anchors.right: clock.left; anchors.rightMargin: FluidTokens.street
        anchors.verticalCenter: parent.verticalCenter
        spacing: FluidTokens.unit
        Text { width: parent.width; elide: Text.ElideRight; text: glance.player?.title || ""; font.family: FluidTokens.sans; font.bold: true; font.pixelSize: 14; color: FluidTokens.widgetText } // scale: native Impasto glance type hierarchy
        Text { width: parent.width; elide: Text.ElideRight; text: glance.player?.artist || ""; font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetBody; color: FluidTokens.widgetMuted }
        Row {
            spacing: FluidTokens.unit * 2
            TransportKey { label: qsTr("Previous track"); text: "󰒮"; enabled: !!glance.player?.canPrevious; onClicked: glance.media.previous() }
            TransportKey { label: glance.player?.playing ? qsTr("Pause") : qsTr("Play"); text: glance.player?.playing ? "󰏤" : "󰐊"; enabled: !!glance.player?.canToggle; onClicked: glance.media.togglePlaying() }
            TransportKey { label: qsTr("Next track"); text: "󰒭"; enabled: !!glance.player?.canNext; onClicked: glance.media.next() }
        }
    }
    Row {
        visible: !glance.player
        x: glance.inset; anchors.verticalCenter: parent.verticalCenter
        spacing: FluidTokens.unit * 2
        Repeater {
            model: 5
            Column {
                required property int index
                readonly property date day: new Date(glance.now.getFullYear(), glance.now.getMonth(), glance.now.getDate() + index - 2)
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(day, "ddd").slice(0, index === 2 ? 3 : 1).toUpperCase(); color: FluidTokens.widgetMuted; font.pixelSize: FluidTokens.widgetCaption; font.family: FluidTokens.sans }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: day.getDate(); color: index === 2 ? FluidTokens.widgetText : FluidTokens.widgetMuted; font.pixelSize: index === 2 ? 34 : 22; font.bold: true; font.family: FluidTokens.sans } // scale: native Impasto glance type hierarchy
            }
        }
    }
    Column {
        id: clock
        anchors.right: parent.right; anchors.rightMargin: glance.inset
        anchors.verticalCenter: parent.verticalCenter
        Text { anchors.right: parent.right; text: Qt.formatTime(glance.now, "HH:mm"); font.pixelSize: 62; font.weight: Font.Black; font.family: FluidTokens.sans; color: FluidTokens.widgetText } // scale: native Impasto glance type hierarchy
        Text { anchors.right: parent.right; text: Qt.formatDate(glance.now, "dddd"); font.pixelSize: 20; font.bold: true; font.family: FluidTokens.sans; color: FluidTokens.widgetText } // scale: native Impasto glance type hierarchy
        Text { anchors.right: parent.right; text: Qt.formatDate(glance.now, "d MMMM"); font.pixelSize: 15; font.family: FluidTokens.sans; color: FluidTokens.widgetMuted } // scale: native Impasto glance type hierarchy
    }
}
