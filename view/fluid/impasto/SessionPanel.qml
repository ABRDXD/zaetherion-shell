// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   S E S S I O N   P A N E L                                              │
// │   session menu · lock, suspend, log out, reboot, shut down               │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: Design roles; the action goes back to the old island's runSession (which closes
// the card first, plays the click and runs it), so `chosen` replaces SessionService.run. Escape closes.

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Session.js" as Session

// The same actions and two-press guard as the controls' top row, in a larger, keyboard-first layout: arrows move,
// Enter commits, and the pointer drives the same selection.
FocusScope {
    id: root
    signal closed()
    signal chosen(string action)
    property int selected: 0
    property string armed: ""
    readonly property var actions: Session.ACTIONS
    // Focus on open, or the arrows go to whatever had the keyboard before.
    Component.onCompleted: root.forceActiveFocus()
    Timer { id: disarm; interval: Session.ARM_MS; onTriggered: root.armed = "" }

    function move(delta: int): void {
        selected = (selected + delta + actions.length) % actions.length;
        // The confirmation is for that button, not for wherever the cursor ends up next.
        armed = "";
    }
    function activate(action: var): void {
        if (!action) return;
        if (!action.destructive || armed === action.id) {
            armed = "";
            disarm.stop();
            chosen(action.id);
            return;
        }
        armed = action.id;
        disarm.restart();
    }
    Keys.onLeftPressed: move(-1)
    Keys.onRightPressed: move(1)
    Keys.onTabPressed: move(1)
    Keys.onBacktabPressed: move(-1)
    Keys.onReturnPressed: activate(actions[selected])
    Keys.onEnterPressed: activate(actions[selected])
    Keys.onEscapePressed: closed()
    // 1 to 5 pick an action at once (a destructive one still asks).
    Keys.onPressed: event => {
        if (event.key >= Qt.Key_1 && event.key < Qt.Key_1 + actions.length) {
            selected = event.key - Qt.Key_1;
            activate(actions[selected]);
            event.accepted = true;
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 12 // scale: upstream SessionPanel gap
        Repeater {
            model: root.actions
            // The confirmation shows on the tile itself: red, reading "Confirm".
            Rectangle {
                id: tile
                required property var modelData
                required property int index
                readonly property bool isSelected: root.selected === index
                readonly property bool isArmed: root.armed === modelData.id
                objectName: "session-" + modelData.id
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: FluidTokens.imageRadius
                color: isArmed ? Design.danger : isSelected ? Design.line : Design.hover
                border.color: isArmed ? Design.danger : isSelected ? Design.accent : Design.line
                border.width: isSelected || isArmed ? 2 : 1
                Tween on color { scope: tile; ColorAnimation { duration: Motion.impastoFast } }
                Tween on border.color { scope: tile; ColorAnimation { duration: Motion.impastoFast } }
                Accessible.role: Accessible.Button
                Accessible.name: qsTr(modelData.label)
                Accessible.onPressAction: root.activate(modelData)
                Column {
                    anchors.centerIn: parent
                    spacing: 10 // scale: upstream icon to label
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tile.modelData.icon
                        font.family: FluidTokens.iconFamily; font.pixelSize: 30 // scale: upstream session glyph
                        color: tile.isArmed ? Design.inkOn(Design.danger)
                             : tile.isSelected ? Design.readable(Design.accent, Design.line) : FluidTokens.widgetText
                    }
                    Text {
                        objectName: "sessionLabel"
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tile.isArmed ? qsTr("Confirm") : qsTr(tile.modelData.label)
                        font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
                        font.weight: tile.isSelected ? Font.DemiBold : Font.Normal
                        color: tile.isArmed ? Design.inkOn(Design.danger) : FluidTokens.widgetMuted
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: root.selected = tile.index
                    onClicked: { root.selected = tile.index; root.activate(tile.modelData); }
                }
            }
        }
    }
}
