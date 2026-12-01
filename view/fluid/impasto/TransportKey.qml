// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   I C O N   B U T T O N                                                  │
// │   square icon action                                                     │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-11-30: support keyboard activation, focus and the shared control states.
// Adapted for ZÆTHERION, 2026-12-01: the label takes the button's font, so a caller can size it.

import QtQuick
import QtQuick.Controls
import qs.view.ui
import qs.view.fluid

AbstractButton {
    id: key
    required property string label
    Accessible.name: label
    implicitWidth: Math.max(Design.minHit, 32)
    implicitHeight: Math.max(Design.minHit, 28)
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true
    font.family: FluidTokens.iconFamily
    font.pixelSize: FluidTokens.widgetMinimum
    background: Rectangle {
        radius: Design.roundSmall
        color: key.down ? Design.line : key.hovered ? Design.hover : "transparent"
        border.width: Design.focused(key) || key.hovered ? 1 : 0
        border.color: FluidTokens.widgetText
    }
    contentItem: Text {
        text: key.text
        color: Design.readable(Design.ink, [Design.islandFill, Design.hover])
        font: key.font
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
