// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   B A T T E R Y   R I N G
// │   the charge as a ring, its glyph inside
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: PowerDomain.battery; Design's status hues for the indicator ones (bar/widgets/BatteryWidget.qml, BatteryService).

import QtQuick
import qs.view.ui
import qs.view.cues
import qs.view.fluid

// The outline is the charge level; the exact figure is in the card. No background of its own: whatever hosts the ring
// supplies it. The bar's piece and the card's mark are both this.
RingIndicator {
    id: root
    required property var battery
    property int glyphSize: 13 // scale: capsule × 0.38
    readonly property int percent: Math.round((battery?.level ?? 0) * 100)
    readonly property bool low: !!battery?.available && !battery.charging && !battery.full && percent <= 20 // scale: BatteryService.low
    // BatteryService.levelIcons: empty, the nine partial levels, full.
    readonly property var levelIcons: ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
    readonly property string glyph: !battery?.available ? "󰂑" : battery.charging ? "󰂄" : low ? "󰂃"
        : levelIcons[Math.max(0, Math.min(10, Math.round(percent / 10)))]
    visible: !!battery?.available
    progress: percent / 100
    thickness: 2.5 // scale: upstream ring
    trackColor: FluidTokens.indicatorDim
    // BatteryService.tint: good charging, full or above 35 %, warning to 15 %, bad below.
    fillColor: !battery?.available ? FluidTokens.indicatorDim : battery.charging || battery.full ? Design.success
        : percent <= 15 ? Design.danger : percent <= 35 ? Design.warning : Design.success // scale: BatteryService.tint
    Tween on fillColor { ColorAnimation { duration: Motion.impastoMedium } }
    Mark { text: root.glyph; font.pixelSize: root.glyphSize }
}
