// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C A R D   H E A D I N G
// │   small capitals over a group of a card's rows
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: FluidTokens roles (components/CardHeading.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.fluid
import "Detail.js" as Detail

// Small capitals over a group of rows, sat on the row's baseline so the gap above it reads as the break between groups.
Text {
    Layout.fillWidth: true
    Layout.preferredHeight: Detail.cardRow
    verticalAlignment: Text.AlignBottom
    font.family: FluidTokens.sans; font.pixelSize: 10; font.weight: Font.DemiBold // scale: Theme.fontSizeLabel
    font.letterSpacing: 0.8 // scale: upstream small capitals
    font.capitalization: Font.AllUppercase
    color: FluidTokens.widgetMuted
}
