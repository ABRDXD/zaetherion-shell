import QtQuick
import qs.view.cues

// A ListView row leaving (`remove:`): quicker than it came, on the opposite curve, as the appear part leaves
// (Z247, carry: the verb duration for leaving).
Transition {
    id: leave
    readonly property bool carrying: Motion.language === "carry"
    NumberAnimation {
        property: "opacity"; to: 0
        duration: leave.carrying ? Motion.verbDuration(12, 0, true, Design.fluid) : Motion.feedback  // scale: Appear's rise
        easing.type: Motion.cutOut
    }
}
