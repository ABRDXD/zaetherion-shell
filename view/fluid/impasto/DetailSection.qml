// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D E T A I L   S E C T I O N
// │   a titled list of rows
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: Design roles (bar/island/DetailSection.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.fluid
import "Detail.js" as Detail

ColumnLayout {
    id: root
    property string title: ""
    default property alias rows: list.data
    Layout.fillWidth: true
    spacing: 0
    Text {
        Layout.preferredHeight: Detail.title
        verticalAlignment: Text.AlignVCenter
        text: root.title
        font.family: FluidTokens.sans; font.pixelSize: 10; font.weight: Font.DemiBold // scale: upstream fontSizeLabel
        font.capitalization: Font.AllUppercase
        color: FluidTokens.widgetMuted
    }
    Column {
        id: list
        Layout.fillWidth: true
        spacing: Detail.rowGap
    }
}
