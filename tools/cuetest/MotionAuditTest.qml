import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.core.client
import qs.view.cues
import qs.view.shell
import qs.view.ui as Fart

// The motion audit's measurement (docs/audits/motion-2026-11-30.md): the real Shell on the fixture, in both forms,
// walked four ways: normal, reduced motion, with its window hidden, and in Overdrive. Every name that reaches
// Motion.activeNames is timed from its own begin/end, so durations are measured, not read from the source.
// Prints AUDIT_PASS <json> per pass and AUDIT_ENDPOINT lines for any cue that settled off its target.
// Run: python3 tools/cuetest.py MotionAuditTest.qml
Scope {
    id: root
    readonly property var pages: ["home", "media", "performance", "workspaces", "devices", "tasks", "timers", "clipboard", "notifications"]
    function after(ms, fn) {
        const timer = Qt.createQmlObject("import QtQuick; Timer {}", root);
        timer.interval = ms;
        timer.triggered.connect(() => { timer.destroy(); fn(); });
        timer.start();
    }
    // Settled (finite cues only: idle loops run by design in Overdrive), or 5 s at most (a hidden window may hold
    // a room's incubation back).
    function untilIdle(fn) {
        const t0 = Date.now();
        const poll = () => {
            const busy = Motion.activeNames.some(n => !n.startsWith("idle.") && n !== "digits.roll" && n !== "overdrive.drive")
                || dashboard.loadedPage !== dashboard.currentPage;
            busy && Date.now() - t0 < 5000 ? after(10, poll) : fn();
        };
        poll();
    }
    function walk(item, out, seen) {
        if (!item || seen.has(item)) return;
        seen.add(item);
        out.push(item);
        for (const child of [...(item.children ?? []), ...(item.resources ?? [])])
            walk(child, out, seen);
        // Appear's cue, and other cues held as properties.
        if (item.cue && item.cue.retarget) walk(item.cue, out, seen);
    }
    function cues() {
        const all = [];
        walk(dashboard, all, new Set());
        return all.filter(o => typeof o.retarget === "function" && o.target !== undefined && o.value !== undefined);
    }
    function pulses() {
        const all = [];
        walk(dashboard, all, new Set());
        return all.filter(o => typeof o.trigger === "function" && o.rising !== undefined && !o.repeat);
    }
    // Every cue at its target, every one-shot pulse at rest.
    function offTarget(where) {
        const off = [];
        for (const c of cues())
            if (Math.abs(c.value - c.target) > 1e-6) off.push({ name: c.name, value: c.value, target: c.target, where: where });
        for (const p of pulses())
            if (p.value > 1e-6) off.push({ name: p.name, value: p.value, target: 0, where: where });
        return off;
    }

    // The clock: every begin/end of every name, per pass.
    property var stats: ({})
    property var openRuns: ({})
    property var lastNames: []
    property string pass: ""
    Connections {
        target: Motion
        function onActiveNamesChanged() {
            const now = Date.now();
            const count = list => list.reduce((m, n) => (m[n] = (m[n] ?? 0) + 1, m), {});
            const before = count(root.lastNames), after = count(Motion.activeNames);
            for (const n of new Set([...Object.keys(before), ...Object.keys(after)])) {
                const d = (after[n] ?? 0) - (before[n] ?? 0);
                for (let i = 0; i < d; i++)
                    (root.openRuns[n] = root.openRuns[n] ?? []).push(now);
                for (let i = 0; i < -d; i++) {
                    const t = (root.openRuns[n] ?? []).shift();
                    if (t === undefined) continue;
                    const s = root.stats[n] = root.stats[n] ?? { runs: 0, total: 0, max: 0 };
                    s.runs++;
                    s.total += now - t;
                    s.max = Math.max(s.max, now - t);
                }
            }
            root.lastNames = Motion.activeNames.slice();
        }
    }
    function begin(name) {
        stats = {};
        openRuns = {};
        lastNames = Motion.activeNames.slice();
        pass = name;
    }
    function finish(extra) {
        const still = {};
        const now = Date.now();
        for (const n in openRuns)
            for (const t of openRuns[n]) still[n] = now - t;
        console.log("AUDIT_PASS " + JSON.stringify(Object.assign({ pass: pass, stats: stats, stillRunning: still }, extra ?? {})));
    }

    // One walk: every room, the orbit open and shut, a room switch through the orbit; then `rest` ms with nothing
    // happening. Endpoint checks after every step.
    function tour(done) {
        const off = [];
        const step = i => {
            if (i === root.pages.length) {
                dashboard.toggleOrbit();
                root.untilIdle(() => {
                    off.push(...root.offTarget("orbit open"));
                    dashboard.escapeKey();
                    root.untilIdle(() => {
                        off.push(...root.offTarget("orbit closed"));
                        dashboard.navigate("home");
                        root.untilIdle(() => done(off));
                    });
                });
                return;
            }
            dashboard.navigate(root.pages[i]);
            root.untilIdle(() => {
                off.push(...root.offTarget(root.pages[i]));
                root.after(30, () => step(i + 1));
            });
        };
        step(0);
    }
    // Nothing happening: which names run anyway.
    function rest(ms, done) {
        const seen = new Set(Motion.activeNames);
        const c = Qt.createQmlObject("import QtQuick; Connections {}", root);
        c.target = Motion;
        const watch = () => Motion.activeNames.forEach(n => seen.add(n));
        Motion.activeNamesChanged.connect(watch);
        after(ms, () => {
            Motion.activeNamesChanged.disconnect(watch);
            c.destroy();
            done([...seen].filter(n => n !== "digits.roll"));
        });
    }

    CoreClient { id: core }
    FixtureAdapter { id: fixture }
    ShellContext { id: context; panelOpen: true; core: core }
    FloatingWindow {
        id: window
        implicitWidth: 1120; implicitHeight: 760; visible: true
        Shell { id: dashboard; anchors.fill: parent; host: fixture; shell: context; core: core }
    }

    function overdrive(on) {
        Motion.overdrive = on;
        Motion.settleDrive();
        dashboard.ignition.settle();
    }
    function runPass(form, mode, done) {
        Fart.Design.form = form;
        Motion.reduced = mode === "reduced";
        window.visible = mode !== "hidden";
        ViewState.ambientEnabled = mode === "overdrive";
        overdrive(mode === "overdrive");
        after(400, () => root.untilIdle(() => {
            begin(form + "." + mode);
            tour(off => {
                for (const o of off) console.log("AUDIT_ENDPOINT " + JSON.stringify(Object.assign({ pass: root.pass }, o)));
                rest(mode === "overdrive" ? 1500 : 3000, atRest => {
                    finish({ atRest: atRest, offTarget: off.length });
                    window.visible = true;
                    Motion.reduced = false;
                    overdrive(false);
                    ViewState.ambientEnabled = false;
                    root.untilIdle(done);
                });
            });
        }));
    }
    property var plan: [["angular", "normal"], ["angular", "reduced"], ["angular", "hidden"], ["angular", "overdrive"],
                        ["fluid", "normal"], ["fluid", "reduced"], ["fluid", "hidden"], ["fluid", "overdrive"]]
    property int index: -1
    function next() {
        index++;
        if (index >= plan.length) {
            after(50, () => {
                console.log("CUE_ACTIVE", Motion.active, JSON.stringify(Motion.activeNames));
                console.log("CUE_DONE");
                Qt.quit();
            });
            return;
        }
        runPass(plan[index][0], plan[index][1], () => after(50, next));
    }
    Component.onCompleted: {
        ViewState.ambientEnabled = false;
        Host.adapter = fixture;
        Fart.Design.source = fixture.palette;
        Motion.timeScale = 1;
        after(800, next);
    }
}
