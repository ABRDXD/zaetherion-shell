// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C A R D   L I M I T
// │   a share of something on a card · a cell's health
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: FluidTokens roles; a note only, no reset clock, since nothing here renews (components/CardLimit.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.fluid
import "Detail.js" as Detail

// A share of something: a name, a bar, the percentage and a word after it. An unknown share is a dash and an empty
// bar, never 0 %.
RowLayout {
    id: root
    property string name: ""
    property real fraction: 0
    property bool known: true
    property string note: ""
    property color tint: FluidTokens.indicator
    Layout.fillWidth: true
    Layout.preferredHeight: Detail.cardRow
    spacing: 10 // scale: upstream row gap
    Text {
        Layout.preferredWidth: Detail.cardLabel
        text: root.name
        elide: Text.ElideRight
        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
        color: FluidTokens.widgetText
    }
    UsageBar {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 40; implicitHeight: 6 // scale: upstream bar
        progress: root.known ? root.fraction : 0
        fillColor: root.tint
    }
    Text {
        Layout.preferredWidth: 36 // scale: upstream figure width
        horizontalAlignment: Text.AlignRight
        text: root.known ? Math.round(root.fraction * 100) + "%" : "—"
        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
        font.features: { "tnum": 1 } // scale: tabular figures, as Theme.fontMono
        color: FluidTokens.widgetText
    }
    Text {
        Layout.preferredWidth: 66 // scale: upstream note width
        horizontalAlignment: Text.AlignRight
        text: root.note
        elide: Text.ElideRight
        font.family: FluidTokens.sans; font.pixelSize: 10 // scale: Theme.fontSizeLabel
        color: FluidTokens.widgetMuted
    }
}
