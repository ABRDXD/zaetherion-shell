// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   Q U I C K   T I L E
// │   a toggle · glyph disc, label and state
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: Design roles; no chevron until the detail panels are ported (components/QuickTile.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.ui
import qs.view.cues
import qs.view.fluid

Rectangle {
    id: root
    property string icon: ""
    property string label: ""
    property string detail: ""
    property bool active: false
    property bool available: true
    signal toggled()
    radius: 12 // scale: upstream radiusMedium
    opacity: available ? 1 : 0.45 // scale: upstream unavailable dim
    color: mouse.containsMouse ? Design.line : Design.hover
    border.color: active ? Design.accent : Design.line
    border.width: 1
    Tween on color { scope: root; ColorAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoTintEasing } }
    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checked: active
    Accessible.onToggleAction: if (available) toggled()
    RowLayout {
        anchors.fill: parent
        anchors.margins: 12 // scale: upstream QuickTile inset
        spacing: 11 // scale: upstream QuickTile gap
        Rectangle {
            Layout.preferredWidth: 34; Layout.preferredHeight: 34 // scale: upstream QuickTile disc
            Layout.alignment: Qt.AlignVCenter
            radius: width / 2
            color: root.active ? Design.accent : Design.line
            Text {
                anchors.centerIn: parent
                text: root.icon
                font.family: FluidTokens.iconFamily; font.pixelSize: 16 // scale: upstream QuickTile glyph
                color: root.active ? Design.onAccent : FluidTokens.widgetMuted
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 1
            Text {
                Layout.fillWidth: true
                text: root.label
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption; font.weight: Font.DemiBold
                color: FluidTokens.widgetText
            }
            Text {
                objectName: "tileDetail"
                Layout.fillWidth: true
                text: root.detail
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 10 // scale: upstream fontSizeLabel
                color: root.active ? Design.readable(Design.accent, Design.hover) : FluidTokens.widgetMuted
            }
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.available
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
