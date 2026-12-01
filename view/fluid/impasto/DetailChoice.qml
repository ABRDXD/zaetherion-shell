// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D E T A I L   C H O I C E
// │   one of a set · name and check
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: Design roles (bar/island/DetailChoice.qml).

import QtQuick
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

Rectangle {
    id: root
    property string text: ""
    property bool chosen: false
    signal picked()
    width: parent ? parent.width : 0
    height: Detail.row
    radius: 8 // scale: upstream radiusSmall
    color: chosen || pick.containsMouse ? Design.hover : "transparent"
    Tween on color { scope: root; ColorAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoTintEasing } }
    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checked: chosen
    Accessible.onPressAction: picked()
    Text {
        x: 30 // scale: upstream choice inset
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 64 // scale: upstream check lane
        elide: Text.ElideRight
        text: root.text
        font.family: FluidTokens.sans; font.pixelSize: 12 // scale: upstream fontSizeRegular - 1
        color: FluidTokens.widgetText
    }
    Text {
        anchors.right: parent.right; anchors.rightMargin: 12 // scale: upstream check inset
        anchors.verticalCenter: parent.verticalCenter
        visible: root.chosen
        text: "󰄬"
        font.family: FluidTokens.iconFamily; font.pixelSize: FluidTokens.widgetBody
        color: Design.readable(Design.accent, Design.hover)
    }
    MouseArea {
        id: pick
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.picked()
    }
}
