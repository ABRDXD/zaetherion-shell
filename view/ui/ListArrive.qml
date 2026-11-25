import QtQuick
import qs.view.cues

// A ListView row arriving (`add:`): it fades up on the room entrance's beat, as the appear part does.
// Reduced motion: the scaled duration is 0.
Transition {
    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Motion.navigate; easing.type: Motion.roles.navigate.easing }
}
