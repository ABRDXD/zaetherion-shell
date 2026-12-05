// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   S P E C T R U M   B A R S                                              │
// │   sound bars rising from one edge of a box                               │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: desktop/SpectrumBars.qml and spectrum.frag's default look (rounded, fade,
// lows at the corners) drawn with one Rectangle a bar instead of the shader (shaders live in view/strata), bottom
// edge only, fed by MediaDomain.spectrum.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.fluid
import "Spectrum.js" as Spectrum

// Bars rising from the bottom of this box, as many as fit, centred. They step
// with the analyser's frames rather than gliding between them, as upstream's do.
Item {
    id: root
    required property var bins
    required property color tint
    // Theme.spectrumBar, spectrumGap, spectrumFloor, spectrumBase, spectrumTip.
    property real barWidth: 10
    property real gap: 6
    property real floorLength: 3
    property real base: 0.95
    property real tip: 0.25
    readonly property real pitch: barWidth + gap
    readonly property int count: Math.max(0, Math.floor(width / pitch))
    readonly property real lead: (width - count * pitch) / 2
    Repeater {
        model: root.count
        Rectangle {
            required property int index
            readonly property real level: Spectrum.at(root.bins, Spectrum.corners((index + 0.5) / root.count))
            readonly property real reach: Math.min(root.height, Math.max(root.floorLength, root.height * Math.pow(Math.max(0, level), Spectrum.curve)))
            x: root.lead + index * root.pitch + root.gap / 2
            y: root.height - reach
            width: root.barWidth
            height: reach
            radius: Math.min(width, height) / 2
            // Solid at the edge, fading towards the tip ("fade" fill).
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(root.tint, root.tip) }
                GradientStop { position: 1; color: Qt.alpha(root.tint, root.base) }
            }
        }
    }
}
