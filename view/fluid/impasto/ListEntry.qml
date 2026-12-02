// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L I S T   E N T R Y
// │   one network or device · glyph, name, state, its marks
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: the row NetworkDetail and BluetoothDetail each draw, shared; Design roles.

import QtQuick
import QtQuick.Layouts
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

Rectangle {
    id: root
    property string glyph: ""
    property string name: ""
    property string detail: ""
    property bool lit: false  // the active network, a connected device
    // The marks after the name (lock, check, forget).
    default property alias trailing: tail.data
    readonly property bool hovered: pick.containsMouse
    signal clicked(int button)
    width: ListView.view ? ListView.view.width : 0
    height: Detail.entry
    radius: 12 // scale: upstream radiusMedium
    color: lit || pick.containsMouse ? Design.line : Design.hover
    border.color: lit ? Design.accent : Design.line
    border.width: 1
    Tween on color { scope: root; ColorAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoTintEasing } }
    Accessible.role: Accessible.Button
    Accessible.name: name + ", " + detail
    Accessible.onPressAction: clicked(Qt.LeftButton)
    MouseArea {
        id: pick
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => root.clicked(mouse.button)
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10; anchors.rightMargin: 12 // scale: upstream entry inset
        spacing: 10 // scale: upstream entry gap
        Text {
            text: root.glyph
            font.family: FluidTokens.iconFamily; font.pixelSize: 15 // scale: upstream entry glyph
            color: root.lit ? Design.readable(Design.accent, Design.line) : FluidTokens.widgetMuted
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: root.name
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 11 // scale: upstream fontSizeSmall
                font.weight: root.lit ? Font.DemiBold : Font.Normal
                color: root.lit ? Design.readable(Design.accent, Design.line) : FluidTokens.widgetText
            }
            Text {
                objectName: "entryDetail"
                Layout.fillWidth: true
                text: root.detail
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 9 // scale: upstream entry detail
                color: FluidTokens.widgetMuted
            }
        }
        RowLayout { id: tail; spacing: 8 } // scale: upstream entry marks gap
    }
}
