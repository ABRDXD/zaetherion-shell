// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D O C K   M E N U                                                      │
// │   one application's windows · and what can be done to it                 │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04 (Z250): Impasto's DockMenu line by line on Fluid's tokens; the rows' actions
// come from Shelf.actions and go up to the dock, which knows the host.

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.cues
import qs.view.fluid
import qs.view.ui
import "Shelf.js" as Shelf

// The app's windows by title, the focused one marked and each one's workspace, then the app's own actions.
//
// Drawn inside the dock's surface, not a new one: same-layer surfaces stack in creation order, so one created on
// demand would cover the dock and take its clicks. While it is open the dock takes the whole screen, so a click
// outside closes it. No keyboard focus, so no Escape: right-click, click outside, or choose an item.
//
// Fixed width: fitting the content would make the rows' width and the plate's depend on each other, and window
// titles need eliding anyway.
Item {
    id: root
    required property var item
    required property var m
    signal windowChosen(var window)
    signal actionChosen(string action)

    readonly property var actions: Shelf.actions(item)

    objectName: "dockMenu"
    implicitWidth: m.menuWidth
    implicitHeight: column.implicitHeight + 2 * m.menuPadding
    width: implicitWidth
    height: implicitHeight

    // The dock's ground.
    Rectangle {
        anchors.fill: parent
        radius: 12 // scale: Theme.radiusMedium
        color: Design.islandFill
        border.color: Design.line
        border.width: 1
        TapHandler {}  // presses on the plate's padding stay off the dock's outside-click
    }

    component Row: Rectangle {
        id: row
        property bool hot: mouse.containsMouse
        signal chosen()
        Layout.fillWidth: true
        Layout.preferredHeight: root.m.menuRow
        radius: FluidTokens.controlRadius
        color: hot ? Design.hover : Qt.alpha(Design.hover, 0)
        Tween on color { scope: root; ColorAnimation { duration: Motion.impastoFast } }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: row.chosen()
        }
    }

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: root.m.menuPadding
        spacing: 0

        // ── WINDOWS ─────────────────────────────────────────────────────────
        Repeater {
            model: root.item.windows
            Row {
                id: window
                required property var modelData
                objectName: "dockWindow-" + modelData.id
                Accessible.role: Accessible.MenuItem
                Accessible.name: modelData.title + ", workspace " + modelData.workspaceId
                onChosen: root.windowChosen(modelData)
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8 // scale: Impasto's row inset
                    anchors.rightMargin: 8 // scale: Impasto's row inset
                    spacing: 8 // scale: Impasto's row spacing
                    // Marks the focused window; the host's order carries no meaning.
                    Rectangle {
                        Layout.preferredWidth: root.m.dot
                        Layout.preferredHeight: root.m.dot
                        Layout.alignment: Qt.AlignVCenter
                        radius: width / 2
                        color: FluidTokens.dockDot
                        opacity: window.modelData.front ? 1 : 0
                    }
                    Text {
                        Layout.fillWidth: true
                        text: window.modelData.title
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.family: FluidTokens.sans
                        font.pixelSize: FluidTokens.widgetCaption
                        color: FluidTokens.widgetText
                    }
                    // The window's workspace, since choosing it also switches workspace.
                    Text {
                        Layout.alignment: Qt.AlignVCenter
                        text: window.modelData.workspaceId
                        font.family: FluidTokens.iconFamily
                        font.pixelSize: 10 // scale: Theme.fontSizeLabel
                        color: FluidTokens.widgetMuted
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            Layout.topMargin: 5 // scale: Impasto's divider room
            Layout.bottomMargin: 5 // scale: Impasto's divider room
            visible: root.item.running && root.actions.length > 0
            color: Design.line
        }

        // ── APPLICATION ─────────────────────────────────────────────────────
        Repeater {
            model: root.actions
            Row {
                id: action
                required property var modelData
                objectName: "dockMenu-" + modelData.id
                Accessible.role: Accessible.MenuItem
                Accessible.name: modelData.label
                onChosen: root.actionChosen(modelData.id)
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    // Aligned with the window titles, not the dots.
                    anchors.leftMargin: 16 + root.m.dot // scale: the title column past the dot
                    text: action.modelData.label
                    font.family: FluidTokens.sans
                    font.pixelSize: FluidTokens.widgetCaption
                    // Closing can't be undone, so it turns red on hover instead of asking.
                    color: action.modelData.warn && action.hot ? Design.readable(Design.danger, Design.islandFill) : FluidTokens.widgetText
                }
            }
        }
    }
}
