pragma Singleton
import QtQuick
import Quickshell
import qs.view.cues

// UI sound moments (DAILY_DRIVER §11 Q9): controls name the moment, the view's entry routes it to
// the core (`sfx.play`), and the core's one D19 gate decides and plays the host's own sound.
// Nothing here plays audio or knows the host.
Singleton {
    // ui.click, ui.key, ui.switch, ui.error, or the orbit's orbit.out, orbit.land and orbit.hover.
    signal cue(string name)
    function play(name: string) { cue(name); }
    // Cuts a long cue short (only hold.charge, a hold released early); the core ends the player.
    signal stopped(string name)
    function stop(name: string) { stopped(name); }
    // The motion language's sound (Z247, Motion.sound): a landing heavy enough to feel (a jolt of 3 px or more) and
    // a clock digit's roll, through the same gate as every UI cue.
    property Connections motion: Connections {
        target: Motion
        function onSounded(kind, strength) {
            if (kind === "tick" || strength >= 3) Feedback.play("motion." + kind);  // scale: a jolt you can feel
        }
    }
}
