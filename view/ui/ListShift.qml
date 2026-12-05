import QtQuick
import qs.view.cues

// The other rows making room or closing a gap (`displaced:` / `moveDisplaced:` / `move:`): they slide to their new
// place instead of jumping, and settle any half-faded row at full opacity. In the motion language (Z247, carry)
// over the verb duration for about a row's travel, landing with weight; otherwise on the settle role.
Transition {
    id: shift
    readonly property bool carrying: Motion.language === "carry"
    readonly property int ms: carrying ? Motion.verbDuration(40, 0, false, Design.fluid) : Motion.settle  // scale: about a row's travel
    NumberAnimation {
        properties: "x,y"
        duration: shift.ms
        easing.type: shift.carrying ? (Motion.weight ? Motion.expressive : Motion.cutIn) : Motion.roles.settle.easing
        easing.overshoot: 1.05  // scale: Grammar.land's s
    }
    NumberAnimation { property: "opacity"; to: 1; duration: shift.ms }
}
