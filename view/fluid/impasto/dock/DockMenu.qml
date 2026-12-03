// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D O C K   M E N U                                                      │
// │   one application's windows · and what can be done to it                 │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-03: list the host's workspaces and launch a new window.

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import qs.view.fluid
import qs.view.ui

FocusScope {
    id: root
    required property var entry
    signal dismissed()
    signal windowChosen(var workspace)
    signal launchRequested()
    readonly property int inset: 6 // scale: upstream menu padding
    implicitWidth: 250 // scale: fixed width keeps long window titles from moving the shelf
    implicitHeight: rows.height + inset * 2 // scale: inset top and bottom
    Component.onCompleted: (windows.itemAt(0) ?? launch).forceActiveFocus() // scale: keyboard starts on the first available action
    Keys.onEscapePressed: dismissed()
    Rectangle {
        anchors.fill: parent
        radius: FluidTokens.controlRadius; color: Design.islandFill; border.color: Design.line
        TapHandler {} // Keep presses on the menu's padding out of the outside-click handler.
    }
    component MenuRow: AbstractButton {
        id: action
        property bool current: false
        property string workspace: ""
        width: rows.width; height: 30 // scale: upstream menu row
        Accessible.name: workspace ? text + ", " + qsTr("Workspace") + " " + workspace : text
        hoverEnabled: true
        background: Rectangle {
            radius: FluidTokens.controlRadius
            color: action.hovered ? Design.hover : Design.islandFill
            border.color: Design.focused(action) ? FluidTokens.mark : color
        }
        contentItem: Item {
            Rectangle {
                x: FluidTokens.unit * 2 // scale: leading menu inset
                anchors.verticalCenter: parent.verticalCenter
                width: FluidTokens.unit; height: width; radius: width / 2 // scale: focused window dot
                visible: action.current; color: FluidTokens.mark
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 20 // scale: title column past the dot
                anchors.right: ws.left; anchors.rightMargin: FluidTokens.unit
                anchors.verticalCenter: parent.verticalCenter
                text: action.text; textFormat: Text.PlainText; elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetBody
                color: FluidTokens.widgetText
            }
            Text {
                id: ws
                anchors.right: parent.right; anchors.rightMargin: FluidTokens.controlRadius
                anchors.verticalCenter: parent.verticalCenter
                text: action.workspace
                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
                color: FluidTokens.widgetMuted
            }
        }
    }
    Column {
        id: rows
        anchors.centerIn: parent
        width: parent.width - root.inset * 2 // scale: inset both sides
        Repeater {
            id: windows
            model: root.entry?.windows ?? []
            MenuRow {
                required property var modelData
                objectName: "dockWindow-" + modelData.id
                text: modelData.title
                workspace: String(modelData.workspaceId)
                current: modelData.focused === true
                onClicked: root.windowChosen(modelData.workspaceId)
            }
        }
        Rectangle {
            visible: !!root.entry?.windows.length && !!root.entry?.app
            width: parent.width; height: 1 // scale: upstream hairline
            color: Design.line
        }
        MenuRow {
            id: launch
            visible: !!root.entry?.app
            objectName: "dockMenuLaunch"
            text: root.entry?.windows.length ? qsTr("New window") : qsTr("Open")
            onClicked: root.launchRequested()
        }
    }
}
