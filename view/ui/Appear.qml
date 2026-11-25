import QtQuick
import qs.view.cues

// The appear part (POLISH_PLAN P3.3, audit S4): something that comes and goes moves through one shared cue
// instead of a `visible:` flip. It arrives on the room entrance's role (Motion.navigate, its easing) and leaves
// quicker on the opposite curve (Motion.feedback, ease-in), as the island does. Reduced motion or a hidden scope
// settles at once; while it moves it reports `name` to Motion (Cue). Fluid also rises by the navigate role's
// travel. Angular's Cut reveal waits for Astra's look; until then Angular fades only.
//
//     Appear { id: noticeIn; shown: lock.notice !== ""; scope: root; name: "lock.notice" }
//     Text { visible: noticeIn.present; opacity: noticeIn.value; transform: noticeIn.shift; … }
QtObject {
    id: root
    property bool shown: false
    property string name: "appear"
    property Item scope: null
    // The defaults above; a surface with its own pick overrides them (the desktop clock's ~200 ms fold, Z232).
    property int enter: Motion.navigate
    property int exit: Motion.feedback
    property int exitEasing: Motion.cutOut
    // 0 hidden … 1 shown; multiply it into the item's own opacity.
    readonly property real value: cue.value
    // Keep the item visible while it is shown or still leaving.
    readonly property bool present: shown || cue.value > 0
    readonly property real travel: Design.fluid ? (Motion.roles.navigate.travel ?? 6) : 0
    readonly property Translate shift: Translate { y: (1 - root.value) * root.travel }
    readonly property Cue cue: Cue {
        on: root.shown
        name: root.name
        scope: root.scope
        enter: root.enter
        easing: Motion.roles.navigate.easing
        exit: root.exit
        exitEasing: root.exitEasing
    }
}
