//@ pragma IconTheme Papirus
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.view.contract
import qs.core.client
import qs.view.cues
import qs.view.ui
import qs.view.lock as Lock
import qs.view.fluid.impasto.dock as Shelf
import qs.view.fluid.impasto as Impasto

ShellRoot {
    id: demo
    readonly property string output: Quickshell.env("FLUID_OUTPUT") || ""
    readonly property string mode: Quickshell.env("FLUID_MODE") || "playing"
    property bool configured: false
    property string surface: mode === "lock" || mode === "lock-deck" ? "lock" : ""
    readonly property alias lockState: lockFixture
    property bool playing: mode !== "paused"
    // The dock's modes draw the dock over the desktop (Z250); `check` turns it on at its step.
    property bool docked: mode.startsWith("dock")
    readonly property var core: fixtureCore
    readonly property bool reference: Quickshell.env("FLUID_UPSTREAM") === "1"
    readonly property var rows: [
        {name:"Browser", description:"Web browser", kind:"app", id:"browser"},
        {name:"Calendar", description:"Dates and events", kind:"app", id:"calendar"},
        {name:"Files", description:"File manager", kind:"app", id:"files"},
        {name:"Music", description:"Music library", kind:"app", id:"music"},
        {name:"Settings", description:"Desktop preferences", kind:"app", id:"settings"},
        {name:"Terminal", description:"Terminal emulator", kind:"app", id:"terminal"}
    ]
    readonly property var palette: ({background:"#000000", surface:"#000000", surfaceRaised:"#191a1c",
        text:"#f0f3f6", textMuted:"#aabaca", line:"#2a2c30", accent:"#303642", highlight:"#b2bac7",
        success:"#32d74b", warm:"#ffb440", danger:"#ff453a", islandBackground:"#000000"})
    Component.onCompleted: {
        Design.selection = palette; Design.form = "fluid"
        Motion.reduced = mode === "reduced"; Motion.overdrive = mode === "overdrive"
        configured = true
    }
    CoreClient {
        id: fixtureCore
        path: ""
        dockData: ({pins: ["firefox", "org.gnome.Nautilus", "kitty"]})
        property var dockCalls: []
        function request(op, args, callback) {
            if (op === "launcher.query") {
                const line = args.text.toLowerCase()
                callback(true, {rows:demo.rows.filter(row => row.name.toLowerCase().includes(line))})
            } else if (op === "launcher.launch") callback(true, {id:args.id})
            else if (op.startsWith("dock.")) {
                // core/dock.py's rules, enough for the preview: the topic's event first, then the reply.
                let pins = dockData.pins.filter(pin => pin !== args.id)
                if (op === "dock.pin") pins = dockData.pins.includes(args.id) ? dockData.pins : dockData.pins.concat([args.id])
                if (op === "dock.move") pins.splice(args.to, 0, args.id)
                dockCalls = dockCalls.concat([[op, args.id, args.to ?? -1]])
                dockData = {pins: pins}
                callback(true, dockData)
            } else callback(false, {message:"Unavailable in fixture"})
        }
    }
    HostAdapter {
        id: fixture
        property int sample: 0
        Timer {
            interval: 75; repeat: true
            running: demo.playing && fixture.media.holds("spectrum") && (demo.output === "" || demo.mode === "overdrive")
            onTriggered: fixture.sample++
        }
        media: MediaDomain {
            active: demo.mode === "clock" ? null : ({title:"AIYOU",artist:"Eve",length:238,playing:demo.playing,
                canToggle:true,canNext:true,canPrevious:true,artUrl:Qt.resolvedUrl("label.png").toString()})
            position: 11; recordCalls: true
            spectrum: Array.from({length:56}, (_, i) => {
                const x = i / 55
                const envelope = Math.min(1, Math.max(0, Math.min(x - 0.05, 0.95 - x) * 8))
                return envelope * (0.16 + 0.7 * Math.pow(Math.abs(Math.sin(i * 1.83 + fixture.sample / 3) * Math.cos(i / 6)), 1.7))
            })
            function togglePlaying() { record("togglePlaying", []); demo.playing = !demo.playing }
        }
        system.cpu: ({available:true, usage:0.13})
        system.memory: ({available:true, total:100, used:77})
        power.battery: ({available:true, level:0.80, charging:false, pluggedIn:false, full:false, watts:7.8, energy:41.2, capacity:51.5, health:91, secondsLeft:15300})
        network.connected: true; network.kind: "wifi"; network.name: "Wireless"
        network.available: true; network.wifiEnabled: true; network.recordCalls: true
        bluetooth.available: true; bluetooth.enabled: true; bluetooth.recordCalls: true
        network.networks: [{id:"wireless", ssid:"Wireless", strength:0.82, secured:true, known:true, connected:true},
                           {id:"cafe", ssid:"Corner Café", strength:0.55, secured:false, known:true, connected:false},
                           {id:"neighbour", ssid:"Neighbour 5G", strength:0.3, secured:true, known:false, connected:false}]
        bluetooth.devices: [{id:"AA:01", name:"Headphones", kind:"headphones", connected:true, paired:true, battery:0.7},
                            {id:"AA:02", name:"Keyboard", kind:"keyboard", connected:false, paired:true, battery:-1}]
        bluetooth.nearby: [{id:"AA:03", name:"Speaker", kind:"speaker", connected:false, paired:false, battery:-1}]
        power.profiles: ["power-saver", "balanced", "performance"]; power.profile: "balanced"
        notifications.available: true
        weather.available: true; weather.current: ({icon:"cloud", tempC:24})
        workspaces.workspaces: [1,2,3,4,5].map(i => ({id:String(i), monitor:"fixture", active:i===5})); workspaces.recordCalls: true
        // The dock's apps and windows (Z250), in the adapters' shapes: ids as Quickshell's DesktopEntries give them.
        apps.entries: [
            {id:"firefox", name:"Browser", icon:Quickshell.iconPath("web-browser", true), exec:"firefox %u"},
            {id:"org.gnome.Nautilus", name:"Files", icon:Quickshell.iconPath("system-file-manager", true), exec:"nautilus --new-window"},
            {id:"kitty", name:"Terminal", icon:Quickshell.iconPath("utilities-terminal", true), exec:"kitty"},
            {id:"music", name:"Music", icon:Quickshell.iconPath("multimedia-player", true), exec:"music"}
        ]
        workspaces.windows: [
            {id:"manual", title:"Reference manual", appId:"firefox", workspaceId:"2", monitor:"fixture", focused:true, fullscreen:false},
            {id:"library", title:"Library", appId:"firefox", workspaceId:"4", monitor:"fixture", focused:false, fullscreen:false},
            {id:"album", title:"Album queue", appId:"music", workspaceId:"3", monitor:"fixture", focused:false, fullscreen:false}
        ]
        tray.items: [{id:"vpn", title:"VPN", glyph:"󰌾", hasMenu:true}, {id:"steam", title:"Steam", glyph:"󰓓", hasMenu:true}]
        tray.recordCalls: true
        clipboard.available: true; clipboard.recordCalls: true; clipboard.loaded: true
        clipboard.entries: [{id:"2", text:"Noon at the usual place", isImage:false, pinned:true},
                            {id:"1", text:"https://example.org/fluid", isImage:false}, {id:"0", text:"", isImage:true}]
        // TrayDomain.menuEntries under the menus lease (the island window holds it live).
        tray.menuEntries: tray.holds("menus") ? [{id:"0", label:"Connected", enabled:true, checked:true},
            {id:"1", label:"Servers", enabled:true, children:[{id:"1.0", label:"Zurich", enabled:true}, {id:"1.1", label:"Oslo", enabled:true}]},
            {id:"2", label:"Quit", enabled:true}] : []
        audio.output: ({id:"1", name:"Speakers", volume:0.30, muted:false})
        audio.input: ({id:"3", name:"Built-in microphone", volume:0.55, muted:true})
        audio.outputs: [{id:"1", name:"Speakers", isDefault:true}, {id:"2", name:"Headphones", isDefault:false}]
        audio.inputs: [{id:"3", name:"Built-in microphone", isDefault:true}]
        audio.streams: [{id:"9", app:"Firefox", volume:0.8, muted:false}]
        audio.recordCalls: true
        power.brightness: ({available:true, level:0.62})
        power.recordCalls: true
        notifications.recordCalls: true
        notifications.items: [
            {id:"n1", appName:"Mail", summary:"Lunch tomorrow?", body:"Noon at the usual place", urgency:"normal"},
            {id:"n2", appName:"Disk", summary:"Almost full", body:"12 GB left", urgency:"critical"}]
        lyrics.status: "ok"; lyrics.trackKey: "fixture"; lyrics.currentKey: "fixture"
        lyrics.lines: [{time:0,text:"Through the quiet"}, {time:8,text:"Across the water"}, {time:16,text:"Turn toward the light"}, {time:24,text:"Over the horizon"}]
        apps.entries: [
            {id:"firefox.desktop", name:"Browser", icon:"web-browser"},
            {id:"org.gnome.Nautilus.desktop", name:"Files", icon:"system-file-manager"},
            {id:"kitty.desktop", name:"Terminal", icon:"utilities-terminal"},
            {id:"music.desktop", name:"Music", icon:"multimedia-player"}
        ]
        workspaces.windows: [
            {id:"manual", title:"Reference manual", appId:"firefox", workspaceId:2, focused:true},
            {id:"library", title:"Library", appId:"firefox", workspaceId:4, focused:false},
            {id:"album", title:"Album queue", appId:"music", workspaceId:3, focused:false}
        ]
        workspaces.recordCalls: true
        apps.recordCalls: true
    }
    // Only shared display state and inert actions. There is no session lock or PAM in this fixture.
    QtObject {
        id: lockFixture
        readonly property string userName: "Guest"
        readonly property var host: fixture
        readonly property bool locked: true
        readonly property bool leaving: false
        property int maskLength: 0
        property int attempts: 0
        property real rejectionMs: -1
        property string notice: ""
        readonly property string wallpaper: decodeURIComponent((Quickshell.env("FLUID_WALLPAPER") || "").replace(/^file:\/\//, ""))
        readonly property real batteryFraction: fixture.power.battery.level
        // Music, except in mode "lock" (the face with nothing playing). Placeholder song and lines from docs/design/lock-deck.
        property bool deckPlaying: demo.playing
        property real position: 52
        property var mediaCalls: []
        readonly property var track: demo.mode === "lock" ? null : ({title:"Porch Light", artist:"The Quiet Hours", length:214,
            playing:deckPlaying, canToggle:true, canPrevious:true, canNext:true, artUrl:Qt.resolvedUrl("deck-cover.png").toString()})
        readonly property var lyricClock: QtObject { function now() { return lockFixture.position } }
        readonly property var lyricLines: [
            {time:38, text:"the moths kept better time than us"},
            {time:42.2, text:"夜の端で　まだ灯りが揺れている"},
            {time:46.4, text:"誰もいない交差点に　信号だけが歌う"},
            {time:50.6, text:"君の名前を　数えるように息をする"},
            {time:54.8, text:"I count the quiet like a heartbeat", words:[{time:54.8, text:"I"}, {time:55.2, text:"count"},
                {time:55.8, text:"the"}, {time:56.1, text:"quiet"}, {time:57, text:"like"}, {time:57.5, text:"a"}, {time:57.8, text:"heartbeat"}]},
            {time:59, text:"and every number lands in place"},
            {time:63.2, text:"高い窓から　街が小さく瞬いた"},
            {time:67.4, text:"the minutes holding still for you"}
        ]
        readonly property int lyricIndex: lyricLines.reduce((found, line, i) => line.time <= position ? i : found, -1)
        readonly property string lyric: lyricIndex >= 0 ? lyricLines[lyricIndex].text : ""
        function typing(length) { maskLength = length; if (length) rejectionMs = -1 }
        function submit(secret) { if (secret) { attempts++; rejectionMs = 0 } }
        function media(action) { mediaCalls = mediaCalls.concat([action]); if (action === "toggle") deckPlaying = !deckPlaying }
        function power(action) { fixture.power[action === "poweroff" ? "powerOff" : action]() }
    }
    Window {
        id: win
        width: Number(Quickshell.env("FLUID_WIDTH") || 1920); height: Number(Quickshell.env("FLUID_HEIGHT") || 1080)
        flags: Qt.Window | Qt.FramelessWindowHint
        visible: true; title: "Fluid · Impasto fixture"; color: "#e4eaf0"
        Item {
            id: scene
            anchors.fill: parent
            Rectangle { anchors.fill: parent; color: win.color }
            Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; source: Quickshell.env("FLUID_WALLPAPER") || "" }
            Impasto.Desktop {
                id: desktop
                anchors.fill: parent; host: fixture; now: new Date(2026,9,26,15,52)
                batteryEstimate: "1 h 45 min left"; energy: "20.8 W · 36.4 Wh"
                usageReading: "4 h 47 min"; usageNote: "Browser · 2 h 13 min"; week: [0,0,0,0,0,0,0.76]
            }
            MouseArea {
                // As the real bar's focus grab (IslandWindow): a click outside closes the launcher or the controls.
                anchors.fill: parent; enabled: edge.expanded
                // A press its handlers let through (the tray's Restore) is still inside, as the grab sees it.
                function inside(item, mouse) { const at = item ? item.mapFromItem(this, mouse.x, mouse.y) : null; return !!at && item.contains(at) }
                onClicked: mouse => { if (inside(edge.body, mouse) || inside(edge.tray, mouse)) return; edge.opened = false; edge.controlsOpen = false; edge.sessionClosed(); edge.menuClosed() }
            }
            Impasto.Island { id: edge; width: parent.width; height: implicitHeight; core: fixtureCore; host: fixture; now: desktop.now }
            Loader {
                id: dockLoader
                active: demo.docked
                anchors.fill: parent
                sourceComponent: Shelf.Dock { objectName: "dock"; host: fixture; core: fixtureCore; screenName: "fixture"; onLauncherRequested: edge.toggle() }
            }
            Loader {
                active: demo.configured && demo.surface === "lock"
                anchors.fill: parent
                focus: active
                sourceComponent: Lock.LockScreen { lock: lockFixture }
                onLoaded: item.field.forceActiveFocus()
            }
            // Upstream's wrapper (upstream.py) toggles its own island from the same key.
            Connections { target: fixture.keybinds; enabled: !demo.reference; function onAppsPressed() { edge.toggle() } }
            Shortcut { sequence: "Ctrl+Space"; onActivated: fixture.keybinds.appsPressed() }
            Shortcut { sequence: "Ctrl+P"; onActivated: fixture.media.togglePlaying() }
            Shortcut { sequence: "Ctrl+R"; onActivated: Motion.reduced = !Motion.reduced }
            Shortcut { sequence: "Ctrl+D"; onActivated: Motion.overdrive = !Motion.overdrive }
            Loader {
                anchors.fill: parent
                active: demo.output !== ""
                source: "Capture.qml"
                onLoaded: { item.start(scene, edge, fixture, demo) }
            }
        }
    }
}
