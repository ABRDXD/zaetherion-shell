import QtQuick
import QtTest
import qs.view.cues

Item {
    id: harness
    property var scene
    property var edge
    property var host
    property var demo
    property int index: 0
    property double startTime
    property var events: []
    function start(sceneItem, island, fixture, config) {
        scene = sceneItem; edge = island; host = fixture; demo = config
        startDelay.start()
    }
    TestEvent { id: input }
    function check(ok, name) {
        if (!ok) { console.error("FLUID_FAIL", name); Qt.exit(2); return }
        console.log("FLUID_PASS", name)
    }
    function shoot(item, name, done) {
        item.grabToImage(result => {
            check(result.saveToFile(demo.output + "/" + name + ".png"), "save " + name)
            done()
        })
    }
    Timer {
        id: startDelay; interval: 550
        onTriggered: {
            if (demo.mode === "launcher") { host.keybinds.appsPressed(); settle.start(); return }
            if (demo.mode === "motion" || demo.mode === "reduced" || demo.mode === "overdrive") {
                startTime = Date.now(); frames.start(); return
            }
            if (demo.mode === "check") { harness.exercise(); return }
            shoot(scene, demo.mode, Qt.quit)
        }
    }
    Timer {
        id: settle; interval: 600
        onTriggered: shoot(scene, "launcher", Qt.quit)
    }
    // One real rendered frame per grab. Store wall times for variable-frame-rate playback.
    Timer {
        id: frames; interval: 16; repeat: false
        onTriggered: {
            const t = Date.now() - startTime
            const changes = [200, 780, 1390, 1510, 1640, 2170]
            while (events.length < changes.length && t >= changes[events.length]) {
                host.keybinds.appsPressed()
                events.push(t)
            }
            if (t > 2760) { console.log("FLUID_EVENTS", JSON.stringify(events)); Qt.quit(); return }
            // Capture the live top band through the window scene so the fillets and background stay visible.
            const name = "frame-" + String(index++).padStart(4,"0") + "-" + t
            scene.grabToImage(result => {
                if (!result.saveToFile(demo.output + "/" + name + ".ppm")) { Qt.exit(3); return }
                frames.start()
            }, Qt.size(960, Math.round(960 * scene.height / scene.width)))
        }
    }
    // Actual Qt input, including presses inside the opening shape and after teardown.
    property real beforeTurn: 0
    property var steps: []
    function exercise() {
        steps = [
            [0, () => input.mouseClick(edge.body, edge.body.width/2, 16, Qt.LeftButton, Qt.NoModifier, 0)],
            [80, () => { check(edge.opened && edge.panel.inputField.activeFocus, "click takes search focus"); input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0) }],
            [20, () => { check(!edge.opened && !edge.panel, "Escape unmounts search"); input.keyClick(Qt.Key_Space, Qt.NoModifier, 0) }],
            [420, () => { check(edge.opened && edge.settled && edge.panel.text === "", "reversal lands on fresh field"); input.keyClick(Qt.Key_Down, Qt.NoModifier, 0); input.keyClick(Qt.Key_Return, Qt.NoModifier, 0) }],
            [70, () => { check(!edge.opened && host.apps.calls.some(c => c.method === "launch" && c.args[0] === "calendar"), "selected row dispatch"); host.keybinds.appsPressed() }],
            [90, () => { input.keyClick(Qt.Key_Z, Qt.NoModifier, 0); check(edge.panel.results.length === 0, "empty query result"); input.mouseClick(scene, 5, scene.height/2, Qt.LeftButton, Qt.NoModifier, 0) }],
            [450, () => { check(!edge.opened && edge.settled, "outside dismissal"); input.mouseMove(edge.body, edge.body.width/2, 12, 0, Qt.NoButton, Qt.NoModifier) }],
            [160, () => { check(edge.glance, "hover dwell"); input.mouseMove(scene, 8, scene.height/2, 0, Qt.NoButton, Qt.NoModifier) }],
            [340, () => { check(!edge.glance, "hover leave grace"); host.keybinds.appsPressed() }],
            [100, () => {
                beforeTurn = edge.body.height
                check(beforeTurn > 40 && beforeTurn < 528, "sample inside opening morph")
                host.keybinds.appsPressed()
                check(Math.abs(edge.body.height - beforeTurn) < 1, "reversal starts from displayed extent")
            }],
            [65, () => {
                check(edge.body.height < beforeTurn && edge.body.height > 40, "closing moves toward rest")
                Motion.reduced = true
                check(edge.settled, "changing motion policy settles in-flight geometry")
                host.keybinds.appsPressed()
                check(edge.settled && edge.opened && edge.panel.inputField.activeFocus, "reduced opens at focused endpoint")
                host.keybinds.appsPressed()
                check(edge.settled && !edge.panel, "reduced returns at once")
                check(!host.media.holds("spectrum"), "reduced releases spectrum")
                console.log("FLUID_DONE"); Qt.quit()
            }]
        ]
        next()
    }
    function next() { if (steps.length) { tick.interval = steps[0][0]; tick.start() } }
    Timer { id: tick; onTriggered: { steps.shift()[1](); next() } }
}
