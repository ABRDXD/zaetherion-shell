import QtQuick
import qs.view.ui

Text {
    property bool technical: false
    font.family: technical ? Design.mono : FluidTokens.sans
    font.pixelSize: FluidTokens.body
    color: FluidTokens.ink
    // Tabular figures: readings that update keep their width (audit G5; Inter's digits differ by up to 45%).
    font.features: ({ "tnum": 1 })
    renderType: Text.QtRendering
}
