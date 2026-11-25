import QtQuick
import qs.view.cues

// A ListView row leaving (`remove:`): quicker than it came, on the opposite curve, as the appear part leaves.
Transition {
    NumberAnimation { property: "opacity"; to: 0; duration: Motion.feedback; easing.type: Motion.cutOut }
}
