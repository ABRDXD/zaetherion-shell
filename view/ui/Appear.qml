import QtQuick
import qs.view.cues

// The appear part (POLISH_PLAN P3.3, audit S4; Z247): something that comes and goes moves through one shared cue
// instead of a `visible:` flip. In the motion language (Motion.language, carry) it arrives from `fromX`, `fromY` (−1..1,
// default below: it rises into place) over `distance` px, on the house angle in Angular and a spring in Fluid, landing a
// little past rest with weight, over a duration from that distance; it leaves quicker the way it came. With no
// language ("") it is the fade it was: the room entrance's role in, Motion.feedback out, Fluid rising its travel.
// Reduced motion or a hidden scope settles at once; while it moves it reports `name` to Motion (Cue).
//
//     Appear { id: noticeIn; shown: lock.notice !== ""; scope: root; name: "lock.notice" }
//     Text { visible: noticeIn.present; opacity: noticeIn.value; transform: noticeIn.shift; … }
QtObject {
    id: root
    property bool shown: false
    property string name: "appear"
    property Item scope: null
    property real fromX: 0
    property real fromY: 1
    property real distance: 12  // scale: a small thing's rise, open for Astra to retune
    readonly property bool speaking: Motion.language === "carry"
    readonly property bool heavy: speaking && Motion.weight
    // The defaults above; a surface with its own pick overrides them (the desktop clock's ~200 ms fold, Z232).
    property int enter: speaking ? Motion.verbDuration(distance, 0, false, Design.fluid) : Motion.navigate
    property int exit: speaking ? Motion.verbDuration(distance, 0, true, Design.fluid) : Motion.feedback
    property int exitEasing: Motion.cutOut
    readonly property real eased: !speaking ? cue.value
        : cue.on ? Motion.ease(Design.fluid, false, cue.value, heavy) : 1 - Motion.ease(Design.fluid, true, 1 - cue.value, false)
    readonly property var pose: speaking ? Motion.arrivePose(Design.fluid, eased, fromX, fromY, distance, heavy) : null
    // 0 hidden … 1 shown; multiply it into the item's own opacity.
    readonly property real value: speaking ? pose.opacity : cue.value
    // Keep the item visible while it is shown or still leaving.
    readonly property bool present: shown || cue.value > 0
    readonly property real travel: Design.fluid ? (Motion.roles.navigate.travel ?? 6) : 0
    readonly property Translate shift: Translate {
        x: root.speaking ? root.pose.dx : 0
        y: root.speaking ? root.pose.dy : (1 - root.value) * root.travel
    }
    // New content in a place that stays shown (a week, a message): it arrives again from (fromX, fromY).
    function replay() { cue.replay(); }
    readonly property Cue cue: Cue {
        on: root.shown
        name: root.name
        scope: root.scope
        enter: root.enter
        easing: root.speaking ? Motion.linear : Motion.roles.navigate.easing
        exit: root.exit
        exitEasing: root.speaking ? Motion.linear : root.exitEasing
    }
}
