import QtQuick
import qs.view.contract
import qs.view.cues

// Settings › Idle (Z245): Astra's IdleSettings fed from the host. The schedule and Stay awake are the power domain's
// (DMS runs the timers in the ZÆTHERION session); the reading is the time since input stopped, held while anything
// holds idle, as Z38 says. A host that can't tell its schedule gives an unavailable reading.
IdleSettings {
    id: root
    required property PowerDomain power
    required property MediaDomain media
    property bool active: true
    // Applications' own inhibitors aren't visible to us in this session (DMS keeps them), so this stays false.
    readonly property bool known: power.idleSchedule.length === 4 && power.idleSchedule.some(seconds => seconds > 0)
    property real now: Date.now()
    property real heldAt: 0
    readonly property real quiet: power.idleSince > 0 ? Math.max(0, (now - power.idleSince) / 1000) : 0
    readonly property real reading: paused ? heldAt : quiet
    onPausedChanged: heldAt = quiet

    schedule: known ? power.idleSchedule : [0, 0, 0, 0]
    mediaPlaying: media.active?.playing === true
    applicationInhibited: false
    stayAwake: power.idleInhibited
    reducedMotion: Motion.reduced
    elapsedSeconds: known ? reading : -1
    nextStage: {
        if (!known)
            return -1;
        for (let i = 0; i < 4; ++i)
            if (schedule[i] > reading)
                return i;
        return -1;
    }
    onStayAwakeRequested: enabled => power.setIdleInhibited(enabled)

    Timer {
        interval: 1000
        repeat: true
        running: root.active && root.visible && root.power.idleSince > 0 && !root.paused
        triggeredOnStart: true
        onTriggered: root.now = Date.now()
    }
}
