// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D O C K   I T E M                                                      │
// │   one application on the dock · its icon, its dot and its drag           │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-03: fixed pin order, host icons and window counts.

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import qs.view.cues
import qs.view.fluid
import qs.view.ui

AbstractButton {
    id: root
    required property var entry
    required property bool menuOpen
    signal activated()
    signal menuRequested()
    signal launchRequested()
    objectName: "dock-" + entry.key
    text: entry.name
    Accessible.name: text
    width: 48; height: width // scale: reference dock icon slot
    hoverEnabled: true
    onClicked: activated()
    Keys.onMenuPressed: menuRequested()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_F10 && event.modifiers & Qt.ShiftModifier) {
            menuRequested()
            event.accepted = true
        } else event.accepted = false
    }
    TapHandler {
        acceptedButtons: Qt.RightButton | Qt.MiddleButton
        onTapped: (point, button) => button === Qt.RightButton ? root.menuRequested() : root.launchRequested()
    }
    background: Rectangle {
        radius: FluidTokens.controlRadius
        color: root.hovered ? Design.hover : Design.islandFill
        border.color: Design.focused(root) ? FluidTokens.mark : color
    }
    contentItem: Item {
        id: icon
        scale: root.hovered ? 1.125 : 1 // scale: upstream dockLift
        Tween on scale { scope: icon; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
        Image {
            id: picture
            anchors.fill: parent; anchors.margins: 1 // scale: upstream dockInset
            readonly property string iconName: root.entry.app?.icon || ""
            source: !iconName ? "" : /^(file:|image:|qrc:|\/)/.test(iconName) ? iconName : Quickshell.iconPath(iconName, true)
            sourceSize: Qt.size(root.width * 2, root.height * 2) // scale: HiDPI and hover lift
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }
        Text {
            anchors.centerIn: parent
            visible: picture.status !== Image.Ready
            font.family: FluidTokens.iconFamily; font.pixelSize: FluidTokens.widgetReading
            color: FluidTokens.widgetMuted
            text: "󰀻"
        }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        spacing: 3 // scale: one less than dot diameter
        Repeater {
            model: Math.min(3, root.entry.windows.length) // scale: at most three dots
            Rectangle {
                width: FluidTokens.unit; height: width; radius: width / 2 // scale: round indicator
                color: root.entry.windows.some(w => w.focused) ? FluidTokens.mark : FluidTokens.widgetMuted
            }
        }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top; anchors.bottomMargin: FluidTokens.street
        visible: !root.menuOpen && (root.hovered || Design.focused(root))
        width: label.width + FluidTokens.gap
        height: Design.minHit
        color: Design.islandFill; radius: FluidTokens.controlRadius
        Text {
            id: label; anchors.centerIn: parent
            text: root.text; textFormat: Text.PlainText
            font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetBody
            color: FluidTokens.widgetText
        }
    }
}
