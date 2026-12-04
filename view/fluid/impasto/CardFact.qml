// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C A R D   F A C T
// │   a reading on a card · a wattage, a count, a place
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: FluidTokens roles (components/CardFact.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.fluid
import "Detail.js" as Detail

// A reading that is not a share: a wattage, a count, a place. Tabular, so digits do not shift as it changes.
RowLayout {
    id: root
    property string name: ""
    property string value: ""
    property color valueColor: FluidTokens.widgetText
    Layout.fillWidth: true
    Layout.preferredHeight: Detail.cardRow
    spacing: 10 // scale: upstream row gap
    Text {
        Layout.fillWidth: true
        text: root.name
        elide: Text.ElideRight
        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
        color: FluidTokens.widgetMuted
    }
    Text {
        Layout.maximumWidth: 260 // scale: upstream value width
        text: root.value
        elide: Text.ElideLeft
        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
        font.features: { "tnum": 1 } // scale: tabular figures, as Theme.fontMono
        color: root.valueColor
    }
}
