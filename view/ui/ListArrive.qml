import QtQuick
import qs.view.cues

// A ListView row arriving (`add:`). In the motion language (Z247, carry) it rises into its place over the verb
// duration for a row's travel and lands with weight (Grammar's OutBack, ~4 % past rest); otherwise it fades up on
// the room entrance's beat, as the appear part did. Reduced motion: the scaled durations are 0.
Transition {
    id: arrive
    readonly property bool carrying: Motion.language === "carry"
    readonly property real rise: 12  // scale: Appear's small rise, open for Astra to retune
    readonly property int ms: carrying ? Motion.verbDuration(rise, 0, false, Design.fluid) : Motion.navigate
    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: arrive.ms; easing.type: arrive.carrying ? Motion.cutIn : Motion.roles.navigate.easing }
    NumberAnimation {
        property: "y"
        from: arrive.ViewTransition.destination.y + (arrive.carrying ? arrive.rise : 0)
        to: arrive.ViewTransition.destination.y
        duration: arrive.carrying ? arrive.ms : 0
        easing.type: Motion.weight ? Motion.expressive : Motion.cutIn
        easing.overshoot: 1.05  // scale: Grammar.land's s, so a row lands as the parts do
    }
}
