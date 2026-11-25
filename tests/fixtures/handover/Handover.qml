import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.core.client
import qs.view.cues
import qs.view.shell
import qs.view.ui
// The panel's persistent parts (header, index ribbon, footer, command line), frame by frame, through each hand-over,
// slowed 4x: a keyboard step, Settings open and closed, a click switch, the orbit open and closed. tests/test_handover.py
// checks that none of them jumps while it's visible or pops in or out (UI_CRAFT: what persists stays put).
Scope {
    id: root
    CoreClient { id: core }
    FixtureAdapter { id: fixture }
    ShellContext { id: context; panelOpen: true; core: core }
    Component.onCompleted: { Host.adapter = fixture; Design.source = fixture.palette; Design.form = Quickshell.env("FORM") || "angular"; }
    FloatingWindow {
        id: win
        implicitWidth: 1360; implicitHeight: 860; visible: true
        Shell { id: dashboard; anchors.fill: parent; host: fixture; shell: context; core: core }
    }
    function find(item, name) {
        if (!item) return null;
        if (item.objectName === name) return item;
        for (const c of item.children ?? []) { const f = find(c, name); if (f) return f; }
        return null;
    }
    function effectiveOpacity(item) { let o = 1; for (let i = item; i; i = i.parent) { o *= i.opacity; if (!i.visible) return 0; } return o; }
    property string phase: "settle"
    property double t0: Date.now()
    FrameAnimation {
        running: true
        onTriggered: {
            const row = [root.phase, Date.now() - root.t0];
            for (const name of ["panelHeader", "indexRibbon", "panelFooter"]) {
                const it = root.find(dashboard, name);
                if (!it) { row.push(name + ":-"); continue; }
                const p = it.mapToItem(null, 0, 0);
                row.push(name + ":" + [p.x, p.y, it.width, it.height, root.effectiveOpacity(it)].map(v => Math.round(v * 100) / 100).join(","));
            }
            const cl = dashboard.commandLine; const q = cl.mapToItem(null, 0, 0);
            row.push("cmdline:" + [q.x, q.y, cl.width, cl.height, root.effectiveOpacity(cl)].map(v => Math.round(v * 100) / 100).join(","));
            console.log("HO", row.join(" "));
        }
    }
    property var steps: [
        [1200, "keystep", () => dashboard.navigate("media", "key")],
        [1500, "settings-open", () => dashboard.openSettings("palette")],
        [1800, "settings-close", () => { dashboard.preferencesOpen = false; }],
        [1500, "click-switch", () => dashboard.navigate("tasks")],
        [5000, "orbit-open", () => dashboard.toggleOrbit()],
        [2500, "orbit-close", () => dashboard.toggleOrbit()],
        [2500, "done", () => Qt.quit()]
    ]
    property int at: 0
    Timer {
        id: tick; interval: 1500; running: true
        onTriggered: {
            Motion.timeScale = 4;
            const s = root.steps[root.at++];
            root.phase = s[1]; root.t0 = Date.now(); s[2]();
            if (root.at < root.steps.length) { interval = s[0]; restart(); }
        }
    }
}
