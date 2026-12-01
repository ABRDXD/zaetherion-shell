// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D E T A I L   H E A D I N G
// │   a page's title · back, title, detail
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: Design roles (bar/island/DetailHeading.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.fluid
import "Detail.js" as Detail

RowLayout {
    id: root
    property string title: ""
    property string detail: ""
    signal back()
    Layout.fillWidth: true
    Layout.preferredHeight: Detail.header
    spacing: 10 // scale: upstream DetailHeading gap
    TransportKey { objectName: "detailBack"; label: qsTr("Back"); text: "󰅁"; font.pixelSize: 14; onClicked: root.back() } // scale: upstream back glyph
    ColumnLayout {
        spacing: 1
        Text {
            text: root.title
            font.family: FluidTokens.sans; font.pixelSize: 14; font.weight: Font.DemiBold // scale: upstream fontSizeMedium
            color: FluidTokens.widgetText
        }
        Text {
            visible: text !== ""
            text: root.detail
            font.family: FluidTokens.sans; font.pixelSize: 10 // scale: upstream fontSizeLabel
            color: FluidTokens.widgetMuted
        }
    }
    Item { Layout.fillWidth: true }
}
