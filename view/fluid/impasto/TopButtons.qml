// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   T O P   B U T T O N S
// │   the controls' top row · session actions
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: PowerDomain's actions; a destructive one arms first (bar/island/controls/TopButtons.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.contract
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Session.js" as Session

RowLayout {
    id: root
    required property PowerDomain power
    property string armed: ""
    signal ran()
    spacing: 4 // scale: upstream TopButtons gap
    Timer { id: disarm; interval: Session.ARM_MS; onTriggered: root.armed = "" }
    function press(entry: var): void {
        if (entry.destructive && root.armed !== entry.id) { root.armed = entry.id; disarm.restart(); return; }
        root.armed = ""; disarm.stop();
        root.power[entry.id]();
        root.ran();
    }
    Repeater {
        model: Session.ACTIONS
        Rectangle {
            id: button
            required property var modelData
            objectName: "topButton-" + modelData.id
            readonly property bool isArmed: root.armed === modelData.id
            Layout.preferredWidth: isArmed ? label.implicitWidth + 34 : 32 // scale: upstream TopButtons widths
            Layout.preferredHeight: 28 // scale: upstream rowHeight
            radius: 8 // scale: upstream radiusSmall
            color: isArmed ? Design.danger : mouse.containsMouse ? Design.hover : "transparent"
            border.color: isArmed ? Design.danger : mouse.containsMouse ? Design.line : "transparent"
            border.width: 1
            Tween on Layout.preferredWidth { scope: button; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
            Accessible.role: Accessible.Button
            Accessible.name: qsTr(modelData.label)
            RowLayout {
                anchors.centerIn: parent
                spacing: 6 // scale: upstream armed label gap
                Text {
                    text: button.modelData.icon
                    font.family: FluidTokens.iconFamily; font.pixelSize: 14 // scale: upstream TopButtons glyph
                    color: button.isArmed ? Design.inkOn(Design.danger)
                         : mouse.containsMouse ? Design.readable(Design.accent, Design.hover) : FluidTokens.widgetText
                }
                Text {
                    id: label
                    visible: button.isArmed
                    text: qsTr(button.modelData.label)
                    font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption; font.weight: Font.DemiBold
                    color: Design.inkOn(Design.danger)
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.press(button.modelData)
            }
        }
    }
}
