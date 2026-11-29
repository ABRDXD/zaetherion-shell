import QtQuick
import Quickshell
import qs.view.contract
import qs.view.idle
import qs.view.cues

// Settings › Idle fed from the host (Z245): the schedule, the time since input stopped, the hold and Stay awake.
Scope {
    id: test
    property bool failed: false
    function check(ok, what) {
        if (!ok) failed = true
        console.log(ok ? "CUE_PASS" : "CUE_FAIL", what)
    }
    PowerDomain { id: power; recordCalls: true; available: true; idleSchedule: [150, 300, 450, 600] }
    MediaDomain { id: media; available: true; active: ({ playing: false }) }
    FloatingWindow {
        visible: true
        implicitWidth: 850
        implicitHeight: 800
        IdleSection { id: page; width: 800; power: power; media: media }
    }
    Timer {
        running: true; interval: 200
        onTriggered: {
            Motion.reduced = true
            const now = Date.now()
            test.check(page.nextStage === 0 && page.elapsedSeconds === 0 && page.timeText === "02:30", "active.counts.from.dim")
            power.idleSince = now - 200 * 1000
            page.now = now
            test.check(page.nextStage === 1 && page.timeText === "01:40", "quiet.200s.waits.for.lock")
            media.active = ({ playing: true })
            page.now = now + 60 * 1000
            test.check(page.paused && page.mediaPlaying && page.timeText === "01:40", "media.holds.the.reading")
            media.active = ({ playing: false })
            test.check(!page.paused && page.nextStage === 1 && page.timeText === "00:40", "release.reads.again")
            power.idleSchedule = [0, 0, 0, 0]
            test.check(page.nextStage === -1 && !page.hasReading, "timers.off.no.reading")
            power.idleSchedule = [150, 300, 0, 600]
            page.now = now + 150 * 1000
            test.check(page.nextStage === 3 && page.timeText === "04:10", "an.off.stage.is.skipped")
            page.stayAwakeRequested(true)
            test.check(power.calls.length === 1 && power.calls[0].method === "setIdleInhibited" && power.calls[0].args[0] === true,
                       "stay.awake.goes.to.the.host")
            power.idleInhibited = true
            test.check(page.stayAwake && page.status === "Held by Stay awake", "stay.awake.holds")
            console.log("CUE_DONE")
            Qt.quit()
        }
    }
}
