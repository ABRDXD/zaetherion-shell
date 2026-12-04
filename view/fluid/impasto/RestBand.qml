// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   I S L A N D   R E S T                                                  │
// │   resting island · the clock and running activities                      │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: bar/island/IslandRest.qml with the October bar's side zones folded in
// (WorkspacesWidget pips, MediaModule's ring chip, TrayWidget, the Notifications/Network ChipFaces and the
// Volume/Battery rings), laid out from the owner's 26 October screenshot and fed by HostAdapter domains.

pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import qs.view.contract
import qs.view.fluid
import qs.view.cues
import qs.view.ui
import "Spectrum.js" as Spectrum

Item {
    id: rest
    required property HostAdapter host
    required property date now
    // A tray item's right click asks for its menu (TrayService.open); the island shows it.
    signal trayMenu(string id)
    // Only the time opens the glance (IslandRest: a side under the pointer holds it off), so the workspaces, media
    // and tray stay usable under the pointer. The island dwells on clockHovered; a click opens it at once.
    readonly property bool clockHovered: clockHover.hovered
    signal clockClicked()
    readonly property var player: host.media.active
    readonly property bool playing: !!player?.playing
    // CavaService.values and .level, from the leased spectrum; flat while paused or reduced.
    readonly property var eight: playing && !Motion.reduced ? Spectrum.island(host.media.spectrum, 8) : []
    readonly property real loudness: Spectrum.level(eight)
    // ChipFace: glyphs at 0.44 and ring glyphs at 0.38 of Theme.capsuleHeight (32).
    readonly property int chipGlyph: 14
    readonly property int ringGlyph: 12
    readonly property int ring: 28 // scale: the October ring chips, measured
    readonly property real ringStroke: 2.5

    Row {
        x: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 7 // scale: October workspace pips
        Repeater {
            model: rest.host.workspaces.workspaces
            Rectangle {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                width: modelData.active ? 22 : 7; height: 6; radius: height / 2
                color: modelData.active ? FluidTokens.mark : Design.hover
            }
        }
        // MediaModule's chip: the artwork as a disc inside a ring driven by loudness, white because
        // loudness has no level worth colouring.
        RingIndicator {
            visible: !!rest.player
            width: 34; height: width; thickness: rest.ringStroke // scale: the October media chip, measured
            progress: rest.playing ? rest.loudness : 0
            trackColor: FluidTokens.indicatorDim; fillColor: FluidTokens.indicator
            sweepDuration: Motion.impastoSweep
            Cover { anchors.centerIn: parent; width: 20; height: width; round: true } // scale: round(capsule × 0.62)
        }
    }
    // Pointer handlers, not a MouseArea: a MouseArea's grab on the click hid the pointer's leaving from the island.
    Item {
        objectName: "restClock"
        anchors.centerIn: parent
        width: time.implicitWidth + 24; height: parent.height // scale: 12 px either side of the time
        HoverHandler { id: clockHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: rest.clockClicked() }
    }
    Text { id: time; anchors.centerIn: parent; text: Qt.formatTime(rest.now, "HH:mm"); font.family: FluidTokens.sans; font.pixelSize: 14; font.weight: Font.DemiBold; color: FluidTokens.widgetText } // scale: native Impasto face typography
    // The track as an activity either side of the time: mark leading, figure trailing (IslandRest Segment).
    Cover {
        visible: !!rest.player
        anchors.verticalCenter: parent.verticalCenter; anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -67; width: 20; height: width // scale: CoverArt in the leading activity side
    }
    Waveform {
        visible: !!rest.player
        anchors.verticalCenter: parent.verticalCenter; anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: 68 // scale: the trailing activity side
        values: rest.eight; active: rest.playing; barColor: FluidTokens.indicator
    }
    Row {
        anchors.right: parent.right; anchors.rightMargin: 14 // scale: clear the right fillet
        anchors.verticalCenter: parent.verticalCenter; spacing: 6 // scale: status marks
        Repeater {
            model: rest.host.tray.items
            Item {
                id: slot
                required property var modelData
                width: 22; height: 28 // scale: TrayWidget slot
                objectName: "trayItem-" + modelData.id
                Mark { text: modelData.glyph || "󰀻"; font.pixelSize: rest.chipGlyph }
                Accessible.role: Accessible.Button
                Accessible.name: modelData.title || modelData.id
                // TrayWidget: left activates, middle is the secondary action, right opens the menu.
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: event => {
                        if (event.button === Qt.RightButton) { if (slot.modelData.hasMenu) rest.trayMenu(slot.modelData.id) }
                        else if (event.button === Qt.MiddleButton) rest.host.tray.secondary(slot.modelData.id)
                        else rest.host.tray.activate(slot.modelData.id)
                    }
                }
            }
        }
        Item { width: 22; height: 28; Mark { text: "󰂚"; font.pixelSize: rest.chipGlyph } } // scale: ChipFace slot
        // NetworkService.icon.
        Item {
            width: 22; height: 28 // scale: ChipFace slot
            Mark {
                text: rest.host.network.kind === "ethernet" && rest.host.network.connected ? "󰈁" : rest.host.network.connected ? "󰤨" : "󰤯"
                font.pixelSize: rest.chipGlyph
            }
        }
        RingIndicator { width: rest.ring; height: width; thickness: rest.ringStroke; trackColor: FluidTokens.indicatorDim; progress: rest.host.audio.output?.volume ?? 0; fillColor: FluidTokens.indicator; Mark { text: "󰕾"; font.pixelSize: rest.ringGlyph } }
        RingIndicator { width: rest.ring; height: width; thickness: rest.ringStroke; trackColor: FluidTokens.indicatorDim; progress: rest.host.power.battery.level; fillColor: Design.success; Mark { text: "󰁹"; font.pixelSize: rest.ringGlyph } }
    }

    // components/CoverArt.qml: a rounded rectangle or a circle; without a picture a tile and a note.
    component Cover: ClippingRectangle {
        id: cover
        property bool round: false
        radius: round ? width / 2 : width * 0.22 // scale: Theme.pictureCorner
        color: art.status === Image.Ready ? "transparent" : Design.hover
        Image {
            id: art
            anchors.fill: parent
            source: rest.player?.artUrl || ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: 44; sourceSize.height: 44 // scale: decoded at twice the chip
        }
        Mark { visible: art.status !== Image.Ready; text: "󰎇"; font.pixelSize: Math.round(cover.width * 0.55); color: FluidTokens.indicator } // scale: IslandRest cover glyph, 0.55 of the round art
    }
}
