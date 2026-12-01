// Glyph mark for the Impasto faces: every icon is set in Theme.fontMono (impasto, github.com/andreumassanet/impasto).
// Adapted for ZÆTHERION, 2026-12-01: one Text in the Fluid glyph family, centred in its slot.
import QtQuick
import qs.view.fluid

Text {
    anchors.centerIn: parent
    font.family: FluidTokens.iconFamily
    font.pixelSize: FluidTokens.widgetReading
    color: FluidTokens.widgetText
    horizontalAlignment: Text.AlignHCenter
}
