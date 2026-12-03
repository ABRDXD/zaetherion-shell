// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   O S D   L A Y E R                                                      │
// │   transient events · icon, level bar and reading                         │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: reads the OsdDomain event {kind, level, muted}; glyphs from AudioService,
// BrightnessService and the microphone announcement upstream.

import QtQuick
import qs.view.ui
import qs.view.cues
import qs.view.fluid

// One layer for every ephemeral event. Volume, brightness and the microphone differ only in the icon, the reading
// and whether there is a level to draw. Centred as a group with a fixed-width track.
Item {
    id: root
    property var event: ({})
    readonly property string kind: event?.kind ?? ""
    readonly property int percent: Math.round((event?.level ?? 0) * 100)
    readonly property string icon: {
        if (kind === "mic") return event.muted ? "󰍭" : "󰍬";
        if (kind === "brightness") return percent < 34 ? "󰃞" : percent < 67 ? "󰃟" : "󰃠";
        if (event?.muted) return "󰝟";
        return percent === 0 ? "󰕿" : percent < 50 ? "󰖀" : "󰕾";
    }
    // The microphone is announced, not measured (OsdService.microphone).
    readonly property real progress: kind === "mic" ? -1 : Math.min(1, Math.max(0, event?.level ?? 0))
    readonly property string label: kind === "mic" ? (event.muted ? qsTr("Microphone muted") : qsTr("Microphone live"))
                                                    : percent + "%"
    readonly property bool hasLevel: progress >= 0

    Row {
        anchors.centerIn: parent
        spacing: 12 // scale: upstream OsdLayer group spacing
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.family: FluidTokens.iconFamily
            font.pixelSize: 15 // scale: upstream OsdLayer glyph
            // The glyph identifies the control; the level carries the palette.
            color: FluidTokens.indicator
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.hasLevel
            width: 130; height: 6 // scale: upstream OsdLayer track
            radius: height / 2
            color: Design.hover
            Rectangle {
                width: Math.max(parent.height, parent.width * root.progress)
                height: parent.height
                radius: height / 2
                color: FluidTokens.mark
                Tween on width { NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            // Fixed width so the group does not shift from one digit to three, never narrower than the text.
            width: Math.max(34, implicitWidth) // scale: upstream OsdLayer reading width
            horizontalAlignment: Text.AlignRight
            text: root.label
            font.family: FluidTokens.sans
            font.pixelSize: FluidTokens.widgetCaption
            font.weight: Font.DemiBold
            color: FluidTokens.widgetText
        }
    }
}
