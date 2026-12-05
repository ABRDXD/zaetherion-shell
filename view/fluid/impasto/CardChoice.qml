// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C A R D   C H O I C E
// │   one option of a list on a card · an output, an input
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: FluidTokens roles (components/CardChoice.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

// One option of a list on a card, in the height of a row. The chosen one is marked; a click on another is `picked`.
Item {
    id: root
    property string text: ""
    property bool chosen: false
    signal picked()
    Layout.fillWidth: true
    Layout.preferredHeight: Detail.cardRow
    Accessible.role: Accessible.RadioButton
    Accessible.name: root.text
    Accessible.checked: root.chosen
    Rectangle {
        anchors.fill: parent; anchors.leftMargin: -8; anchors.rightMargin: -8 // scale: upstream hover overhang
        radius: 8 // scale: Theme.radiusSmall
        color: Design.hover
        opacity: mouse.containsMouse && !root.chosen ? 1 : 0
        Tween on opacity { NumberAnimation { duration: Motion.impastoFast } }
    }
    Text {
        anchors.left: parent.left; anchors.right: check.left; anchors.rightMargin: 10 // scale: upstream gap
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        elide: Text.ElideRight
        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
        font.weight: root.chosen ? Font.DemiBold : Font.Normal
        color: root.chosen ? FluidTokens.widgetText : FluidTokens.widgetMuted
    }
    Text {
        id: check
        anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        visible: root.chosen
        text: "󰄬"
        font.family: FluidTokens.iconFamily; font.pixelSize: 13 // scale: Theme.fontSizeRegular
        color: FluidTokens.mark
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.chosen ? Qt.ArrowCursor : Qt.PointingHandCursor
        onClicked: if (!root.chosen) root.picked()
    }
}
