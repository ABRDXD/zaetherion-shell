pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.view.cues
import qs.view.rooms
import qs.view.ui

// ZÆTHERION's session lock (S7, docs/LOCK.md §2-4). Locked whenever the core says so (topic `lock`), or, while
// the core is not answering, whenever its marker is there: a view respawned after a crash re-locks at once
// (Hyprland's allow_session_lock_restore). Unlocking is only this: PAM says yes, the core is asked to release,
// and the screen drops when the core publishes the change. The core unreachable: still locked, and it says so.
Scope {
    id: root
    property var core: null   // CoreClient
    property var host: null   // HostAdapter: media and battery for the band
    // The password check, handed in by the shell (adapters/common/PamLockAuth.qml): submit(secret), busy, and the
    // accepted / rejected signals. Without one nothing can unlock.
    property string coveredOutput: ""
    property var desktop: null
    property var docks: null
    property var island: null
    property var frames: ({})
    property bool sawUnlocked: false
    property int generation: 0
    property var auth: null
    readonly property url faceSource: Qt.resolvedUrl("PasswordLockFace.qml")
    readonly property string markerPath: (Quickshell.env("FART_RUNTIME_DIR")
        || (Quickshell.env("XDG_RUNTIME_DIR") ?? "") + "/zaetherion") + "/locked"
    property bool markerLocked: false
    readonly property bool coreKnows: root.core?.connected === true && root.core?.lockData !== null && root.core?.lockData !== undefined
    readonly property bool locked: coreKnows ? root.core.lockData.locked === true : markerLocked
    // The compositor's own word that the session is locked (docs/LOCK.md checks read it).
    readonly property bool secure: session.secure
    // Asked of the compositor; its first frame goes up from here (a check reads it).
    readonly property bool engaged: session.locked

    // What every screen shows (LockScreen reads these).
    property int maskLength: 0
    property int attempts: 0
    property real rejectionMs: -1
    property string notice: ""
    property real holdProgress: 0
    // After the core says unlocked, the screen stays covered for the cut-away (owner, 24 Nov: arrival + living sky).
    property bool leaving: false
    readonly property string wallpaper: root.core?.wallpaperData?.applied ?? ""
    readonly property var track: root.host?.media?.active ?? null
    readonly property real batteryFraction: root.host?.power?.battery?.available ? root.host.power.battery.level : -1

    // Music on the lock (owner, 24 Nov: lyrics and a visualiser): only while locked and something plays. The current
    // synced lyric line, and the spectrum (none with reduced motion). The host feeds each only while it is leased.
    readonly property bool playing: root.locked && root.track?.playing === true
    readonly property bool lyricsReady: root.host?.lyrics?.status === "ok" && (root.host?.lyrics?.lines?.length ?? 0) > 0
    readonly property string lyric: root.playing ? lyricsClock.currentText : ""
    readonly property var lyricLines: root.playing && root.lyricsReady ? root.host.lyrics.lines : []
    readonly property int lyricIndex: root.playing ? lyricsClock.index : -1
    readonly property var lyricClock: lyricsClock
    readonly property var spectrum: root.playing && !Motion.reduced ? (root.host?.media?.spectrum ?? []) : []
    HostLease { domain: root.host?.media ?? null; feature: "position"; active: root.playing }
    HostLease { domain: root.host?.media ?? null; feature: "spectrum"; active: root.playing && !Motion.reduced }
    HostLease { domain: root.host?.lyrics ?? null; feature: "lyrics"; active: root.playing }
    // Lyrics (and the other late host parts) load when the panel first opens; after a restart the lock can come
    // first (owner, 24 Nov: "I don't see any lyrics"), so music on the lock asks for them too. Asking twice is free.
    onPlayingChanged: if (root.playing) root.host?.loadDeferred?.()
    Component.onCompleted: {
        if (root.playing) root.host?.loadDeferred?.()
        if (root.locked) session.locked = true
        else if (root.coreKnows) root.sawUnlocked = true
    }
    onCoreKnowsChanged: if (coreKnows && core.lockData.locked === false) sawUnlocked = true
    LyricsTimeline {
        id: lyricsClock
        active: root.playing && root.lyricsReady
        lines: root.host?.lyrics?.lines ?? []
        position: root.host?.media?.position ?? 0
        positionStamp: root.host?.media?.positionStamp ?? 0
        playing: root.playing
    }

    FileView {
        path: root.markerPath
        watchChanges: true
        printErrors: false
        onLoaded: root.markerLocked = true
        onLoadFailed: root.markerLocked = false
        onFileChanged: reload()
    }

    Connections {
        target: root.auth
        function onAccepted() { root.release(); }
        function onRejected(why) { root.reject(); }
    }

    function typing(length) {
        maskLength = length;
        if (length > 0 && rejectionMs >= 320) rejectionMs = -1;  // typing again clears the error
    }
    function submit(secret) {
        if (!locked || !root.auth || root.auth.busy || secret === "")
            return;
        maskLength = 0;
        root.auth.submit(secret);
    }
    function reject() {
        attempts += 1;
        rejectionMs = 0;
        shake.restart();  // 320 ms; the face keeps still when reduced
    }
    function release() {
        notice = "";
        if (!root.core?.connected) {
            notice = "> CORE NOT ANSWERING · STILL LOCKED · TRY AGAIN";
            return;
        }
        root.core.request("lock.release", {}, (ok, result) => {
            if (!ok) notice = "> " + String(result?.message ?? "COULD NOT UNLOCK").toUpperCase() + " · STILL LOCKED";
        });
    }
    function media(action) {
        const m = root.host?.media;
        if (!m) return;
        if (action === "previous") m.previous();
        else if (action === "next") m.next();
        else m.togglePlaying();
    }
    // Hold-to-confirm power (Z36): a full 1 s hold opens a small choice, Suspend / Restart / Power off (owner,
    // 24 Nov). Releasing early cancels. The lock stays up whatever is picked; suspend resumes to it.
    property bool powerChoice: false
    function holdStart() { holdProgress = 0; hold.restart(); }
    function holdEnd() { hold.stop(); holdProgress = 0; }
    function power(action) {
        powerChoice = false;
        const p = root.host?.power;
        if (!p) return;
        if (action === "suspend") p.suspend();
        else if (action === "reboot") p.reboot();
        else if (action === "poweroff") p.powerOff();
    }

    NumberAnimation { id: shake; target: root; property: "rejectionMs"; from: 0; to: 320; duration: 320 }
    NumberAnimation {
        id: hold; target: root; property: "holdProgress"; from: 0; to: 1; duration: Motion.roles.hold.duration
        onFinished: if (root.holdProgress >= 1) { root.holdProgress = 0; root.powerChoice = true; }
    }
    Activity { name: "lock.shake"; running: shake.running }
    Activity { name: "lock.hold"; running: hold.running }

    // Only shell-owned layers are frozen. The compositor lock never waits for a grab or reads a client window.
    Component {
        id: frameType
        QtObject {
            required property var origin
            required property var output
            property bool returned: false
            property var board: null
            property var shelf: null
            property var notch: null
            property rect shelfRect
            property rect notchRect
        }
    }
    function forgetFrames() {
        const old = frames
        frames = ({})
        ++generation
        pendingGrabs = 0
        for (const frame of Object.values(old)) frame.destroy()
    }
    // The compositor shows the lock surface's first frame as soon as it locks, so lock only once the grabs are back:
    // otherwise that frame has no desktop in it (docs/spikes/lock-freeze). A grab that misses the deadline drops its
    // output's frame and that output goes straight to the poster (owner, 6 Dec).
    property int pendingGrabs: 0
    function engage() {
        grabDeadline.stop()
        pendingGrabs = 0
        const kept = ({})
        for (const [name, frame] of Object.entries(frames)) {
            if (frame.board) kept[name] = frame
            else frame.destroy()
        }
        frames = kept
        if (root.locked) session.locked = true
    }
    // Not Motion.scaled: how long the desktop stays usable after a lock request is security, not motion.
    Timer { id: grabDeadline; interval: 150; onTriggered: root.engage() } // scale: a drawing window grabs in ~50 ms
    function freeze() {
        const next = ({})
        const ticket = generation
        function grab(item, frame, key) {
            const asked = item.grabToImage(result => {
                if (ticket !== root.generation || !Object.values(root.frames).includes(frame)) return
                frame[key] = result
                if (root.pendingGrabs > 0 && --root.pendingGrabs === 0) root.engage()
            })
            if (asked) ++root.pendingGrabs
        }
        for (const stage of desktop?.lockStages() ?? []) {
            if (coveredOutput && coveredOutput === stage.monitor) continue
            const origin = stage.lockOrigin()
            if (!origin) continue
            const output = Quickshell.screens.find(s => s.name === stage.monitor)
            if (!output) continue
            const panel = island?.companionWindow
            const notch = panel?.screen === output && panel.drawn?.visible ? panel.islandRect : null
            if (notch && [origin.hours, origin.minutes].some(r =>
                r.x < notch.x + notch.width && notch.x < r.x + r.width &&
                r.y < notch.y + notch.height && notch.y < r.y + r.height)) continue
            const frame = frameType.createObject(root, {origin, output})
            next[stage.monitor] = frame
            grab(stage, frame, "board")
            const dock = docks?.windows.find(w => w.visible && w.screen?.name === stage.monitor)?.dock
            if (dock?.out) {
                const shelf = dock.shelfItem
                frame.shelfRect = shelf.mapToItem(dock, Qt.rect(0, 0, shelf.width, shelf.height))
                grab(shelf, frame, "shelf")
            }
            if (notch) {
                frame.notchRect = Qt.rect(notch.x, notch.y, notch.width, notch.height)
                grab(panel.drawn, frame, "notch")
            }
        }
        frames = next
        if (pendingGrabs === 0) engage()
        else grabDeadline.restart()
    }
    function finishLeave() {
        leave.stop()
        leaving = false
        forgetFrames()
        if (!locked) session.locked = false
    }
    function returned(frame) {
        if (!leaving || !frame) return
        frame.returned = true
        if (Object.values(frames).every(f => !f.board || f.returned)) Qt.callLater(() => {
            if (leaving) finishLeave()
        })
    }
    Timer { id: leave; interval: Motion.scaled(1100); onTriggered: root.finishLeave() } // scale: bounded handover if an output disappears

    Connections {
        target: Motion
        function onReducedChanged() {
            if (!Motion.reduced) return
            if (root.leaving) root.finishLeave()
            else root.forgetFrames()
        }
    }
    onLockedChanged: {
        if (locked) {
            const fresh = sawUnlocked && !session.locked
            leave.stop()
            leaving = false
            forgetFrames()
            if (fresh && coreKnows && core.lockData.reason !== "sleep" && !Motion.reduced) freeze()
            else session.locked = true
        } else {
            sawUnlocked = coreKnows
            if (session.locked && !Motion.reduced && Object.values(frames).some(frame => frame.board)) {
                leaving = true
                leave.restart()
            } else finishLeave()
            powerChoice = false
            attempts = 0
            rejectionMs = -1
            maskLength = 0
            notice = ""
        }
    }

    WlSessionLock {
        id: session
        WlSessionLockSurface {
            id: surface
            color: "#06070a"
            LockScreen {
                anchors.fill: parent
                lock: root
                frame: {
                    const frozen = root.frames[surface.screen?.name ?? ""]
                    return frozen && frozen.output === surface.screen ? frozen : null
                }
            }
        }
    }
}
