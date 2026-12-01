// impasto · github.com/andreumassanet/impasto · components/Spectrum.qml
// Adapted for ZÆTHERION, 2026-12-01: values passed in (the island's eight, Spectrum.js) instead of read from
// CavaService; the 70 ms follow goes through a Tween.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.cues
import qs.view.fluid
import "Spectrum.js" as Spectrum

// Bars grow from the centre line, like a waveform, with a small floor at
// silence so the row never disappears.
Row {
    id: root
    property var values: []
    // False flattens the bars to their floor.
    property bool active: true
    property color barColor: FluidTokens.indicator
    property real barWidth: 2
    property real minimum: 2
    property int barCount: 8
    height: 14
    spacing: 2 // scale: Spectrum.barSpacing
    Repeater {
        model: root.barCount
        Rectangle {
            required property int index
            readonly property real value: root.values[index] ?? 0
            anchors.verticalCenter: parent.verticalCenter
            width: root.barWidth
            height: root.active ? Math.max(root.minimum, root.height * Math.pow(Math.max(0, value), Spectrum.curve)) : root.minimum
            radius: width / 2
            color: root.barColor
            // Short enough to follow the beat, long enough to hide a dropped frame.
            Tween on height { NumberAnimation { duration: Motion.impastoBeat; easing.type: Easing.OutQuad } } // scale: upstream's beat easing
        }
    }
}
