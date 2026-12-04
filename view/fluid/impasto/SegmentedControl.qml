// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   S E G M E N T E D   C O N T R O L
// │   a row of options, one of them current
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: Design roles; out of ConnectivityTabs once the battery card's profiles needed it too
// (components/SegmentedControl.qml, stretched and labelled).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

Rectangle {
    id: root
    // { id, label, icon }; each option's segment is named "tab-" + its id.
    property var options: []
    property string current: ""
    signal selected(string id)
    Layout.fillWidth: true
    implicitHeight: Detail.segment
    radius: 8 // scale: upstream radiusSmall
    color: Design.line
    border.color: Design.line
    border.width: 1
    RowLayout {
        anchors.fill: parent
        anchors.margins: 3 // scale: upstream segment inset
        spacing: 2 // scale: upstream segment gap
        Repeater {
            model: root.options
            Rectangle {
                id: segment
                required property var modelData
                readonly property bool active: modelData.id === root.current
                objectName: "tab-" + modelData.id
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 6 // scale: upstream radiusSmall - 2
                color: active ? FluidTokens.mark : pick.containsMouse ? Design.hover : Qt.alpha(Design.hover, 0)
                Tween on color { scope: segment; ColorAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoTintEasing } }
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.label
                Accessible.selected: active
                Accessible.onPressAction: root.selected(modelData.id)
                Row {
                    anchors.centerIn: parent
                    spacing: 6 // scale: upstream segment glyph gap
                    readonly property color ink: segment.active ? FluidTokens.onMark : pick.containsMouse ? FluidTokens.widgetText : FluidTokens.widgetMuted
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: segment.modelData.icon
                        font.family: FluidTokens.iconFamily; font.pixelSize: 16 // scale: upstream fontSizeLarge
                        color: parent.ink
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: segment.modelData.label
                        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: upstream fontSizeSmall
                        font.weight: segment.active ? Font.DemiBold : Font.Normal
                        color: parent.ink
                    }
                }
                MouseArea {
                    id: pick
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (!segment.active) root.selected(segment.modelData.id)
                }
            }
        }
    }
}
