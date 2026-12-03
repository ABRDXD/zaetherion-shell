// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   M E D I A   C A R D
// │   the playing track · art, title, progress, transport
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: MediaDomain's active player; position leased while shown (bar/island/controls/MediaCard.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.view.contract
import qs.view.ui
import qs.view.cues
import qs.view.fluid

Card {
    id: root
    required property MediaDomain media
    readonly property var player: media.active
    readonly property bool seekable: (player?.length ?? 0) > 0
    HostLease { domain: root.media; feature: "position"; active: root.visible && !!root.player }
    function clock(seconds: real): string {
        const total = Math.max(0, Math.floor(seconds));
        const rest = total % 60;
        return Math.floor(total / 60) + ":" + (rest < 10 ? "0" : "") + rest;
    }
    Text {
        anchors.centerIn: parent
        visible: !root.player
        text: qsTr("Nothing playing")
        font.family: FluidTokens.sans
        font.pixelSize: FluidTokens.widgetCaption
        color: FluidTokens.widgetMuted
    }
    ColumnLayout {
        anchors.fill: parent
        visible: !!root.player
        spacing: 11 // scale: upstream MediaCard rhythm
        RowLayout {
            Layout.fillWidth: true
            spacing: 12 // scale: upstream MediaCard rhythm
            ClippingRectangle {
                Layout.preferredWidth: 58; Layout.preferredHeight: 58 // scale: upstream CoverArt size
                radius: 8 // scale: upstream radiusSmall
                color: Design.line
                Image { anchors.fill: parent; source: root.player?.artUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 2 // scale: upstream title-to-artist gap
                Text {
                    objectName: "mediaCardTitle"
                    Layout.fillWidth: true
                    text: root.player?.title ?? ""
                    elide: Text.ElideRight; maximumLineCount: 2; wrapMode: Text.Wrap
                    font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetBody; font.weight: Font.DemiBold
                    color: FluidTokens.widgetText
                }
                Text {
                    Layout.fillWidth: true
                    text: root.player?.artist ?? ""
                    elide: Text.ElideRight
                    font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
                    color: FluidTokens.widgetMuted
                }
            }
        }
        Item { Layout.fillHeight: true }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 3 // scale: upstream progress line
            visible: root.seekable
            radius: 1.5
            color: Design.line
            Rectangle {
                width: parent.width * Math.min(1, root.media.position / Math.max(1, root.player?.length ?? 1))
                height: parent.height; radius: parent.radius
                color: FluidTokens.mark
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 6 // scale: upstream transport gap
            Text {
                text: root.clock(root.media.position)
                visible: root.seekable
                font.family: FluidTokens.iconFamily; font.pixelSize: FluidTokens.widgetCaption
                color: FluidTokens.widgetMuted
            }
            Item { Layout.fillWidth: true }
            TransportKey { label: qsTr("Previous track"); text: "󰒮"; enabled: !!root.player?.canPrevious; opacity: enabled ? 1 : 0.35; onClicked: root.media.previous() } // scale: upstream disabled dim
            TransportKey { objectName: "mediaCardPlay"; label: root.player?.playing ? qsTr("Pause") : qsTr("Play"); text: root.player?.playing ? "󰏤" : "󰐊"; onClicked: root.media.togglePlaying() }
            TransportKey { label: qsTr("Next track"); text: "󰒭"; enabled: !!root.player?.canNext; opacity: enabled ? 1 : 0.35; onClicked: root.media.next() } // scale: upstream disabled dim
            Item { Layout.fillWidth: true }
            Text {
                text: root.clock(root.player?.length ?? 0)
                visible: root.seekable
                font.family: FluidTokens.iconFamily; font.pixelSize: FluidTokens.widgetCaption
                color: FluidTokens.widgetMuted
            }
        }
    }
}
