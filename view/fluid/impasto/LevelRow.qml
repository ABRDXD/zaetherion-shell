// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L E V E L   R O W
// │   a named level · mark, name, slider
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: Design roles (bar/island/LevelRow.qml).

import QtQuick
import qs.view.ui
import qs.view.fluid
import "Detail.js" as Detail

Item {
    id: root
    property string glyph: ""
    property string name: ""
    property int value: 0
    property bool dimmed: false
    property bool available: true
    signal moved(int value)
    signal markClicked()
    width: parent ? parent.width : 0
    height: Detail.row
    Text {
        id: mark
        width: 20; height: 20 // scale: upstream LevelRow mark
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        opacity: root.dimmed ? 0.45 : 1 // scale: upstream muted dim
        text: root.glyph !== "" ? root.glyph : "󰝚"
        font.family: FluidTokens.iconFamily; font.pixelSize: 14 // scale: upstream fontSizeMedium
        color: FluidTokens.widgetText
        MouseArea {
            anchors.fill: parent; anchors.margins: -6 // scale: upstream hit slop
            cursorShape: Qt.PointingHandCursor
            onClicked: root.markClicked()
        }
    }
    Text {
        anchors.left: mark.right; anchors.leftMargin: 10 // scale: upstream LevelRow gap
        anchors.verticalCenter: parent.verticalCenter
        width: Detail.label - mark.width - 10
        elide: Text.ElideRight
        text: root.name
        font.family: FluidTokens.sans; font.pixelSize: 12 // scale: upstream fontSizeRegular - 1
        color: root.dimmed ? FluidTokens.widgetMuted : FluidTokens.widgetText
    }
    SliderRow {
        x: Detail.label + 8 // scale: upstream bar start
        width: parent.width - x
        height: Detail.row - 4 // scale: upstream bar height
        anchors.verticalCenter: parent.verticalCenter
        label: root.name
        value: root.value
        dimmed: root.dimmed
        available: root.available
        onMoved: value => root.moved(value)
    }
}
