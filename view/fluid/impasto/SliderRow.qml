// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   S L I D E R   R O W
// │   a level as a pill · icon, fill and reading
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: levels 0-100 from the host's domains (components/SliderRow.qml).

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.view.ui
import qs.view.cues
import qs.view.fluid

// A level as a filled pill: the icon (click: mute), the reading, an optional chevron for the detail panel.
Item {
    id: root
    property string icon: ""
    property int value: 0
    property int from: 0
    property int to: 100
    property string unit: "%"
    property bool available: true
    property bool dimmed: false
    property bool expandable: false
    property string label: ""
    signal moved(int value)
    signal iconClicked()
    signal expandClicked()
    implicitHeight: 40 // scale: upstream SliderRow height
    Accessible.role: Accessible.Slider
    Accessible.name: label
    Rectangle {
        id: pill
        anchors.fill: parent
        radius: height / 2
        color: Design.hover
        border.color: slider.hovered ? Design.line : "transparent"
        border.width: 1
        opacity: root.available ? 1 : 0.45 // scale: upstream unavailable dim
        Rectangle {
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            width: Math.max(parent.height, parent.width * slider.position)
            radius: parent.radius
            color: root.dimmed ? Design.line : FluidTokens.mark
            opacity: root.dimmed ? 1 : 0.9 // scale: upstream fill opacity
            Tween on width { scope: pill; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 13; anchors.rightMargin: 14 // scale: upstream SliderRow insets
            spacing: 10 // scale: upstream SliderRow gap
            Text {
                text: root.icon
                font.family: FluidTokens.iconFamily
                font.pixelSize: 15 // scale: upstream SliderRow glyph
                color: root.dimmed ? FluidTokens.widgetMuted : FluidTokens.onMark
                MouseArea {
                    anchors.fill: parent; anchors.margins: -6 // scale: upstream icon hit slop
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.iconClicked()
                }
            }
            Item { Layout.fillWidth: true }
            Text {
                text: root.value + root.unit
                font.family: FluidTokens.sans
                font.pixelSize: FluidTokens.widgetCaption
                font.weight: Font.DemiBold
                color: root.dimmed ? FluidTokens.widgetMuted : FluidTokens.widgetText
            }
            Text {
                visible: root.expandable
                text: "󰅂"
                font.family: FluidTokens.iconFamily
                font.pixelSize: FluidTokens.widgetBody
                color: more.containsMouse ? FluidTokens.widgetText : FluidTokens.widgetMuted
            }
        }
        Slider {
            id: slider
            objectName: "sliderRowInput"
            anchors.fill: parent
            anchors.rightMargin: root.expandable ? 32 : 0 // scale: upstream chevron lane
            from: root.from; to: root.to; value: root.value
            enabled: root.available
            opacity: 0
            onMoved: root.moved(Math.round(slider.value))
        }
        MouseArea {
            id: more
            objectName: "sliderRowMore"
            anchors.right: parent.right
            width: 32; height: parent.height // scale: upstream chevron lane
            visible: root.expandable
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expandClicked()
        }
    }
}
