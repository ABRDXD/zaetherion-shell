import QtQuick
import QtTest
import qs.view.cues
import qs.view.ui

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
            if (demo.mode === "controls" && !demo.reference) { edge.toggleControls(); settle.start(); return }
            // Arranging, with one block hovered so its badge and handle show.
            if (demo.mode === "arrange" && !demo.reference) {
                edge.toggleControls()
                Qt.callLater(() => {
                    edge.controlsPanel.edit(true)
                    const media = find(edge.controlsPanel, "controlsBlock-media")
                    input.mouseMove(media, media.width / 2, media.height / 2, 0, Qt.NoButton, Qt.NoModifier)
                })
                settle.start(); return
            }
            if (demo.mode === "lock") {
                const face = find(scene, "fluidLock")
                face.now = new Date(2026, 11, 1, 18, 55)
                settle.start(); return
            }
            if (demo.mode === "lock-deck" || demo.mode === "lock-awake" || demo.mode === "lock-deck-awake") {
                const face = find(scene, "fluidLock")
                face.now = new Date(2026, 11, 3, 21, 30)
                if (demo.mode.endsWith("awake")) { face.wake(); demo.lockState.maskLength = 7 }
                settle.interval = 2500; settle.start(); return
            }
            if (demo.mode === "dock") {
                const browser = find(scene, "dock-firefox")
                input.mouseClick(browser, browser.width / 2, browser.height / 2, Qt.RightButton, Qt.NoModifier, 0)
                settle.start(); return
            }
            // The inspector open on the toggles block.
            if (demo.mode === "inspect" && !demo.reference) {
                edge.toggleControls()
                Qt.callLater(() => { edge.controlsPanel.edit(true); edge.controlsPanel.selected = "toggles" })
                settle.start(); return
            }
            if (demo.mode === "clipboard" && !demo.reference) { edge.toggleClipboard(); settle.start(); return }
            if (demo.mode === "traymenu" && !demo.reference) { edge.menuItem = "vpn"; host.tray.menu("vpn"); settle.start(); return }
            if (demo.mode === "session" && !demo.reference) { edge.sessionOpen = true; settle.start(); return }
            if (["sound", "power", "wifi", "bluetooth"].includes(demo.mode) && !demo.reference) { edge.toggleControls(); edge.page = demo.mode; settle.start(); return }
            // What a piece on the band opens (Bar.activate).
            if (["volume", "battery", "notifications", "player"].includes(demo.mode) && !demo.reference) {
                edge.activate(demo.mode === "player" ? "media" : demo.mode); settle.start(); return
            }
            // Ours only: upstream.py has no notification or OSD service to drive.
            if (demo.mode === "notification" && !demo.reference) {
                edge.event = { id: "notification:1", kind: "notification", data: { id: 1, appName: "Mail", summary: "Lunch tomorrow?",
                    body: "Noon at the usual place, I'll book the table", actions: [{ id: "yes", label: "Yes" }, { id: "no", label: "Later" }] } }
                settle.start(); return
            }
            if (demo.mode === "osd" && !demo.reference) {
                edge.event = { id: "osd", kind: "osd", data: { kind: "volume", level: 0.42, muted: false } }
                settle.start(); return
            }
            if (demo.mode === "motion" || demo.mode === "reduced" || demo.mode === "overdrive") {
                startTime = Date.now(); frames.start(); cueNext(); return
            }
            if (demo.mode.startsWith("dock")) { harness.poseDock(); return }
            if (demo.mode === "check") { harness.exercise(); return }
            shoot(scene, demo.mode, Qt.quit)
        }
    }
    Timer {
        id: settle; interval: 600
        onTriggered: shoot(scene, demo.mode, Qt.quit)
    }
    // One real rendered frame per grab. Store wall times for variable-frame-rate playback.
    Timer {
        id: frames; interval: 16; repeat: false
        onTriggered: {
            const t = Date.now() - startTime
            if (t > 2760) { console.log("FLUID_EVENTS", JSON.stringify(events)); Qt.quit(); return }
            // Capture the live top band through the window scene so the fillets and background stay visible.
            const name = "frame-" + String(index++).padStart(4,"0") + "-" + t
            scene.grabToImage(result => {
                if (!result.saveToFile(demo.output + "/" + name + ".ppm")) { Qt.exit(3); return }
                frames.start()
            }, Qt.size(960, Math.round(960 * scene.height / scene.width)))
        }
    }
    // The morph changes on wall time, apart from the frame grabs, so ours and upstream turn at the same moments.
    readonly property var changes: [200, 780, 1390, 1510, 1640, 2170]
    function cueNext() {
        if (events.length === changes.length) return
        cue.interval = Math.max(0, changes[events.length] - (Date.now() - startTime))
        cue.start()
    }
    Timer {
        id: cue
        onTriggered: {
            // Qt's coarse timers may wake up to 5% early: re-arm for the remainder.
            if (Date.now() - harness.startTime < harness.changes[harness.events.length]) { harness.cueNext(); return }
            harness.host.keybinds.appsPressed(); harness.events.push(Date.now() - harness.startTime); harness.cueNext()
        }
    }
    // Actual Qt input, including presses inside the opening shape and after teardown.
    property real beforeTurn: 0
    property real tintGoal: 0
    property var acts: []
    property int dismissals: 0
    property var settings: []
    property var sessions: []
    Connections {
        target: harness.edge
        ignoreUnknownSignals: true
        function onAct(id, action) { harness.acts = harness.acts.concat([[id, action]]) }
        function onDismissNotice() { harness.dismissals++ }
        function onSettingsRequested(section) { harness.settings = harness.settings.concat([section]) }
        // As the old island's queue does: the action closes the card, and so does Escape.
        function onSessionChosen(action) { harness.sessions = harness.sessions.concat([action]); edge.sessionOpen = false }
        function onSessionClosed() { edge.sessionOpen = false }
        // As the island window: a right click opens the item's menu, an entry runs and closes it.
        function onTrayMenuRequested(id) { edge.menuItem = id; host.tray.menu(id) }
        function onMenuChosen(entryId) { host.tray.triggerMenuItem(edge.menuItem, entryId); edge.menuItem = "" }
        function onMenuClosed() { edge.menuItem = "" }
    }
    HostLease { domain: harness.host?.tray ?? null; feature: "menus"; active: !!harness.edge?.menuOpen }
    function find(item, name) {
        if (!item) return null
        if (item.objectName === name) return item
        for (const k of Array.from(item.children ?? [])) { const hit = find(k, name); if (hit) return hit }
        return null
    }
    property var clicked
    property real needleAt: 0
    property var steps: []
    function exercise() {
        steps = [
            [0, () => input.mouseClick(edge.body, edge.body.width/2, 16, Qt.LeftButton, Qt.NoModifier, 0)],
            [80, () => { check(edge.controlsOpen && !!edge.controlsPanel && !edge.opened, "click opens controls (DynamicIsland capsule)"); input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0) }],
            [20, () => { check(!edge.controlsOpen && !edge.controlsPanel, "Escape closes controls"); host.keybinds.appsPressed() }],
            [80, () => { check(edge.opened && edge.panel.inputField.activeFocus, "apps key takes search focus"); input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0) }],
            [20, () => { check(!edge.opened && !edge.panel, "Escape unmounts search"); host.keybinds.appsPressed() }],
            [420, () => { check(edge.opened && edge.settled && edge.panel.text === "", "reversal lands on fresh field"); input.keyClick(Qt.Key_Down, Qt.NoModifier, 0); input.keyClick(Qt.Key_Return, Qt.NoModifier, 0) }],
            [70, () => { check(!edge.opened && host.apps.calls.some(c => c.method === "launch" && c.args[0] === "calendar"), "selected row dispatch"); host.keybinds.appsPressed() }],
            [420, () => {
                input.mouseClick(edge.body, edge.body.width / 2, edge.body.height - 10, Qt.LeftButton, Qt.NoModifier, 0)
                check(edge.opened && edge.panel.inputField.activeFocus, "launcher margin keeps the field open and focused")
                tintGoal = edge.panel.resultView.itemAtIndex(0).color.a
                input.keyClick(Qt.Key_Down, Qt.NoModifier, 0)
            }],
            [60, () => {
                const alpha = edge.panel.resultView.itemAtIndex(1).color.a
                check(alpha > 0 && alpha < tintGoal, "row selection tint fades in")
            }],
            [160, () => {
                check(Math.abs(edge.panel.resultView.itemAtIndex(1).color.a - tintGoal) < 0.01
                              && edge.panel.resultView.itemAtIndex(0).color.a < 0.01, "row selection tint settles")
                clicked = edge.panel.resultView.itemAtIndex(2).modelData
                input.mouseClick(edge.panel.resultView.itemAtIndex(2), 40, 24, Qt.LeftButton, Qt.NoModifier, 0)
            }],
            [70, () => {
                check(!edge.opened && host.apps.calls.some(c => c.method === "launch" && c.args[0] === clicked.id), "clicked row dispatch")
                host.keybinds.appsPressed()
            }],
            [90, () => { input.keyClick(Qt.Key_Z, Qt.NoModifier, 0); check(edge.panel.results.length === 0, "empty query result"); input.mouseClick(scene, 5, scene.height/2, Qt.LeftButton, Qt.NoModifier, 0) }],
            [450, () => { check(!edge.opened && edge.settled, "outside dismissal"); input.mouseMove(edge.body, edge.body.width/2, 12, 0, Qt.NoButton, Qt.NoModifier) }],
            [160, () => { check(edge.glance, "hover dwell"); input.mouseMove(scene, 8, scene.height/2, 0, Qt.NoButton, Qt.NoModifier) }],
            [340, () => check(!edge.glance, "hover leave grace")],
            // Bar.qml: the sides beside the island take their own pointer and never open the glance.
            [500, () => { const tray = find(edge.body, "trayItem-vpn"); input.mouseMove(tray, tray.width / 2, tray.height / 2, 0, Qt.NoButton, Qt.NoModifier) }],
            [300, () => {
                check(!edge.glance, "resting on the tray never opens the glance")
                const pip = find(edge.body, "workspacePip-3")
                input.mouseMove(pip, pip.width / 2, pip.height / 2, 0, Qt.NoButton, Qt.NoModifier)
            }],
            [300, () => {
                check(!edge.glance, "resting on the workspaces never opens the glance")
                const pip = find(edge.body, "workspacePip-3")
                input.mouseClick(pip, pip.width / 2, pip.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.workspaces.calls.some(c => c.method === "switchTo" && c.args[0] === "3"), "a workspace pip switches workspace")
                const side = find(edge.body, "activityLeading")
                input.mouseMove(side, side.width / 2, side.height / 2, 0, Qt.NoButton, Qt.NoModifier)
            }],
            [300, () => {
                check(!edge.glance, "an activity side holds the glance off (IslandRest.busy)")
                const volume = find(edge.body, "chip-volume")
                input.mouseMove(volume, volume.width / 2, volume.height / 2, 0, Qt.NoButton, Qt.NoModifier)
            }],
            [120, () => check(!find(edge, "peekCard").visible, "passing over a piece shows no card")],
            [400, () => {
                const card = find(edge, "peekCard")
                check(card.visible && card.height === 30 && card.label === "Volume · 30%", "resting on a piece hangs its name and value under the band")
                const tray = find(edge.body, "trayItem-vpn")
                input.mouseWheel(tray, tray.width / 2, tray.height / 2, Qt.NoButton, Qt.NoModifier, 0, -120, -1)
                check(host.tray.calls.some(c => c.method === "scroll" && c.args[0] === "vpn" && c.args[1] === -1), "the wheel over a tray item scrolls it")
                const volume = find(edge.body, "chip-volume")
                input.mouseClick(volume, volume.width / 2, volume.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(edge.controlsOpen && edge.page === "volume", "the volume ring opens its card (Bar.activate)")
            }],
            // Two levels, the apps heading and Firefox, the output heading and two outputs: seven rows.
            [500, () => {
                check(edge.settled && edge.body.width === 380 && edge.body.height === 300 + 8, "the volume card is Impasto's card size")
                check(find(edge.body, "cardTitle").text === "Sound" && find(edge.body, "cardFigure").text === "30%", "the volume card's heading")
                const headphones = find(edge.body, "output-2")
                input.mouseClick(headphones, headphones.width / 2, headphones.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.audio.calls.some(c => c.method === "setDefault" && c.args[1] === "2"), "an output on the card is chosen")
                edge.activate("volume")
                check(!edge.controlsOpen, "its piece asked again closes the card (Bar.dismiss)")
                edge.activate("battery")
            }],
            [500, () => {
                check(edge.settled && edge.body.width === 380 && edge.body.height === 216 + 8, "the battery card: three facts and the profiles")
                check(find(edge.body, "cardSubtitle").text === "On battery · 4 h 15 min left", "the battery card says the state and the time left")
                const saver = find(edge.body, "tab-power-saver")
                input.mouseClick(saver, saver.width / 2, saver.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.power.calls.some(c => c.method === "setProfile" && c.args[0] === "power-saver"), "a profile on the battery card is chosen")
                edge.activate("notifications")
            }],
            [500, () => {
                check(edge.settled && edge.page === "notifications" && edge.body.height === 180 + 8, "the bell opens the kept history, a row each")
                check(find(edge.body, "notificationsCardList").count === 2, "the history lists what is kept")
                const dnd = find(edge.body, "notificationsDnd")
                input.mouseClick(dnd, dnd.width / 2, dnd.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.notifications.calls.some(c => c.method === "setDnd" && c.args[0] === true), "Do Not Disturb from the card")
                const clear = find(edge.body, "notificationsClear")
                const before = host.notifications.calls.filter(c => c.method === "dismiss").length
                input.mouseClick(clear, clear.width / 2, clear.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.notifications.calls.filter(c => c.method === "dismiss").length === before + 2, "Clear dismisses every kept one")
                edge.activate("network")
                check(edge.page === "wifi", "the network piece opens the Wi-Fi list (DetailFace's menu)")
            }],
            [450, () => {
                // DetailFace: NetworkDetail { backable: false }, at ModuleService.openSize's 420 × 500.
                check(edge.settled && edge.body.width === 420 && edge.body.height === 500 + 8, "the band's Wi-Fi list is Impasto's menu size, no tabs")
                check(!find(edge.body, "tab-wifi")?.visible && !find(edge.body, "detailBack")?.visible, "the band's Wi-Fi list has no tabs or back arrow")
                input.keyClick(Qt.Key_Tab, Qt.NoModifier, 0)
                check(edge.page === "wifi", "Tab doesn't switch the band's Wi-Fi list to another page")
                input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0)
                check(!edge.controlsOpen, "Escape still closes the band's Wi-Fi list after a Tab")
            }],
            [500, () => {
                const media = find(edge.body, "chip-media")
                input.mouseClick(media, media.width / 2, media.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(edge.controlsOpen && edge.page === "player", "the media piece opens the player")
            }],
            [500, () => {
                check(edge.settled && edge.body.width === 980 && edge.body.height === 330 + 8, "the player is Impasto's wide panel")
                check(find(edge.body, "playerLyrics").count === 4, "the player carries the lyrics")
                input.keyClick(Qt.Key_Space, Qt.NoModifier, 0)
                check(host.media.calls.some(c => c.method === "togglePlaying"), "Space plays or pauses in the player")
                input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0)
                input.mouseMove(scene, 8, scene.height / 2, 0, Qt.NoButton, Qt.NoModifier)
            }],
            [500, () => { check(!edge.glance && !edge.controlsOpen, "back at rest"); host.keybinds.appsPressed() }],
            [420, () => {
                input.mouseMove(edge.body, edge.body.width / 2, 12, 0, Qt.NoButton, Qt.NoModifier)
                input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0)
            }],
            [180, () => check(!edge.glance, "hover waits through keyboard dismissal")],
            [340, () => {
                check(edge.glance, "pointer still over the landed island receives a fresh dwell")
                input.mouseMove(scene, 8, scene.height / 2, 0, Qt.NoButton, Qt.NoModifier)
            }],
            [720, () => {
                edge.event = { id: "notification:7", kind: "notification", data: { id: 7, appName: "Mail", summary: "Lunch?",
                    body: "Noon at the usual place", actions: [{ id: "yes", label: "Yes" }, { id: "no", label: "Later" }] } }
            }],
            [420, () => {
                check(edge.settled && edge.body.width === 400 && edge.body.height === 78, "notification takes Impasto's toast shape")
                check(!edge.glance, "no glance under a notification")
                const yes = find(edge.body, "noticeTitle")
                check(yes && yes.text === "Lunch?", "notification title")
                const first = find(edge.body, "noticeButton0")
                input.mouseClick(first, first.width / 2, first.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(acts.length === 1 && acts[0][0] === "7" && acts[0][1] === "yes", "first button acts")
                edge.event = { id: "notification:8", kind: "critical", data: { id: 8, appName: "Disk", summary: "Almost full",
                    body: "", actions: [{ id: "a", label: "Open files" }, { id: "b", label: "Clean up" }, { id: "c", label: "Ignore" }] } }
            }],
            [420, () => {
                check(edge.settled && edge.body.height === 118, "long buttons go to a row underneath")
                input.mouseClick(edge.body, 60, 40, Qt.RightButton, Qt.NoModifier, 0)
                check(dismissals === 1, "right click dismisses")
                input.mouseClick(edge.body, 200, 40, Qt.LeftButton, Qt.NoModifier, 0)
                check(acts.length === 2 && acts[1][1] === "default", "a click on the row is the default action")
                edge.event = { id: "osd", kind: "osd", data: { kind: "volume", level: 0.42, muted: false } }
            }],
            [420, () => {
                check(edge.settled && edge.body.width === 260 && edge.body.height === 40, "OSD takes Impasto's capsule")
                edge.event = null
            }],
            [420, () => {
                check(edge.settled && edge.body.width === 632 && edge.body.height === 40, "back to rest")
                input.mouseClick(edge.body, edge.body.width / 2, 16, Qt.LeftButton, Qt.NoModifier, 0)
            }],
            [450, () => {
                check(edge.settled && edge.body.width === 940 && edge.body.height === 686, "controls take Impasto's panel shape")
                check(find(edge.controlsPanel, "mediaCardTitle")?.text === "AIYOU", "media block shows the track")
                check(find(edge.controlsPanel, "notificationCount")?.text === "2", "notification block counts the history")
                const wifi = find(edge.controlsPanel, "tile-wifi")
                check(find(wifi, "tileDetail")?.text === "Wireless" && wifi.active, "Wi-Fi tile shows the network")
                const wifiDisc = find(wifi, "tileDisc")
                input.mouseClick(wifiDisc, wifiDisc.width / 2, wifiDisc.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.network.calls.some(c => c.method === "setWifiEnabled" && c.args[0] === false), "Wi-Fi tile's disc turns Wi-Fi off")
                const plane = find(edge.controlsPanel, "tile-airplane")
                check(!plane.active, "airplane off while radios are on")
                check(find(edge.controlsPanel, "weatherTemperature")?.text === "24°", "weather block shows the reading")
                check(find(edge.controlsPanel, "calendarMonth")?.text === Qt.formatDate(edge.now, "MMMM"), "calendar opens on this month")
                check(!!find(edge.controlsPanel, "calendarTodayCell"), "today is marked")
                const next = find(edge.controlsPanel, "calendarNext")
                input.mouseClick(next, next.width / 2, next.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(!find(edge.controlsPanel, "calendarTodayCell") && find(edge.controlsPanel, "calendarToday").visible, "next month, with a way back to today")
                const volume = find(find(edge.controlsPanel, "controlsBlock-volume"), "sliderRowInput")
                input.mouseClick(volume, volume.width * 0.8, volume.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                const set = host.audio.calls.find(c => c.method === "setVolume")
                check(set && set.args[0] === "1" && set.args[1] > 0.6 && set.args[1] < 0.95, "volume slider sets the level")
                const out = find(edge.controlsPanel, "topButton-logout")
                input.mouseClick(out, out.width / 2, out.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(!host.power.calls.some(c => c.method === "logout"), "log out arms first")
            }],
            [200, () => {
                const out = find(edge.controlsPanel, "topButton-logout")
                input.mouseClick(out, out.width / 2, out.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.power.calls.some(c => c.method === "logout") && !edge.controlsOpen, "second click logs out and closes")
                input.mouseClick(edge.body, edge.body.width / 2, 16, Qt.LeftButton, Qt.NoModifier, 0)
            }],
            [450, () => {
                const clear = find(edge.controlsPanel, "notificationClear")
                const before = host.notifications.calls.filter(c => c.method === "dismiss").length
                input.mouseClick(clear, clear.width / 2, clear.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.notifications.calls.filter(c => c.method === "dismiss").length === before + 2, "Clear dismisses every notification")
                input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0)
                check(!edge.controlsOpen, "Escape closes controls from the panel")
            }],
            [450, () => {
                check(edge.settled && edge.body.height === 40, "controls return to rest")
                input.mouseClick(edge.body, edge.body.width / 2, 16, Qt.LeftButton, Qt.NoModifier, 0)
            }],
            [450, () => {
                const look = find(edge.controlsPanel, "controlsBlock-appearance")
                input.mouseClick(look, look.width / 2, look.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(settings.length === 1 && settings[0] === "wallpaper" && !edge.controlsOpen, "appearance opens wallpaper settings")
            }],
            [450, () => input.mouseClick(edge.body, edge.body.width / 2, 16, Qt.LeftButton, Qt.NoModifier, 0)],
            [450, () => {
                const power = find(edge.controlsPanel, "tile-power")
                input.mouseClick(power, power.width / 2, power.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(edge.page === "power" && edge.controlsOpen, "the power tile's label opens its page")
            }],
            [450, () => {
                check(edge.settled && edge.body.width === 440 && edge.body.height === 40 + 38 + 14 + 24 + 3 * 36 + 2 * 4 + 8, "power page takes its declared size")
                const saver = find(edge.body, "profile-power-saver")
                const before = host.power.calls.length
                input.mouseClick(saver, saver.width / 2, saver.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.power.calls.slice(before).some(c => c.method === "setProfile" && c.args[0] === "power-saver"), "a profile is chosen")
                const back = find(edge.body, "detailBack")
                input.mouseClick(back, back.width / 2, back.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(edge.page === "" && !!edge.controlsPanel, "back returns to the board")
            }],
            [450, () => {
                const disc = find(find(edge.controlsPanel, "tile-power"), "tileDisc")
                const before = host.power.calls.length
                input.mouseClick(disc, disc.width / 2, disc.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(edge.page === "" && host.power.calls.slice(before).filter(c => c.method === "setProfile").length === 1, "the disc still toggles")
                const more = find(find(edge.controlsPanel, "controlsBlock-volume"), "sliderRowMore")
                input.mouseClick(more, more.width / 2, more.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(edge.page === "sound", "the volume chevron opens sound")
            }],
            [450, () => {
                const phones = find(edge.body, "output-2")
                input.mouseClick(phones, phones.width / 2, phones.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.audio.calls.some(c => c.method === "setDefault" && c.args[0] === "output" && c.args[1] === "2"), "an output is chosen")
                input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0)
                check(!edge.controlsOpen && edge.page === "", "Escape leaves from a page")
                input.mouseClick(edge.body, edge.body.width / 2, 16, Qt.LeftButton, Qt.NoModifier, 0)
            }],
            [450, () => {
                const wifi = find(edge.controlsPanel, "tile-wifi")
                input.mouseClick(wifi, wifi.width / 2, wifi.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(edge.page === "wifi", "the Wi-Fi tile's label opens its page")
            }],
            [450, () => {
                check(edge.settled && edge.body.width === 420 && edge.body.height === 500 + 28 + 14 + 8, "Wi-Fi page takes Impasto's size with the tabs")
                check(host.network.holds("scan"), "the Wi-Fi page holds the scan")
                const cafe = find(edge.body, "network-cafe")
                check(find(cafe, "entryDetail")?.text === "55% · saved", "an open saved network reads its strength")
                input.mouseClick(cafe, cafe.width / 2, cafe.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.network.calls.some(c => c.method === "connect" && c.args[0] === "cafe"), "a saved network joins on click")
                const here = find(edge.body, "network-wireless")
                input.mouseClick(here, here.width / 2, here.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.network.calls.some(c => c.method === "disconnect"), "the joined network leaves on click")
                const toggle = find(edge.body, "wifiSwitch")
                input.mouseClick(toggle, toggle.width / 2, toggle.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.network.calls.some(c => c.method === "setWifiEnabled" && c.args[0] === false), "the switch turns Wi-Fi off")
                input.keyClick(Qt.Key_Backtab, Qt.NoModifier, 0)
                check(edge.page === "bluetooth", "Shift+Tab steps to the Bluetooth tab")
            }],
            [450, () => {
                check(edge.settled && edge.body.width === 420, "Bluetooth page takes the same size")
                check(host.bluetooth.holds("scan"), "the Bluetooth page looks for devices")
                check(!host.network.holds("scan"), "leaving Wi-Fi releases its scan")
                const speaker = find(edge.body, "device-AA:03")
                input.mouseClick(speaker, speaker.width / 2, speaker.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.bluetooth.calls.some(c => c.method === "pair" && c.args[0] === "AA:03"), "a nearby device pairs on click")
                const keyboard = find(edge.body, "device-AA:02")
                input.mouseClick(keyboard, keyboard.width / 2, keyboard.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.bluetooth.calls.some(c => c.method === "connect" && c.args[0] === "AA:02"), "a paired device connects on click")
                input.mouseClick(keyboard, keyboard.width / 2, keyboard.height / 2, Qt.RightButton, Qt.NoModifier, 0)
                check(host.bluetooth.calls.some(c => c.method === "forget" && c.args[0] === "AA:02"), "a right click forgets a paired device")
                check(find(find(edge.body, "device-AA:01"), "entryDetail")?.text === "Connected · 70%", "a device shows its battery")
                const sound = find(edge.body, "tab-sound")
                input.mouseClick(sound, sound.width / 2, sound.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(edge.page === "sound", "the Sound tab opens sound")
            }],
            [450, () => {
                check(edge.settled && edge.body.width === 440 && !!find(edge.body, "tab-wifi"), "sound carries the tabs")
                input.keyClick(Qt.Key_Tab, Qt.NoModifier, 0)
                check(edge.page === "bluetooth", "Tab wraps from Sound to Bluetooth")
                const wifi = find(edge.body, "tab-wifi")
                input.mouseClick(wifi, wifi.width / 2, wifi.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
            }],
            [450, () => {
                const neighbour = find(edge.body, "network-neighbour")
                input.mouseClick(neighbour, neighbour.width / 2, neighbour.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(settings[settings.length - 1] === "wifi" && !edge.controlsOpen, "a new secured network opens Wi-Fi settings")
                check(!host.network.calls.some(c => c.method === "connect" && c.args[0] === "neighbour"), "and doesn't join without a password")
                input.mouseClick(edge.body, edge.body.width / 2, 16, Qt.LeftButton, Qt.NoModifier, 0)
            }],
            // Arranging (Impasto's right click on the board).
            [450, () => {
                const grid = find(edge.controlsPanel, "controlsGrid")
                input.mouseClick(grid, 3, 3, Qt.RightButton, Qt.NoModifier, 0)
                check(edge.controlsPanel.editing && edge.controlsOpen, "a right click on the board starts arranging")
                const media = find(edge.controlsPanel, "controlsBlock-media")
                input.mouseMove(media, media.width / 2, media.height / 2, 0, Qt.NoButton, Qt.NoModifier)
            }],
            [250, () => {
                const media = find(edge.controlsPanel, "controlsBlock-media")
                const badge = find(media, "blockRemove")
                check(badge.visible, "hovering a block shows its remove badge")
                input.mouseClick(badge, badge.width / 2, badge.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(!edge.controlsPanel.blocks.some(b => b.id === "media"), "the badge removes the block")
                const volume = find(edge.controlsPanel, "controlsBlock-volume")
                input.mousePress(volume, 20, 20, Qt.LeftButton, Qt.NoModifier, 0)
                for (let step = 1; step <= 8; step++) input.mouseMove(volume, 20 + step * 38, 20 - step * 28.5, 10, Qt.LeftButton, Qt.NoModifier)
            }],
            [100, () => {
                const landing = find(edge.controlsPanel, "controlsLanding")
                check(landing.visible && edge.controlsPanel.landing?.col === 2 && edge.controlsPanel.landing?.row === 0, "a held block lights where it lands")
                const volume = find(edge.controlsPanel, "controlsBlock-volume")
                input.mouseRelease(volume, 20, 20, Qt.LeftButton, Qt.NoModifier, 0)
                const row = edge.controlsPanel.rowOf("volume")
                check(row.col === 2 && row.row === 0, "a drop moves the block to that cell")
                const weather = find(edge.controlsPanel, "controlsBlock-weather")
                input.mouseWheel(weather, weather.width / 2, weather.height / 2, Qt.NoButton, Qt.NoModifier, 0, -120, 0)
                check(edge.controlsPanel.rowOf("weather").size === "2x3", "the wheel steps to the next size")
                check(find(edge.controlsPanel, "tile-wifi").enabled === false, "faces can't be pressed while arranging")
                input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0)
                check(!edge.controlsPanel.editing && edge.controlsOpen, "Escape leaves arranging first")
                check(!edge.tray, "the tray goes with arranging")
                edge.controlsPanel.restore()
                check(edge.controlsPanel.blocks.length === 8 && edge.controlsPanel.rowOf("volume").col === 0, "restore brings the default back")
                edge.controlsPanel.edit(true)
            }],
            // The tray under the island: drop a block on it to take it off, click or drag a tile to add one.
            [100, () => {
                check(!!edge.tray && edge.tray.visible && edge.deepest >= edge.controlsHeight + edge.tray.height, "arranging hangs the tray under the island")
                const volume = find(edge.controlsPanel, "controlsBlock-volume")
                input.mousePress(volume, 20, 20, Qt.LeftButton, Qt.NoModifier, 0)
                // In the tray's coordinates: the block moves under the pointer.
                const from = volume.mapToItem(edge.tray, 20, 20)
                for (let step = 1; step <= 8; step++) input.mouseMove(edge.tray, from.x + (40 - from.x) * step / 8, from.y + (edge.tray.height / 2 - from.y) * step / 8, 10, Qt.LeftButton, Qt.NoModifier)
            }],
            [100, () => {
                check(edge.tray.receiving, "the tray lights as a block is carried over it")
                input.mouseRelease(edge.tray, 40, edge.tray.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
            }],
            [50, () => {
                check(!edge.controlsPanel.blocks.some(b => b.id === "volume"), "a block let go on the tray is taken off")
                const tile = find(edge.tray, "trayTile-volume")
                input.mouseClick(tile, tile.width / 2, tile.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                const added = edge.controlsPanel.rowOf("volume-1")
                check(added && added.col === 0 && added.row === 3 && added.size === "2x1", "clicking a tile adds it at the first free cell")
                edge.controlsPanel.remove("media")
                const media = find(edge.tray, "trayTile-media")
                input.mousePress(media, 10, 10, Qt.LeftButton, Qt.NoModifier, 0)
                const grid = find(edge.controlsPanel, "controlsGrid")
                const goal = grid.mapToItem(media, 450, 70) // scale: media's 292 × 140 ghost centred on cell (2, 0)
                for (let step = 1; step <= 8; step++) input.mouseMove(media, 10 + (goal.x - 10) * step / 8, 10 + (goal.y - 10) * step / 8, 10, Qt.LeftButton, Qt.NoModifier)
            }],
            [100, () => {
                check(edge.controlsPanel.landing?.col === 2 && edge.controlsPanel.landing?.row === 0, "a tile carried onto the board lights where it lands")
                const media = find(edge.tray, "trayTile-media")
                const goal = find(edge.controlsPanel, "controlsGrid").mapToItem(media, 450, 70)
                input.mouseRelease(media, goal.x, goal.y, Qt.LeftButton, Qt.NoModifier, 0)
                const row = edge.controlsPanel.rowOf("media-1")
                check(row && row.col === 2 && row.row === 0, "and lands there")
                // The inspector: a click on a block, its sizes, and the toggles it carries (each click a step, so the card lays out).
                click(find(edge.controlsPanel, "controlsBlock-toggles"))
            }],
            [50, () => {
                check(edge.controlsPanel.selected === "toggles" && find(edge.controlsPanel, "blockInspector").visible, "clicking a block opens its inspector")
                click(find(edge.controlsPanel, "inspectorTile-power"))
            }],
            [50, () => {
                check(!edge.controlsPanel.rowOf("toggles").tiles.includes("power") && !find(edge.controlsPanel, "tile-power"), "unticking a toggle takes it off the block")
                click(find(edge.controlsPanel, "inspectorTile-power"))
            }],
            [50, () => {
                check(edge.controlsPanel.rowOf("toggles").tiles[5] === "power", "ticking it again puts it last")
                click(find(edge.controlsPanel, "inspectorMove-power-earlier"))
            }],
            [50, () => {
                check(edge.controlsPanel.rowOf("toggles").tiles[4] === "power" && find(edge.controlsPanel, "blockInspector").visible, "the arrow moves it earlier, and the card stays open")
                click(find(edge.controlsPanel, "inspectorSize-2x2"))
            }],
            [400, () => {
                const board = edge.controlsPanel
                check(board.rowOf("toggles").size === "2x2", "a size in the card resizes the block")
                input.mouseClick(find(board, "controlsGrid"), board.strideX / 2, board.strideY * 2.5, Qt.LeftButton, Qt.NoModifier, 0)
                check(board.selected === "" && board.editing, "a click on the ground closes the inspector")
                const restore = find(edge.tray, "trayRestore")
                input.mouseClick(restore, restore.width / 2, restore.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(!edge.controlsPanel.rowOf("media-1") && !!edge.controlsPanel.rowOf("media"), "Restore default on the tray")
                input.mouseClick(scene, 5, scene.height - 5, Qt.LeftButton, Qt.NoModifier, 0)
                check(!edge.controlsOpen && !edge.tray, "a click outside closes the panel, tray and all")
            }],
            // Quick paste: the launcher in its clipboard mode (Super+V).
            [450, () => edge.toggleClipboard()],
            [450, () => {
                check(edge.opened && edge.panel.inputField.text === "'" && edge.panel.results.length === 3 && edge.panel.results[0].kind === "clip", "Super+V opens the launcher on the clipboard")
                input.keyClick(Qt.Key_N, Qt.NoModifier, 0)
                input.keyClick(Qt.Key_O, Qt.NoModifier, 0)
                input.keyClick(Qt.Key_O, Qt.NoModifier, 0)
                check(edge.panel.results.length === 1 && edge.panel.results[0].id === "2", "typing filters the history")
                edge.panel.inputField.text = "Fi"
                check(edge.panel.results.length > 0 && edge.panel.results.every(r => r.kind !== "clip"), "without the sigil it searches apps again")
                edge.panel.inputField.text = "'noo"
                input.keyClick(Qt.Key_Return, Qt.NoModifier, 0)
                check(!edge.opened && host.clipboard.calls.some(c => c.method === "paste" && c.args[0] === "2"), "Enter pastes the pick and closes")
            }],
            [450, () => edge.toggleClipboard()],
            [450, () => {
                edge.toggleClipboard()
                check(!edge.opened, "Super+V again closes it")
            }],
            // A tray item's menu (Impasto's TrayMenuPanel).
            [450, () => {
                const vpn = find(edge.body, "trayItem-vpn")
                input.mouseClick(vpn, vpn.width / 2, vpn.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.tray.calls.some(c => c.method === "activate" && c.args[0] === "vpn") && !edge.menuOpen, "a left click activates a tray item")
                input.mouseClick(vpn, vpn.width / 2, vpn.height / 2, Qt.RightButton, Qt.NoModifier, 0)
                check(edge.menuOpen && edge.menuItem === "vpn", "a right click opens its menu")
            }],
            [450, () => {
                check(edge.settled && edge.body.width === 300 && edge.body.height === 40 + 34 + 1 + 4 + 3 * 36 - 2 + 8, "the menu takes Impasto's size") // scale: padding, header, rule, gaps, three rows, the lip
                check(find(edge.body, "trayMenuTitle").text === "VPN", "the menu is titled with the item")
                input.keyClick(Qt.Key_Down, Qt.NoModifier, 0)
                input.keyClick(Qt.Key_Down, Qt.NoModifier, 0)
                input.keyClick(Qt.Key_Return, Qt.NoModifier, 0)
                check(find(edge.body, "trayMenuTitle").text === "Servers" && !!find(edge.body, "trayEntry-1.1"), "Enter on a submenu steps into it")
                input.keyClick(Qt.Key_Left, Qt.NoModifier, 0)
                check(find(edge.body, "trayMenuTitle").text === "VPN", "Left steps back out")
                input.keyClick(Qt.Key_Down, Qt.NoModifier, 0)
                input.keyClick(Qt.Key_Down, Qt.NoModifier, 0)
                input.keyClick(Qt.Key_Right, Qt.NoModifier, 0)
                const oslo = find(edge.body, "trayEntry-1.1")
                input.mouseClick(oslo, oslo.width / 2, oslo.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(host.tray.calls.some(c => c.method === "triggerMenuItem" && c.args[0] === "vpn" && c.args[1] === "1.1") && !edge.menuOpen, "a click runs the entry and closes the menu")
            }],
            [450, () => {
                const vpn = find(edge.body, "trayItem-vpn")
                input.mouseClick(vpn, vpn.width / 2, vpn.height / 2, Qt.RightButton, Qt.NoModifier, 0)
            }],
            [450, () => {
                input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0)
                check(!edge.menuOpen, "Escape closes the menu")
            }],
            // The log-out card (Impasto's SessionPanel).
            [450, () => { edge.sessionOpen = true }],
            [450, () => {
                check(edge.settled && edge.body.width === 720 && edge.body.height === 180, "the log-out card takes Impasto's size")
                // By number: the pointer, left over the card, picks the selection too.
                input.keyClick(Qt.Key_3, Qt.NoModifier, 0)
                check(sessions.length === 0 && find(find(edge.body, "session-logout"), "sessionLabel").text === "Confirm", "a destructive action asks first")
                input.keyClick(Qt.Key_Right, Qt.NoModifier, 0)
                check(find(find(edge.body, "session-logout"), "sessionLabel").text === "Log out", "moving away disarms it")
                const lock = find(edge.body, "session-lock")
                input.mouseClick(lock, lock.width / 2, lock.height / 2, Qt.LeftButton, Qt.NoModifier, 0)
                check(sessions.join() === "lock" && !edge.sessionOpen, "a click on Lock runs it at once")
            }],
            [450, () => { edge.sessionOpen = true }],
            [450, () => {
                input.keyClick(Qt.Key_5, Qt.NoModifier, 0)
                input.keyClick(Qt.Key_5, Qt.NoModifier, 0)
                check(sessions.join() === "lock,powerOff", "5 twice shuts down")
                edge.sessionOpen = true
            }],
            [450, () => {
                input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0)
                check(!edge.sessionOpen && sessions.length === 2, "Escape closes the card")
            }],
            [450, () => host.keybinds.appsPressed()],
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
                demo.lockState.deckPlaying = true  // the steps above may have paused the fixture's music
                demo.surface = "lock"
            }],
            // The lock (Z253): the poster at rest, and awake the password strip and power keys. Motion is reduced, so the
            // wake is at its end at once.
            [50, () => {
                const face = find(scene, "fluidLock")
                check(!face.awake && find(scene, "lockKeyBrush").height === 0, "at rest the lock shows no password strip")
                Motion.reduced = false
                face.wake()
            }],
            [600, () => {
                // 0.6 s into the 1.55 s wake: the minutes are on their way to half size, 鍵 is still being brushed in.
                const halving = find(scene, "deckMinutes").transform[0].xScale, brush = find(scene, "lockKeyBrush")
                check(halving > 0.5 && halving < 1 && brush.height < brush.children[0].height, "with motion the wake runs on its curve")
                Motion.reduced = true
                find(scene, "fluidLock").rest()
            }],
            [50, () => {
                const face = find(scene, "fluidLock")
                check(!face.awake && find(scene, "lockKeyBrush").height === 0, "resting with motion reduced is at once")
                input.keyClick(Qt.Key_A, Qt.NoModifier, 0)
                check(face.awake && find(scene, "lockCells").count === 1, "a typed character wakes the lock and is one white square")
                check(find(scene, "lockKeyBrush").height > 0 && find(scene, "deckMinutes").transform[0].xScale === 0.5,
                      "awake, 鍵 is brushed in and the minutes are halved beside the hours")
                input.keyClick(Qt.Key_Return, Qt.NoModifier, 0)
                check(!demo.lockState.maskLength && find(scene, "lockCells").count === 0 && find(scene, "lockNotice").opacity === 1,
                      "a wrong password clears the squares and says so")
                const reboot = find(scene, "lockPower-reboot")
                click(reboot)
                check(reboot.latched && !host.power.calls.some(c => c.method === "reboot"), "the first press only arms restart, its key held down")
            }],
            [100, () => {
                const reboot = find(scene, "lockPower-reboot")
                click(reboot)
                check(!reboot.latched && host.power.calls.filter(c => c.method === "reboot").length === 1, "the second press dispatches once to fixture power")
                // The deck (music playing): the play key is latched down.
                const play = find(scene, "deckKey-toggle")
                check(!!find(scene, "lockDeck") && play.sunk, "with music the deck shows, play latched down")
                check(find(scene, "deckSung").text === demo.lockState.lyricLines[3].text, "the large line is the one being sung")
                harness.needleAt = find(scene, "deckNeedle").x
                let asked = 0
                const ask = () => asked++
                find(scene, "fluidLock").fieldRequested.connect(ask)
                click(play)
                find(scene, "fluidLock").fieldRequested.disconnect(ask)
                check(demo.lockState.mediaCalls.join() === "toggle" && !play.sunk, "a press on 再生 toggles and releases the latch")
                check(asked === 1, "a deck key puts the cursor back in the password field")
            }],
            [50, () => {
                const play = find(scene, "deckKey-toggle")
                click(play)
                check(demo.lockState.mediaCalls.join() === "toggle,toggle" && play.sunk, "a second press latches play again")
                click(find(scene, "deckKey-previous")); click(find(scene, "deckKey-next"))
                check(demo.lockState.mediaCalls.slice(2).join() === "previous,next", "前曲 and 次曲 ask for previous and next")
                demo.lockState.position = 56.5
            }],
            [250, () => {
                const needle = find(scene, "deckNeedle"), scale = find(scene, "deckScale")
                check(needle.x > harness.needleAt && Math.abs(needle.x + 2 - 56.5 / 214 * scale.width) < 1, "the needle moves with the position")
                check(find(scene, "deckSung").text === demo.lockState.lyricLines[4].text, "the sung line follows the position")
                // Without music, at rest.
                demo.lockState.hasMusic = false
                demo.lockState.rejectionMs = -1
                input.keyClick(Qt.Key_Escape, Qt.NoModifier, 0)
            }],
            [100, () => {
                const face = find(scene, "fluidLock"), season = find(scene, "lockSeason")
                check(!face.awake && season.visible && !find(scene, "lockDeck").music && !find(scene, "deckKey-toggle").visible,
                      "without music the poster rests with no deck and the season as its headline")
                check(find(scene, "lockDeck").season.kanji.length >= 2 && find(scene, "lockBattery").text === "Battery 80%",
                      "the season comes from the calendar and the battery reads at the foot")
                click(season)
                check(find(scene, "lockSeasonMeaning").opacity === 1 && !face.awake, "clicking the season shows its meaning and doesn't wake")
                click(season)
                check(find(scene, "lockSeasonMeaning").opacity === 0, "a second click hides it")
                demo.lockState.hasMusic = true
                demo.surface = ""
                demo.docked = true
            }],
            // The dock (Z250), on the fixture's pins, apps and windows. Motion is still reduced from the step above.
            [100, () => {
                dock = find(scene, "dock")
                check(dock.items.map(i => i.key).join() === "firefox,org.gnome.Nautilus,kitty,music", "the dock shows the core's pins in order, then running apps")
                check(find(scene, "dockDots-firefox").shown === 2 && find(scene, "dockDots-music").shown === 1
                      && !find(scene, "dockDots-kitty").visible, "a dot per window, none for a closed pin")
                check(find(scene, "dockDivider").visible, "a divider between pinned and running apps")
                const launches = calls(host.apps, "launch")
                click(find(scene, "dock-kitty"))
                check(calls(host.apps, "launch") === launches + 1 && last(host.apps.calls, 1).args[0] === "kitty", "a closed pin launches through the launcher")
                const focuses = calls(host.workspaces, "focusWindow")
                click(find(scene, "dock-firefox"))
                check(calls(host.workspaces, "focusWindow") === focuses + 1 && last(host.workspaces.calls, 1).args[0] === "library"
                      && last(host.workspaces.calls, 2).args[0] === "4", "a click on the app in front brings its next window, on its workspace")
                const firefox = find(scene, "dock-firefox")
                input.mouseMove(firefox, firefox.width / 2, firefox.height / 2, 0, Qt.NoButton, Qt.NoModifier)
                check(dock.swell === 1 && Math.max(...dock.gains) > 0.6, "the icons under the pointer swell")
                rightClick(find(scene, "dock-music"))
            }],
            [50, () => {
                check(!!find(scene, "dockMenu") && !!find(scene, "dockWindow-album"), "a right click opens the app's menu with its windows")
                const pins = dock.pins.length
                click(find(scene, "dockMenu-pin"))
                check(dock.pins.length === pins + 1 && last(dock.pins, 1) === "music" && !find(scene, "dockMenu"), "Keep in the dock pins it at the end and closes the menu")
                rightClick(find(scene, "dock-firefox"))
            }],
            [50, () => {
                const closes = calls(host.workspaces, "closeWindow")
                click(find(scene, "dockMenu-close"))
                check(calls(host.workspaces, "closeWindow") === closes + 2, "Close all windows closes each of them")
                // Drag the browser two places on, with the lift instead of the swell so the grab point stays put.
                dock.magnify = false
                const from = dock.mapFromItem(find(scene, "dock-firefox"), dock.m.icon / 2, dock.m.icon / 2)
                const moves = demo.core.dockCalls.length
                input.mousePress(dock, from.x, from.y, Qt.LeftButton, Qt.NoModifier, 0)
                for (let step = 1; step <= 8; step++) input.mouseMove(dock, from.x + step * 13, from.y, 0, Qt.LeftButton, Qt.NoModifier)
                input.mouseRelease(dock, from.x + 104, from.y, Qt.LeftButton, Qt.NoModifier, 0)
                check(demo.core.dockCalls.length === moves + 1 && last(demo.core.dockCalls, 1).join() === "dock.move,firefox,2"
                      && dock.pins.join() === "org.gnome.Nautilus,kitty,firefox,music", "a drag reorders the pins and the core keeps the order")
                dock.magnify = true
                host.workspaces.windows = host.workspaces.windows.concat([{id:"film", title:"Film", appId:"music", workspaceId:"5", monitor:"fixture", focused:false, fullscreen:true}])
                check(!dock.shown && !find(scene, "dockShelf").visible && find(scene, "dockHit").width === 0, "a fullscreen window on its screen sends the dock away")
                host.workspaces.windows = host.workspaces.windows.filter(w => w.id !== "film")
                check(dock.shown, "and it comes back when the window goes")
                input.mouseMove(scene, 2, 2, 0, Qt.NoButton, Qt.NoModifier)
                dock.autohide = true
            }],
            [400, () => {
                check(dock.slide === 1 && find(scene, "dockShelf").y >= dock.height && find(scene, "dockSliver").height === dock.m.reveal, "autohide slides it off and leaves the edge strip")
                input.mouseMove(dock, dock.width / 2, dock.height - 2, 0, Qt.NoButton, Qt.NoModifier)
            }],
            [50, () => {
                check(dock.slide === 0, "the edge strip brings it back")
                dock.autohide = false
                const opened = edge.opened
                click(find(scene, "dockLauncher"))
                check(edge.opened !== opened, "the launcher button opens the island's launcher")
                console.log("FLUID_DONE"); Qt.quit()
            }]
        ]
        next()
    }
    property var dock
    function last(list, back) { return list[list.length - back] }
    function calls(domain, method) { return domain.calls.filter(c => c.method === method).length }
    function rightClick(item) { input.mouseClick(item, item.width / 2, item.height / 2, Qt.RightButton, Qt.NoModifier, 0) }
    // The dock's captures: at rest, hovered, its menu, a drag held halfway, hidden (Z250).
    function poseDock() {
        Qt.callLater(() => {
            const dock = find(scene, "dock")
            const browser = find(scene, "dock-firefox")
            const at = dock.mapFromItem(browser, browser.width / 2, browser.height / 2)
            if (demo.mode === "dockhover") input.mouseMove(dock, at.x, at.y, 0, Qt.NoButton, Qt.NoModifier)
            if (demo.mode === "dockmenu") rightClick(browser)
            if (demo.mode === "dockdrag") {
                input.mousePress(dock, at.x, at.y, Qt.LeftButton, Qt.NoModifier, 0)
                for (let step = 1; step <= 6; step++) input.mouseMove(dock, at.x + step * 13, at.y - step, 0, Qt.LeftButton, Qt.NoModifier)
            }
            if (demo.mode === "dockhidden") dock.autohide = true
        })
        settle.start()
    }
    function click(item) { input.mouseClick(item, item.width / 2, item.height / 2, Qt.LeftButton, Qt.NoModifier, 0) }
    function next() { if (steps.length) { tick.interval = steps[0][0]; tick.start() } }
    Timer { id: tick; onTriggered: { steps.shift()[1](); next() } }
}
