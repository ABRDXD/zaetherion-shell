import qs.view.cues
import qs.view.fluid
import qs.view.ui
import QtQuick
import QtQuick.Layouts

// What is playing (Z259, kept from Home before Z256): an open band between two rules, not a card. A hatched edge marks
// it; the cover is round inside a thin ring that carries the track's position; previous, play, next and the Media room
// on the right. Shapes as they were; colours are the lock's.
Item {
    id: root
    required property HomeSession session
    property bool narrow: false
    readonly property var ink: FluidTokens.deck
    readonly property var player: session.player
    readonly property real progress: (player?.length ?? 0) > 0 ? Math.max(0, Math.min(1, session.host.media.position / player.length)) : 0
    implicitHeight: narrow ? 92 : 104 // scale: the band, narrow and full

    Hairline { anchors.top: parent.top; width: parent.width; startNode: true; color: Qt.alpha(root.ink.white, 0.3) } // scale: the rule's ink
    Hairline { anchors.bottom: parent.bottom; width: parent.width; startNode: true; color: Qt.alpha(root.ink.white, 0.3) } // scale: the rule's ink
    Hatch {
        y: 10 // scale: inside the rules
        width: 22; height: parent.height - 20 // scale: the hatched edge
        color: root.ink.white
        strength: 0.6 // scale: the hatch's ink
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 36 // scale: past the hatch
        anchors.topMargin: 8; anchors.bottomMargin: 8 // scale: inside the rules
        spacing: 18 // scale: the band's gaps
        Replace {
            Layout.preferredWidth: root.height - 16; Layout.preferredHeight: root.height - 16 // scale: the cover inside the rules
            Layout.alignment: Qt.AlignVCenter
            value: root.player?.artUrl ?? ""
            axis: "x"; fluid: false; name: "home.cover"; scope: root
            delegate: CoverDisc {
                property var value
                width: root.height - 16; height: root.height - 16 // scale: the cover inside the rules
                source: value ?? ""
                progress: root.progress
                accent: root.ink.white
                spinning: root.player?.playing ?? false
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            Layout.minimumWidth: 0
            spacing: 4 // scale: the band's leading
            RowLayout {
                spacing: 8 // scale: a word space
                FStatusDot {
                    pulse: root.player?.playing ?? false
                    color: pulse ? root.ink.white : Qt.alpha(root.ink.white, 0.35) // scale: a quiet dot
                }
                FText {
                    text: root.player?.playing ? "ON AIR" : root.player ? "SIGNAL HELD" : "NO CARRIER"
                    technical: true
                    color: Qt.alpha(root.ink.white, 0.6) // scale: the second ink
                }
                FText {
                    visible: !!root.player
                    text: "VIA " + (root.player?.identity ?? "")
                    technical: true
                    color: Qt.alpha(root.ink.white, 0.45) // scale: the context ink
                }
            }
            FText {
                objectName: "home.signalTitle"
                Layout.fillWidth: true
                text: root.player?.title || "The room is quiet."
                headline: true
                font.pixelSize: root.narrow ? Design.readout : Design.figure
                font.weight: Font.Black
                font.capitalization: Font.MixedCase
                elide: Text.ElideRight
                maximumLineCount: 1
                color: root.ink.white
            }
            FText {
                Layout.fillWidth: true
                text: root.player?.artist || "Nothing needs to fill the silence."
                font.pixelSize: Design.control
                font.capitalization: Font.MixedCase
                elide: Text.ElideRight
                color: Qt.alpha(root.ink.white, 0.6) // scale: the second ink
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: 6 // scale: the keys' gap
            PrintKey {
                objectName: "home.previous"
                symbol: "skip_previous"
                hint: qsTr("Previous")
                enabled: root.player?.canPrevious ?? false
                onClicked: root.session.previous()
            }
            PrintKey {
                objectName: "home.play"
                symbol: root.player?.playing ? "pause" : "play_arrow"
                hint: qsTr("Play / pause")
                on: true
                enabled: root.player?.canToggle ?? false
                onClicked: root.session.togglePlaying()
            }
            PrintKey {
                objectName: "home.next"
                symbol: "skip_next"
                hint: qsTr("Next")
                enabled: root.player?.canNext ?? false
                onClicked: root.session.next()
            }
            PrintKey {
                objectName: "home.media"
                symbol: "arrow_forward"
                hint: qsTr("Open the Media room")
                onClicked: root.session.navigate("media")
            }
        }
    }
}
