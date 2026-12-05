pragma Singleton
import QtQuick
import Quickshell
import "Grammar.js" as Grammar

// Motion tokens, liveness and the activity count for every cue (docs/CUES.md §5, §8, §15).
// Each role has a duration, an easing and an overshoot. The host's profile (the adapter's
// `motion` domain, bound by Overlay) overrides FART's defaults role by role.
Singleton {
    id: root
    // Bound by Overlay from the FART preference; cues never read view state themselves.
    // Impasto Theme.qml's Smooth preset. The compositor profile is independent.
    readonly property int impastoMorph: scaled(380)
    readonly property int impastoMedium: scaled(200)
    readonly property int impastoFast: scaled(140)
    readonly property int impastoRestFade: scaled(110)
    // The island waveform and level ring follow the analyser this fast (components/Spectrum.qml, ChipFace sweep).
    readonly property int impastoBeat: scaled(70)
    readonly property int impastoSweep: scaled(90)
    readonly property int impastoEasing: Easing.OutCubic
    // LauncherPanel's row tint: a bare ColorAnimation over durationFast, so Qt's default Linear curve.
    readonly property int impastoTintEasing: Easing.Linear
    property bool reduced: false
    // Idle loops (Idle.qml) run only while this is on; Shell binds it to the ambient preference.
    property bool ambient: true
    // Overdrive (M8+): the mode where everything animates. Off, nothing moves at rest: no idle loops, no
    // breathing dot, no playing-state motion. The user cut idle motion on 8 November 2026 (its cost:
    // docs/ORBIT.md §6); it comes back only here. Overlay binds it to the core's lease (effective "active"),
    // so a suspended or released lease is Silent.
    property bool overdrive: false
    // The engine (docs/OVERDRIVE.md §3): 0 in Silent, 1 in Overdrive. It spins up on ignition and winds down on
    // release, so Overdrive's motion slows to rest instead of snapping; every loop's speed and every effect's
    // strength scale with it. Strata and idle loops exist while it is engaged; at 0 they are destroyed.
    // Reduced motion snaps it to 0 and keeps it there.
    property real drive: 0
    readonly property bool driving: overdrive && !reduced
    readonly property bool engaged: driving || drive > 0
    readonly property int spinUp: scaled(900)
    readonly property int spinDown: scaled(1600)
    // Whether any FART surface is on screen (Overlay binds the panel's). Unseen, the engine snaps instead of
    // spinning, since a finite cue never runs while nobody can see it (CUES rule 3).
    property bool seen: true
    onDrivingChanged: root.retargetDrive()
    onSeenChanged: if (!seen) root.settleDrive()
    function retargetDrive() {
        const to = root.driving ? 1 : 0;
        driveRun.stop();
        const ms = Math.round((root.driving ? root.spinUp : root.spinDown) * Math.abs(to - root.drive));
        if (ms <= 0 || root.reduced || !root.seen) {
            root.drive = to;
            return;
        }
        driveRun.from = root.drive;
        driveRun.to = to;
        driveRun.duration = ms;
        driveRun.easing.type = root.driving ? Easing.OutCubic : Easing.InOutSine;
        driveRun.start();
    }
    // Jump to the target now (tests; reduced motion does it by itself).
    function settleDrive() {
        driveRun.stop();
        root.drive = root.driving ? 1 : 0;
    }
    property NumberAnimation driveRun: NumberAnimation {
        target: root
        property: "drive"
        onRunningChanged: running ? root.begin("overdrive.drive") : root.end("overdrive.drive")
    }
    // The idle clock, shared by every running IdleLoop and stopped when none runs. In Overdrive it ticks every
    // frame (idleInterval 0; FART goes all the way, docs/OVERDRIVE.md records the cost); a fixed interval
    // (FART_IDLE_MS in the measurement harness) runs a timer instead, for a cost-versus-rate sweep.
    property int idleLoops: 0
    property real idleNow: 0
    property int idleInterval: 0
    property Timer idleClock: Timer {
        interval: Math.max(1, root.idleInterval)
        repeat: true
        running: root.idleLoops > 0 && root.idleInterval > 0
        onTriggered: root.idleNow = Date.now()
    }
    property FrameAnimation idleFrames: FrameAnimation {
        running: root.idleLoops > 0 && root.idleInterval <= 0
        onTriggered: root.idleNow = Date.now()
    }
    // The fixture harness slows every token so frame jitter stays small next to a cue (§10).
    property real timeScale: 1
    // The host's roles, as plain data. A missing role or field keeps the default.
    property var profile: ({})
    // FART's own values, which the fixture uses. Durations in ms; distances in px.
    readonly property var defaults: ({
        // Button fill, creature eye.
        feedback: { duration: 100, easing: Easing.Linear },
        // Room entrance: content travels `travel` along `axis` and fades in from `fromOpacity`.
        navigate: { duration: 140, easing: Easing.OutCubic, travel: 6, axis: "x", fromOpacity: 0.7 },
        // Calendar month.
        swap: { duration: 180, easing: Easing.OutCubic },
        // The orbit camera (docs/ORBIT.md §4): a room switch zooms out to the orbit, crosses it and dives
        // into the next room; opening and closing the orbit is one zoom.
        transfer: { duration: 1000, easing: Easing.Linear },
        zoom: { duration: 440, easing: Easing.Linear },
        // Portrait parallax, calendar day radius.
        settle: { duration: 180, easing: Easing.OutCubic },
        // Calendar day colour.
        tint: { duration: 140, easing: Easing.Linear },
        // Calendar day scale.
        emphasis: { duration: 220, easing: Easing.OutBack, overshoot: 0.55 },
        // Panel open: one linear driver over `duration`, with an eased window per part.
        unfold: { duration: 240,
            body: { start: 0, end: 1, easing: Easing.OutCubic, rise: 0, scale: 1 },
            header: { start: 0, end: 1, easing: Easing.OutCubic, rise: 0 },
            room: { start: 0, end: 1, easing: Easing.OutCubic, rise: 0 } },
        // Panel close: the unfold retraced over `duration`.
        fold: { duration: 140 },
        // Named roles for motion that recurs (POLISH_PLAN P2.1, audit S7), at the values the files used before.
        // A figure rolling to its next value (RollingDigits).
        readout: { duration: 340, easing: Easing.OutCubic },
        // The lock's lyrics scrolling to the next line.
        lyric: { duration: 650, easing: Easing.OutCubic },
        // A whole surface cutting in, and out again (the lock's face).
        arrival: { duration: 420, easing: Easing.OutQuart },
        leave: { duration: 260, easing: Easing.InCubic },
        // A press-and-hold gesture's length (the lock's power hold). A timing, not motion: read unscaled.
        hold: { duration: 1000, easing: Easing.Linear },
        // The launcher's orbit drawing in on open; `reveal`: its flare, headline and scenery arriving.
        draw: { duration: 720, easing: Easing.OutCubic, reveal: 680 },
        // A stretched shape springing back, or settling after a commit (Rubber: the island's pull, the launcher's fold).
        // `ratio`: the damping ratio of the spring a released drag rides (springStep), tuned so a still release
        // settles in about `duration` with OutBack's small overshoot; a flick carries its speed in (P3, G4).
        spring: { duration: 260, easing: Easing.OutBack, ratio: 0.6 },
        // Fluid's retargetable motion (P3.2, audit G4): a spring keeps its speed when its target moves mid-flight,
        // where a curve restarts at its own speed and snaps. Fitted offscreen to the island's old curve (emphasis,
        // OutBack 0.55 over 220 ms on a 300 px move): the same ~1% overshoot, settled within a frame of it.
        flow: { spring: 12, damping: 0.6, epsilon: 0.25 },
        // A room switch made from the keyboard (Z233): no flight through the orbit, the next room slides in along
        // the index from the side it lies on, on the room entrance's beat. Frequent keyboard actions stay brief
        // (Apple's HIG motion; Freiberg, Kowalski, Taylor in docs/UI_CRAFT.md).
        step: { duration: 140, easing: Easing.OutCubic, travel: 24 },
        // A chosen menu row's flash before its menu acts and folds (P3.4, audit S5). 0 today: menus act at once,
        // as before. Astra's value.
        choose: { duration: 0, easing: Easing.OutCubic }
    })
    readonly property var roles: {
        const result = {};
        for (const name in defaults)
            result[name] = Object.assign({ overshoot: 1.70158 }, defaults[name], profile?.[name] ?? {});
        return result;
    }
    function scaled(ms) { return root.reduced ? 0 : Math.round(ms * root.timeScale); }
    // Angular Cut. Travel is the moving edge's distance in logical pixels.
    readonly property int cutIn: Easing.OutQuart
    readonly property int cutOut: Easing.InCubic
    function cutDuration(travel: real, sizeChange: real, departing: bool): int {
        const distance = Math.abs(travel) + 240 * Math.abs(sizeChange);
        const arrival = Math.max(200, Math.min(460, 160 + 12 * Math.sqrt(distance)));
        return scaled(arrival * (departing ? 0.72 : 1));
    }
    // Fluid's timing (POLISH_PLAN P3.2, audit S3/G4), beside cutDuration: how long a Fluid surface takes to arrive or
    // leave, from how far it travels (px) and how much its size changes (0–1). Astra's rule goes here. Until then
    // each surface keeps today's value, named by `kind`, read from the same roles as before (a host profile still
    // applies): "panel" and "pane" unfold/fold, "notice" navigate/feedback, "morph" the island-grown panel's 560/320.
    function flowDuration(travel: real, sizeChange: real, departing: bool, kind: string): int {
        if (kind === "morph")
            return scaled(departing ? 320 : 560);
        if (kind === "notice")
            return departing ? feedback : navigate;
        return departing ? fold : unfold;
    }
    // The motion language (Z247, docs/MOTION_LANGUAGE.md, view/cues/Grammar.js): one grammar every surface speaks.
    // The owner picked carry with all its traits (1 Dec 2026: "YES. ALL OF IT"). "cut" and "turn" stay for the studies;
    // "" is the shell before Z247 (replacements swap, arrivals fade), kept so they can set today beside each.
    property string language: "carry"
    // Carry's traits (the owner found carry alone "lacks some things", then wanted weight; the study shows each).
    // follow: a card's parts leave and arrive in reading order, a step apart. edge: a hairline in `edgeColor` rides
    // the push's leading edge. weight: the old recedes and dims, the new lands a little past its rest and settles.
    property bool follow: true
    property bool edge: true
    property bool weight: true
    property color edgeColor: "white"
    // impact: what lands or is pushed jolts the desk around it (owner, 1 Dec: "feel as if they are physically there,
    // and have effects on the rest of the desktop"). A jolt starts at a point (screen px), with a strength in px at
    // that point and a direction; every Felt surface takes its share by distance.
    property bool impact: true
    signal jolt(point at, real strength, real dx, real dy)
    function strike(item: Item, strength: real, dx: real, dy: real, quiet: var) {
        if (!item || !root.live(item)) return;
        if (!quiet) root.sound_("land", strength, item);
        if (!root.impact) return;
        const c = item.mapToGlobal(item.width / 2, item.height / 2);
        root.jolt(Qt.point(c.x, c.y), strength, dx, dy);
    }
    // A thing's mass as the px it jolts its own spot by: from its size, up to 10 px.
    function mass(item: Item): real {
        return item ? Math.min(10, Math.sqrt(item.width * item.height) / 28) : 0;  // scale: a 500 × 130 card jolts about 9 px
    }
    readonly property int followStep: scaled(40)  // scale: a reading-order step, open for Astra to retune
    // Carry's second set of traits (owner, 1 Dec, after the rollout: "still missing something"; picked all of a
    // wind-up, squash and stretch, depth and sound, and "too slow / floaty"). Each a switch for the study.
    // wind: a thing pulls back a little before it goes. squash: it crouches, stretches with its speed and squashes as
    // it lands. depth: arrivals come from behind and lift toward the person, casting a shadow while they move; what is
    // pushed out falls away. snap: about 30 % quicker. sound: landings thud and the clock ticks (`sounded`, played by
    // the view through the core's sound gate, so the host's mute and do-not-disturb still apply).
    // On by the owner's pick (2 Dec 2026, from the study: "all of them looks the best").
    property bool wind: true
    property bool squash: true
    property bool depth: true
    property bool snap: true
    property bool sound: true
    readonly property var character: ({ wind: root.wind, squash: root.squash, depth: root.depth, snap: root.snap })
    // A moment the view may play: "land" (strength in px, as a jolt's) or "tick".
    signal sounded(string kind, real strength)
    function sound_(kind: string, strength: real, item: Item) {
        if (root.sound && root.live(item)) root.sounded(kind, strength);
    }
    // A verb's length from how far its thing travels (px) and how much its size changes (0–1): near things are
    // quick, far things travel; leaving takes 0.72 of arriving. 0 when reduced.
    // The grammar for parts outside view/cues (Appear): time to eased progress, and an arrival's pose.
    function ease(fluid: bool, departing: bool, t: real, weight: bool): real {
        return Grammar.ease(fluid, departing, t, weight, root.language === "carry" ? root.character : null);
    }
    function arrivePose(fluid: bool, e: real, fromX: real, fromY: real, distance: real, weight: bool, t: var): var {
        return Grammar.arrive(root.language, fluid, e, fromX, fromY, distance, weight,
                              root.language === "carry" ? root.character : null, t ?? undefined);
    }
    function verbDuration(travel: real, sizeChange: real, departing: bool, fluid: bool): int {
        return scaled(Grammar.duration(fluid, travel, sizeChange, departing, root.language === "carry" && root.snap));
    }
    // Effective durations: 0 when reduced.
    readonly property int feedback: scaled(roles.feedback.duration)
    readonly property int navigate: scaled(roles.navigate.duration)
    readonly property int swap: scaled(roles.swap.duration)
    readonly property int transfer: scaled(roles.transfer.duration)
    readonly property int zoom: scaled(roles.zoom.duration)
    readonly property int settle: scaled(roles.settle.duration)
    readonly property int tint: scaled(roles.tint.duration)
    readonly property int emphasis: scaled(roles.emphasis.duration)
    readonly property int unfold: scaled(roles.unfold.duration)
    readonly property int fold: scaled(roles.fold.duration)
    readonly property int readout: scaled(roles.readout.duration)
    readonly property int lyric: scaled(roles.lyric.duration)
    readonly property int arrival: scaled(roles.arrival.duration)
    readonly property int leave: scaled(roles.leave.duration)
    readonly property int draw: scaled(roles.draw.duration)
    readonly property int reveal: scaled(roles.draw.reveal)
    readonly property int spring: scaled(roles.spring.duration)
    // One step of the drag spring towards 0: x (px) and v (px/ms) after `dt` ms. Settles in about the spring role's
    // (scaled) duration: ω = 4 / (ζ·T), stiffness ω², damping 2ζω. Semi-implicit Euler in ≤ 4 ms sub-steps.
    function springStep(x: real, v: real, dt: real): var {
        const T = Math.max(1, spring), zeta = roles.spring.ratio ?? 0.6;
        const w = 4 / (zeta * T), k = w * w, c = 2 * zeta * w;
        let left = Math.min(64, Math.max(0, dt));
        while (left > 0) {
            const h = Math.min(4, left);
            v += (-k * x - c * v) * h;
            x += v * h;
            left -= h;
        }
        return { x: x, v: v };
    }
    // A spring has no duration: slowing time by k is stiffness / k² and damping / k (checked offscreen).
    readonly property real flowSpring: roles.flow.spring / (root.timeScale * root.timeScale)
    readonly property real flowDamping: roles.flow.damping / root.timeScale
    readonly property int step: scaled(roles.step.duration)
    readonly property int choose: scaled(roles.choose.duration)
    // How long a transient label (the track-change satellite) stays readable. Not motion, so reduced
    // motion keeps it; the harness's timeScale still shortens it.
    readonly property int dwell: Math.round(3000 * root.timeScale)
    // FART's own motion, which no host profile changes (§15.2: no host equivalent).
    readonly property int breath: scaled(550)
    readonly property int pressIn: scaled(100)
    readonly property int pressOut: scaled(140)
    readonly property int standard: Easing.OutCubic
    readonly property int expressive: Easing.OutBack
    readonly property real overshoot: 0.55
    readonly property int linear: Easing.Linear
    // The Fluid lock's wake (docs/design/lock-deck): one curve for every step, a hard start and a long settle. For Track.bezier.
    readonly property var wakeCurve: [0.76, 0, 0.18, 1, 1, 1] // scale: cubic-bezier(.76, 0, .18, 1), then Qt's end point
    readonly property int nudge: 6
    // An item is live when motion is on and it can be seen; null means "no scope".
    function live(item) {
        return !root.reduced && (!item || (item.visible && (item.QsWindow.window?.visible ?? true)));
    }
    // Names of the animations running now. Settled, everything is empty (rule 3).
    property var activeNames: []
    readonly property int active: activeNames.length
    function begin(name) { activeNames = [...activeNames, name]; }
    function end(name) {
        const index = activeNames.indexOf(name);
        if (index < 0) return;
        const names = activeNames.slice();
        names.splice(index, 1);
        activeNames = names;
    }
}
