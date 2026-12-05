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
import "Detail.js" as Detail

Item {
    id: rest
    required property HostAdapter host
    required property date now
    // A tray item's right click asks for its menu (TrayService.open); the island shows it.
    signal trayMenu(string id)
    // Bar.activate: a piece asks for its module (volume, battery, network, notifications, media).
    signal open(string what)
    // Bar.qml: only the island (the time and its activity sides, ModuleService.restWidth) opens the glance;
    // the sides (BarZone) take their own pointer. An activity side under the pointer holds it off (IslandRest.busy).
    readonly property bool middleHovered: middleHover.hovered
    readonly property bool busy: leading.containsMouse || trailing.containsMouse
    readonly property int clockCore: 72 // scale: ModuleService.clockCore, a 24-hour time
    readonly property int activitySide: 64 // scale: ModuleService.activitySide, one activity
    // BarChip's hover card (the owner's Impasto: chipHover "card"): the piece under a resting pointer and its
    // "name · value", which the island hangs under the band (Bar.qml's peek).
    property Item peekSource: null
    readonly property string peekText: peekSource?.peekLabel ?? ""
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
                id: pip
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                width: modelData.active ? 22 : 7; height: 6; radius: height / 2 // scale: October workspace pips
                color: modelData.active || pipMouse.containsMouse ? FluidTokens.mark : Design.hover
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Workspace %1").arg(modelData.id)
                // WorkspacesWidget: fills the slot, gap included; a 6 px target is too small.
                MouseArea {
                    id: pipMouse
                    objectName: "workspacePip-" + pip.modelData.id
                    anchors.centerIn: parent
                    width: parent.width + 7; height: 28 // scale: the pip and its gap, the band's height
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: rest.host.workspaces.switchTo(String(pip.modelData.id))
                }
            }
        }
        // MediaModule's chip: the artwork as a disc inside a ring driven by loudness, white because
        // loudness has no level worth colouring.
        Chip {
            objectName: "chip-media"
            visible: !!rest.player
            width: 34; height: width // scale: the October media chip, measured
            Accessible.name: qsTr("Media")
            value: rest.player ? (rest.player.title || rest.player.identity || qsTr("Playing")) : qsTr("Nothing playing")
            onActivated: rest.open("media")
            RingIndicator {
                anchors.fill: parent; thickness: rest.ringStroke
                progress: rest.playing ? rest.loudness : 0
                trackColor: FluidTokens.indicatorDim; fillColor: FluidTokens.indicator
                sweepDuration: Motion.impastoSweep
                Cover { anchors.centerIn: parent; width: 20; height: width; round: true } // scale: round(capsule × 0.62)
            }
        }
    }
    // The island: the time and, with a track, its two activity sides. Hovering it opens the glance (Island.qml).
    Item {
        anchors.centerIn: parent
        width: rest.clockCore + (rest.player ? 2 * rest.activitySide : 0); height: parent.height
        HoverHandler { id: middleHover }
        // IslandRest Segment: each side holds the glance off and opens its activity's detail.
        MouseArea {
            id: leading
            objectName: "activityLeading"
            visible: !!rest.player
            width: rest.activitySide; height: parent.height
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: rest.open("media")
        }
        MouseArea {
            id: trailing
            visible: !!rest.player
            anchors.right: parent.right
            width: rest.activitySide; height: parent.height
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: rest.open("media")
        }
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
                Highlight { lit: trayMouse.containsMouse }
                Mark { text: modelData.glyph || "󰀻"; font.pixelSize: rest.chipGlyph }
                Accessible.role: Accessible.Button
                Accessible.name: modelData.title || modelData.id
                // TrayWidget: left activates, middle is the secondary action, right opens the menu.
                MouseArea {
                    id: trayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: event => {
                        if (event.button === Qt.RightButton) { if (slot.modelData.hasMenu) rest.trayMenu(slot.modelData.id) }
                        else if (event.button === Qt.MiddleButton) rest.host.tray.secondary(slot.modelData.id)
                        else rest.host.tray.activate(slot.modelData.id)
                    }
                    onWheel: event => rest.host.tray.scroll(slot.modelData.id, event.angleDelta.y / 120) // scale: one notch

                }
            }
        }
        Chip {
            objectName: "chip-notifications"
            width: 22; height: 28 // scale: ChipFace slot
            Accessible.name: qsTr("Notifications")
            value: String(rest.host.notifications.items.length)
            onActivated: rest.open("notifications")
            Mark { text: "󰂚"; font.pixelSize: rest.chipGlyph }
        }
        // NetworkService.icon.
        Chip {
            objectName: "chip-network"
            width: 22; height: 28 // scale: ChipFace slot
            Accessible.name: qsTr("Network")
            value: rest.host.network.name
            onActivated: rest.open("network")
            Mark {
                text: rest.host.network.kind === "ethernet" && rest.host.network.connected ? "󰈁" : rest.host.network.connected ? "󰤨" : "󰤯"
                font.pixelSize: rest.chipGlyph
            }
        }
        Chip {
            objectName: "chip-volume"
            width: rest.ring; height: width
            Accessible.name: qsTr("Volume")
            value: rest.host.audio.output?.muted ? qsTr("Muted") : Math.round((rest.host.audio.output?.volume ?? 0) * 100) + "%"
            onActivated: rest.open("volume")
            // VolumeModule's chip: the ring stays white, volume is a choice, not a warning.
            RingIndicator {
                anchors.fill: parent; thickness: rest.ringStroke; trackColor: FluidTokens.indicatorDim; fillColor: FluidTokens.indicator
                progress: rest.host.audio.output?.muted ? 0 : rest.host.audio.output?.volume ?? 0
                Mark { text: Detail.volumeGlyph(rest.host.audio.output); font.pixelSize: rest.ringGlyph; color: rest.host.audio.output?.muted ? FluidTokens.widgetMuted : FluidTokens.indicator }
            }
        }
        Chip {
            objectName: "chip-battery"
            width: rest.ring; height: width
            Accessible.name: qsTr("Battery")
            value: Math.round(rest.host.power.battery.level * 100) + "%"
            onActivated: rest.open("battery")
            BatteryRing { anchors.fill: parent; battery: rest.host.power.battery; thickness: rest.ringStroke; glyphSize: rest.ringGlyph }
        }
    }

    // BarChip: the hover light, a capsule under the piece, and the piece's click.
    component Highlight: Rectangle {
        property bool lit: false
        anchors.centerIn: parent
        width: parent.width + 4; height: 26; radius: height / 2 // scale: BarChip's light, capsule less 6
        color: Design.hover
        opacity: lit ? 1 : 0
        Tween on opacity { NumberAnimation { duration: Motion.impastoFast } }
    }
    component Chip: Item {
        id: chip
        signal activated()
        property string value
        readonly property string peekLabel: value !== "" ? Accessible.name + " · " + value : Accessible.name
        Accessible.role: Accessible.Button
        Highlight { lit: hit.containsMouse }
        // A moment's rest before the card, so passing over pieces shows nothing.
        Timer { id: peekIntent; interval: 280; onTriggered: rest.peekSource = chip } // scale: BarChip's peekIntent
        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: {
                if (containsMouse) peekIntent.restart()
                else { peekIntent.stop(); if (rest.peekSource === chip) rest.peekSource = null }
            }
            onClicked: { peekIntent.stop(); if (rest.peekSource === chip) rest.peekSource = null; chip.activated() }
        }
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
