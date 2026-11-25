import QtQuick
import qs.view.cues

// The other rows making room or closing a gap (`displaced:` / `moveDisplaced:` / `move:`): they slide to their new
// place on the settle role instead of jumping, and settle any half-faded row at full opacity.
Transition {
    NumberAnimation { properties: "x,y"; duration: Motion.settle; easing.type: Motion.roles.settle.easing }
    NumberAnimation { property: "opacity"; to: 1; duration: Motion.settle }
}
