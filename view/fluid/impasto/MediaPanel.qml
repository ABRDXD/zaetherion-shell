// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   M E D I A   P A N E L
// │   what the media piece opens · cover, track, lyrics
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: MediaDomain and LyricsDomain, leased while open; the cover in the rectangle shape the owner's Impasto uses (bar/island/MediaPanel.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.view.contract
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

// A wide panel: the cover, then the track, a seek bar, the controls, a switcher when more than one player is around,
// and the lyrics beside them, the line being sung large. Space plays or pauses, Left and Right seek by 5 seconds.
FocusScope {
    id: root
    required property MediaDomain media
    required property LyricsDomain lyrics
    readonly property var player: media.active
    readonly property real length: player?.length ?? 0
    readonly property var lines: Detail.lyricLines(lyrics)
    readonly property int current: Detail.sungLine(lines, media.position)
    HostLease { domain: root.media; feature: "position"; active: !!root.player }
    HostLease { domain: root.lyrics; feature: "lyrics"; active: !!root.player }
    Keys.onSpacePressed: media.togglePlaying()
    Keys.onLeftPressed: if (player?.canSeek) media.seek(Math.max(0, media.position - 5)) // scale: 5 s a key
    Keys.onRightPressed: if (player?.canSeek) media.seek(Math.min(length, media.position + 5)) // scale: 5 s a key
    Text {
        anchors.centerIn: parent
        visible: !root.player
        text: qsTr("Nothing is playing")
        font.family: FluidTokens.sans; font.pixelSize: 14 // scale: Theme.fontSizeMedium
        color: FluidTokens.widgetMuted
    }
    RowLayout {
        anchors.fill: parent
        visible: !!root.player
        spacing: 24 // scale: upstream panel gap
        // The cover. shortcut: always the rectangle (the owner's mediaCover); a round, turning cover needs the setting.
        Item {
            id: disc
            Layout.preferredWidth: 270 // scale: upstream cover column
            Layout.fillHeight: true
            ClippingRectangle {
                objectName: "playerCover"
                anchors.centerIn: parent
                width: Math.min(disc.width, disc.height) - 24; height: width // scale: upstream cover margin
                radius: width * 0.24 * 0.6 // scale: Theme.pictureCorner × the panel's cornerScale
                color: Design.hover
                Image {
                    anchors.fill: parent
                    source: root.player?.artUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize: Qt.size(600, 600) // scale: upstream sourceEdge, one decode for the whole morph
                }
            }
        }
        ColumnLayout {
            Layout.preferredWidth: 320; Layout.maximumWidth: 320 // scale: upstream track column
            Layout.fillWidth: false
            Layout.fillHeight: true
            spacing: 6 // scale: upstream column rhythm
            Item { Layout.fillHeight: true }
            Text {
                objectName: "playerTitle"
                Layout.fillWidth: true
                text: root.player?.title ?? ""
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 19; font.weight: Font.DemiBold // scale: Theme.fontSizeLarge + 3
                color: FluidTokens.widgetText
            }
            Text {
                Layout.fillWidth: true
                text: [root.player?.artist ?? "", root.player?.album ?? ""].filter(part => part !== "").join(" · ")
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 13 // scale: Theme.fontSizeRegular
                color: FluidTokens.widgetMuted
            }
            // The seek bar; a stream without a length has nothing to seek.
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 22; Layout.topMargin: 8 // scale: upstream seek bar
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width; height: 6; radius: 3 // scale: upstream track
                    color: Design.hover
                    Rectangle {
                        width: parent.width * Math.min(1, root.media.position / Math.max(1, root.length))
                        height: parent.height; radius: parent.radius
                        color: FluidTokens.mark
                    }
                }
                MouseArea {
                    objectName: "playerSeek"
                    anchors.fill: parent
                    enabled: !!root.player?.canSeek && root.length > 0
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: mouse => root.media.seek(mouse.x / width * root.length)
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: Detail.clock(root.media.position)
                    font.family: FluidTokens.sans; font.pixelSize: 10; font.features: { "tnum": 1 } // scale: Theme.fontSizeLabel
                    color: FluidTokens.widgetMuted
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: Detail.clock(root.length)
                    font.family: FluidTokens.sans; font.pixelSize: 10; font.features: { "tnum": 1 } // scale: Theme.fontSizeLabel
                    color: FluidTokens.widgetMuted
                }
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 18 // scale: upstream transport gap
                TransportKey { label: qsTr("Previous track"); text: "󰒮"; font.pixelSize: 20; enabled: !!root.player?.canPrevious; opacity: enabled ? 1 : 0.35; onClicked: root.media.previous() } // scale: upstream iconSize, disabled dim
                // Round at rest, a squircle while playing.
                Rectangle {
                    objectName: "playerPlay"
                    implicitWidth: 52; implicitHeight: 52 // scale: upstream play button
                    radius: root.player?.playing ? 16 : 26 // scale: upstream squircle and circle
                    color: FluidTokens.mark
                    Tween on radius { NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
                    Accessible.role: Accessible.Button
                    Accessible.name: root.player?.playing ? qsTr("Pause") : qsTr("Play")
                    Accessible.onPressAction: root.media.togglePlaying()
                    Mark { text: root.player?.playing ? "󰏤" : "󰐊"; font.pixelSize: 24; color: FluidTokens.onMark } // scale: upstream play glyph
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.media.togglePlaying() }
                }
                TransportKey { label: qsTr("Next track"); text: "󰒭"; font.pixelSize: 20; enabled: !!root.player?.canNext; opacity: enabled ? 1 : 0.35; onClicked: root.media.next() } // scale: upstream iconSize, disabled dim
            }
            // The player switcher, with more than one player around.
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 6 // scale: upstream switcher gap
                visible: root.media.players.length > 1
                spacing: 6 // scale: upstream switcher gap
                Repeater {
                    model: root.media.players
                    Rectangle {
                        id: chip
                        required property var modelData
                        readonly property bool current: root.player?.id === modelData.id
                        objectName: "player-" + modelData.id
                        width: chipLabel.implicitWidth + 20; height: 26; radius: 13 // scale: upstream player chip
                        color: current ? FluidTokens.mark : Design.hover
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: chipLabel.text
                        Accessible.checked: current
                        Text {
                            id: chipLabel
                            anchors.centerIn: parent
                            text: chip.modelData.identity || qsTr("Player")
                            font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
                            color: chip.current ? FluidTokens.onMark : FluidTokens.widgetText
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.media.select(chip.modelData.id) }
                    }
                }
            }
            Item { Layout.fillHeight: true }
        }
        // The lyrics: the line being sung large and its neighbours dimmed; otherwise what is the matter.
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            Text {
                anchors.centerIn: parent
                width: parent.width
                visible: root.lines.length === 0
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: root.lyrics.status === "loading" ? qsTr("Looking for lyrics") : qsTr("No lyrics")
                font.family: FluidTokens.sans; font.pixelSize: 13 // scale: Theme.fontSizeRegular
                color: FluidTokens.widgetMuted
            }
            ListView {
                objectName: "playerLyrics"
                anchors.fill: parent
                visible: root.lines.length > 0
                model: root.lines
                currentIndex: Math.max(0, root.current)
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: height / 2 - 20; preferredHighlightEnd: height / 2 + 20 // scale: upstream sung band
                highlightMoveDuration: Motion.impastoMorph
                interactive: false
                spacing: 6 // scale: upstream line gap
                delegate: Text {
                    required property var modelData
                    required property int index
                    readonly property bool sung: index === root.current
                    width: ListView.view.width
                    wrapMode: Text.WordWrap
                    text: modelData.text || "♪"
                    font.family: FluidTokens.sans
                    font.pixelSize: sung ? 18 : 13 // scale: Theme.fontSizeLarge + 2, fontSizeRegular
                    font.weight: sung ? Font.DemiBold : Font.Normal
                    color: sung ? FluidTokens.widgetText : FluidTokens.widgetMuted
                    opacity: sung ? 1 : Math.max(0.25, 1 - Math.abs(index - root.current) * 0.2) // scale: upstream fade by distance
                    Tween on font.pixelSize { NumberAnimation { duration: Motion.impastoFast } }
                }
            }
        }
    }
}
