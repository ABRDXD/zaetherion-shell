import QtQuick
import Quickshell
import qs.view.idle
import qs.view.ui

Scope {
    id: test
    property var requests: []
    property bool failed: false
    function check(ok, what) {
        if (!ok) failed = true
        console.log(ok ? "CUE_PASS" : "CUE_FAIL", what)
    }
    function button(item) {
        if (item.objectName === "idleStayAwake") return item
        for (const child of item.children) {
            const found = button(child)
            if (found) return found
        }
        return null
    }
    FloatingWindow {
        visible: true
        implicitWidth: 850
        implicitHeight: 800
        IdleSettings {
            id: page
            width: 800; height: implicitHeight
            elapsedSeconds: 143; nextStage: 0; mediaPlaying: false; applicationInhibited: false
            stayAwake: false; reducedMotion: true
            onStayAwakeRequested: enabled => test.requests.push(enabled)
        }
    }
    Timer {
        running: true; interval: 180
        onTriggered: {
            for (const form of ["angular", "fluid"]) {
                Design.form = form
                for (let stage = 0; stage < 4; stage++) {
                    page.nextStage = stage
                    page.elapsedSeconds = stage*150 + 143
                    test.check(page.seconds === 7 && page.timeText === "00:07", form + ": deadline " + stage)
                }
                page.nextStage = -1
                test.check(!page.hasReading && page.timeText === "—", form + ": no pending action")
                page.nextStage = 0; page.elapsedSeconds = -1
                test.check(!page.hasReading, form + ": missing elapsed time")
                page.mediaPlaying = true; page.applicationInhibited = true
                page.mediaPlaying = false
                test.check(page.paused && page.holdProgress === 1 && page.status === "Held by application", form + ": remaining inhibitor")
                const control = test.button(page)
                test.requests = []
                control.click()
                test.check(test.requests.length === 1 && test.requests[0] && !page.stayAwake, form + ": request stays host-owned")
                page.stayAwake = true; page.applicationInhibited = false
                test.check(page.paused && page.holdProgress === 1, form + ": manual hold")
                control.click()
                test.check(test.requests.length === 2 && !test.requests[1], form + ": release request")
                page.stayAwake = false
                test.check(!page.paused && page.holdProgress === 0, form + ": reduced release")
                page.width = 360
                test.check(page.compact && page.implicitHeight >= 500, form + ": narrow layout")
                page.width = 800
            }
            console.log("CUE_DONE")
            Qt.quit()
        }
    }
}
