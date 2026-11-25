import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.core.client
import qs.view.cues as Cues
import qs.view.shell
import qs.view.ui

// Rough days (POLISH_PLAN P2.4, audit G7): rooms on the data real life brings, not the fixture's tidy sample: long
// names, nothing at all, many items, offline, no album art. tools/catalogue.py --rough runs this once per form
// (CATALOGUE: {form, colors, out}); each case is one PNG. Small at first, growing per room. Synthetic data only.
Scope {
    id: root
    readonly property var job: JSON.parse(Quickshell.env("CATALOGUE") || "{}")
    readonly property string long: "An Extraordinarily Long Synthetic Name That Keeps On Going Well Past Its Room"
    function hoursAgo(h: real): double { return Date.now() - h * 3600000; }
    function player(title: string, artist: string): var {
        return { id: "org.mpris.MediaPlayer2.synthetic", identity: "Synthetic Player", desktopEntry: "synthetic",
            title: title, artist: artist, album: root.long, artUrl: "", length: 3600, playing: true,
            canToggle: true, canNext: true, canPrevious: true, canSeek: true, canRaise: false,
            shuffle: false, shuffleSupported: true, loop: "none", loopSupported: true };
    }
    // Each case: the room, a name, and what it does to the fixture (it sets every field it relies on).
    readonly property var cases: [
        { room: "media", name: "media-long-no-art", apply: () => {
            const p = player(root.long, root.long + " feat. Another Very Long Name");
            fixture.media.players = [p]; fixture.media.active = p; fixture.media.position = 1800; } },
        { room: "media", name: "media-nothing-playing", apply: () => {
            fixture.media.players = []; fixture.media.active = null; fixture.media.position = 0; } },
        { room: "notifications", name: "inbox-many-long", apply: () => {
            const items = [];
            for (let i = 0; i < 30; i++)
                items.push({ id: "r" + i, appName: (i % 3 ? "Synthetic App " + i : root.long), summary: (i % 2 ? root.long : "Notice " + i),
                    body: root.long, time: root.hoursAgo(i * 0.7), urgency: ["low", "normal", "critical"][i % 3],
                    read: i % 4 === 0, hasActions: false });
            fixture.notifications.items = items; fixture.notifications.unread = items.filter(n => !n.read).length; } },
        { room: "notifications", name: "inbox-empty", apply: () => {
            fixture.notifications.items = []; fixture.notifications.unread = 0; } },
        { room: "devices", name: "devices-offline", apply: () => {
            fixture.network.connected = false; fixture.network.wifiEnabled = false; fixture.network.name = "";
            fixture.network.networks = []; fixture.bluetooth.enabled = false; fixture.bluetooth.devices = []; } },
        { room: "devices", name: "devices-long-names", apply: () => {
            fixture.network.wifiEnabled = true; fixture.network.connected = true; fixture.network.kind = "wifi";
            fixture.network.name = "SYNTHETIC-" + root.long.toUpperCase().replace(/ /g, "-");
            fixture.bluetooth.enabled = true;
            fixture.bluetooth.devices = [0, 1, 2, 3].map(i => ({ id: "00:00:5E:00:53:1" + i, name: root.long + " " + i,
                kind: "headphones", connected: true, paired: true, trusted: true, battery: 0.2 * i })); } },
        { room: "workspaces", name: "workspaces-many", apply: () => {
            const spaces = [], windows = [];
            for (let w = 1; w <= 10; w++) {
                spaces.push({ id: String(w), name: String(w), monitor: "FIXTURE-1", active: w === 1, windowCount: 3 });
                for (let k = 0; k < 3; k++)
                    windows.push({ id: "0xr" + w + k, title: root.long, appId: "synthetic-" + k, workspaceId: String(w),
                        monitor: "FIXTURE-1", x: 640 * k, y: 48, width: 640, height: 1032, floating: false,
                        fullscreen: false, focused: w === 1 && k === 0 });
            }
            fixture.workspaces.workspaces = spaces; fixture.workspaces.windows = windows; } }
    ]

    CoreClient { id: core }
    FixtureAdapter { id: fixture }
    ShellContext { id: context; panelOpen: true; core: core }
    Component.onCompleted: {
        fixture.palette.colors = root.job.colors ?? {};
        Host.adapter = fixture;
        Design.source = fixture.palette;
        Design.form = root.job.form ?? "angular";
    }
    FloatingWindow {
        implicitWidth: 1360; implicitHeight: 860; visible: true
        color: "#40464d" // a neutral stand-in for the wallpaper behind the translucent panel
        Item {
            id: frame
            anchors.fill: parent
            Rectangle { anchors.fill: parent; color: Design.background; opacity: Design.panelOpacity }
            Shell { id: dashboard; anchors.fill: parent; host: fixture; shell: context; core: core }
        }
    }
    property int at: -1
    Timer {
        id: tick
        interval: 900
        running: true
        onTriggered: {
            if (root.at >= 0) {
                const name = root.cases[root.at].name;
                frame.grabToImage(result => {
                    console.log("CATALOGUE_ROUGH", name, result.saveToFile(root.job.out + "/" + name + ".png"));
                    root.next();
                });
                return;
            }
            root.next();
        }
    }
    function next(): void {
        at++;
        if (at >= cases.length) { console.log("CATALOGUE_DONE"); Qt.quit(); return; }
        // A case that throws is logged (as the error it is) and the rest still run.
        try { cases[at].apply(); } catch (error) { console.warn("ROUGH_CASE_ERROR", cases[at].name, String(error)); }
        dashboard.navigate(cases[at].room);
        dashboard.orbitTransfer.settle();
        tick.restart();
    }
}
