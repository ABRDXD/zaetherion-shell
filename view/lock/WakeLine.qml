import QtQuick
import qs.view.cues

// The Fluid lock's wake (docs/design/lock-deck/README.md, "The wake transition"): one driver over 1.55 s, a window
// per part on the design's one curve, in ms from the key press. Resting retraces it, faster, so the parts leave in the
// reverse order. Reduced motion: every part is at its end at once (a Cue settles when it isn't live).
Timeline {
    id: line
    name: "lock.wake"
    enter: Motion.scaled(1550) // scale: the last part (鍵) ends 1.55 s after the press
    exit: Motion.scaled(900) // scale: resting closes fast
    readonly property real ground: groundTrack.value
    readonly property real scrim: scrimTrack.value
    readonly property real hours: hoursTrack.value
    readonly property real minutes: minutesTrack.value
    readonly property real column: columnTrack.value
    readonly property real fade: fadeTrack.value
    readonly property real lyric: lyricTrack.value
    readonly property real brush: brushTrack.value
    readonly property real rule: ruleTrack.value
    readonly property real strip: stripTrack.value
    readonly property real label: labelTrack.value
    readonly property real power: powerTrack.value
    component Part: Track { bezier: Motion.wakeCurve }
    Part { id: groundTrack; end: 1100 / 1550 } // scale: 0–1.1 s, the ground blurs, dims and grows
    Part { id: scrimTrack; end: 900 / 1550 } // scale: 0–0.9 s
    Part { id: hoursTrack; end: 1000 / 1550 } // scale: 0–1 s, the hours to the corner
    Part { id: minutesTrack; start: 60 / 1550; end: 1060 / 1550 } // scale: 0.06–1.06 s, the minutes beside them
    Part { id: columnTrack; start: 40 / 1550; end: 940 / 1550 } // scale: 0.04–0.94 s, the right column away
    Part { id: fadeTrack; end: 400 / 1550 } // scale: 0–0.4 s, the date line, seconds and foot fade
    Part { id: lyricTrack; end: 700 / 1550 } // scale: 0–0.7 s, the lyric steps down
    Part { id: brushTrack; start: 250 / 1550; end: 1 } // scale: 0.25–1.55 s, 鍵 brushed in
    Part { id: ruleTrack; start: 300 / 1550; end: 1100 / 1550 } // scale: 0.3–1.1 s, the rule draws
    Part { id: stripTrack; start: 620 / 1550; end: 1320 / 1550 } // scale: 0.62–1.32 s, the strip rises out of it
    Part { id: labelTrack; start: 700 / 1550; end: 1300 / 1550 } // scale: 0.7–1.3 s, the name and 合言葉を
    Part { id: powerTrack; start: 850 / 1550; end: 1450 / 1550 } // scale: 0.85–1.45 s, the power keys
}
