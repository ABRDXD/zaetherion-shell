// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   P I L L   B U T T O N
// │   capsule action button · filled while on
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: FluidTokens roles, Tween (components/PillButton.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.ui
import qs.view.cues
import qs.view.fluid

// Capsule action button. `active` fills it with the mark, which is how a toggle that is currently on reads.
Rectangle {
    id: root
    property string text: ""
    property string icon: ""
    property bool active: false
    property bool enabled: true
    signal clicked()
    implicitHeight: 28 // scale: upstream pill
    implicitWidth: layout.implicitWidth + 2 * 10 // scale: upstream horizontalPadding
    radius: height / 2
    opacity: root.enabled ? 1 : 0.4 // scale: upstream disabled dim
    color: root.active ? FluidTokens.mark : mouse.containsMouse ? Design.hover : Qt.alpha(Design.hover, 0)
    border.color: root.active || mouse.containsMouse ? FluidTokens.mark : Design.line
    border.width: 1
    Tween on color { ColorAnimation { duration: Motion.impastoFast } }
    Tween on border.color { ColorAnimation { duration: Motion.impastoFast } }
    Tween on opacity { NumberAnimation { duration: Motion.impastoFast } }
    Accessible.role: Accessible.Button
    Accessible.name: root.text
    Accessible.checked: root.active
    Accessible.onPressAction: if (root.enabled) root.clicked()
    RowLayout {
        id: layout
        anchors.centerIn: parent
        spacing: 6 // scale: upstream glyph gap
        Text {
            visible: root.icon !== ""
            text: root.icon
            font.family: FluidTokens.iconFamily; font.pixelSize: 12 // scale: upstream glyph
            color: root.active ? FluidTokens.onMark : FluidTokens.mark
        }
        Text {
            visible: root.text !== ""
            text: root.text
            font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
            font.weight: root.active ? Font.DemiBold : Font.Normal
            color: root.active ? FluidTokens.onMark : FluidTokens.widgetText
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
