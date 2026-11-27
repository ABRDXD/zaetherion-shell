import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.core.client
import qs.view.contract
import qs.view.shell
import qs.view.rooms
import qs.view.ui as UI
import qs.view.cues

// Confluence Timers (view/fluid/FluidTimers.qml), offscreen, on snapshots written straight into the client: the Fluid
// presentation shows when the form is Fluid, its clock and mode picker follow the room's controller, each mode shows
// its own details, a running Session offers its end, and switching back to Angular keeps the controller's state.
// Nothing is sent to a core. With FLUID_TIMERS_SHOTS set, frames are saved there.
Scope {
    id: root
    readonly property string shots: Quickshell.env("FLUID_TIMERS_SHOTS") || ""
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail ?? {})); }
    function after(ms, fn) {
        const timer = Qt.createQmlObject("import QtQuick; Timer {}", root);
        timer.interval = ms;
        timer.triggered.connect(() => { timer.destroy(); fn(); });
        timer.start();
    }
    // Waits until `ready()` holds or `limit` ms pass, then runs `fn` (a form switch reloads the room: under a loaded
    // full suite a fixed wait was sometimes too short).
    function until(ready, limit, fn) {
        if (ready() || limit <= 0) { fn(); return; }
        after(50, () => until(ready, limit - 50, fn));
    }
    function shot(name, then) {
        if (root.shots === "") { then(); return; }
        stage.grabToImage(r => { r.saveToFile(root.shots + "/" + name + ".png"); then(); });
    }
    function find(item, test) {
        if (!item) return null;
        if (test(item)) return item;
        for (const c of item.children ?? []) { const f = find(c, test); if (f) return f; }
        return null;
    }
    function named(name) { return find(room, i => i.objectName === name); }
    function shown(item) {
        if (!item) return false;
        for (let p = item; p; p = p.parent) if (!p.visible) return false;
        return true;
    }
    CoreClient { id: core; path: "" }
    // Realistic clocks: a 25-minute countdown part-way, Focus in its second cycle, a stopwatch with four laps.
    function snapshot() {
        return { at: Date.now(), config: { pomodoro: { focus: 1500, break: 300, cycles: 4 } },
                 pomodoro: { running: true, phase: "focus", cycle: 1, elapsed: 1500 - 552, duration: 1500, lengths: { focus: 1500, break: 300 }, done: null },
                 countdown: { running: true, elapsed: 1500 - 787, duration: 1500, done: null },
                 stopwatch: { running: true, elapsed: 312.4, laps: [61.2, 119.9, 184.5, 251.0] } };
    }
    // The owner's palette (Larimar) for the captures, as the launcher's captures use.
    PaletteDomain {
        id: larimar
        available: true
        colors: ({ background: "#000000", surface: "#0a181c", surfaceRaised: "#152d36", text: "#e6f9fc", textMuted: "#a0dbe6",
                   textFaint: "#589dbb", line: "#20424f", accent: "#42c8d9", warm: "#f9e2af", danger: "#b4befe",
                   highlight: "#42c8d9", success: "#94e2d5", islandBackground: "#071114" })
    }
    FixtureAdapter { id: host }
    ShellContext { id: shell; core: core; panelOpen: true }
    readonly property var presets: [{ name: "focus", seconds: 3000 }, { name: "deep", seconds: 5400 }, { name: "study", seconds: 7200 }]
    readonly property var streak: ({ current: 3, best: 6, minutes: [0, 50, 90, 0, 0, 120, 50, 45, 0, 5, 60, 120, 90, 50] })
    FloatingWindow {
        implicitWidth: 1360; implicitHeight: 860; visible: true
        color: UI.Design.background
        Item {
            id: stage; anchors.fill: parent
            Rectangle { anchors.fill: parent; color: UI.Design.background }
            Timers { id: room; anchors.fill: parent; anchors.margins: 30; host: host; shell: shell; core: core }
        }
    }
    Component.onCompleted: {
        UI.Design.source = larimar;
        core.connected = true;
        core.timersData = root.snapshot();
        UI.Design.form = "fluid";
        ViewState.timerKind = "countdown";
        core.sessionData = { active: null, last: null, presets: root.presets, streak: root.streak };
        after(500, () => {
            const clock = named("timers.clock");
            check("fluid.presented", !!named("timers.sky") && !!named("timers.planet") && !named("temporal-clock"), {});
            check("fluid.clock", clock && clock.text === room.controller.stamp(room.controller.seconds), clock?.text);
            const picker = named("timers.modes");
            check("fluid.picker.shown", shown(picker) && picker.width > 200, picker?.width);
            check("fluid.countdown.lengths", shown(named("timers.countdown.25")) && shown(named("timers.addMinute")) && !shown(named("timers.lap")), {});
            const scene = room.presentation.item;
            check("fluid.sky.lit", scene.lit && Math.abs(scene.progress - (1500 - 787) / 1500) < 0.01, scene.progress);
            check("fluid.light", shown(named("timers.light")) && shown(named("timers.hole")), {});
            shot("fluid-countdown", () => {
                named("timers.modes").activated(1);
                after(600, () => {
                    check("fluid.mode.picker", ViewState.timerKind === "pomodoro" && named("timers.modes").currentIndex === 1, ViewState.timerKind);
                    const plan = room.presentation.item;
                    check("fluid.focus.plan", plan.plan.length === 8 && plan.planIndex === 2 && Math.abs(plan.progress - 948 / 1500) < 0.01
                          && !shown(named("timers.countdown.25")), [plan.planIndex, plan.progress]);
                    shot("fluid-focus", () => {
                        ViewState.timerKind = "stopwatch";
                        after(600, () => {
                            const sky = named("timers.sky");
                            check("fluid.stopwatch.zenith", Math.abs(sky.hole.x - sky.width / 2) < 1 && sky.arc === 0.5, [sky.hole.x, sky.width / 2]);
                            check("fluid.stopwatch.laps", shown(named("timers.lap.4")) && shown(named("timers.lap.1")) && shown(named("timers.lap")), {});
                            shot("fluid-stopwatch", () => {
                                ViewState.timerKind = "session";
                                after(600, () => {
                                    check("fluid.session.ready", named("timers.clock").text === "Ready", named("timers.clock").text);
                                    check("fluid.session.presets", shown(named("timers.preset.focus")) && shown(named("timers.preset.study"))
                                          && !shown(named("timers.toggle")) && !shown(named("timers.endSession")) && !room.presentation.item.lit, {});
                                    shot("fluid-session-idle", () => {
                                        const now = Date.now();
                                        core.sessionData = { active: { preset: "deep", startedAt: now - 600000, until: now + 4800000, seconds: 5400 },
                                                             last: null, presets: root.presets, streak: root.streak };
                                        after(1300, () => {
                                            const c = named("timers.clock");
                                            check("fluid.session.running", shown(named("timers.endSession")) && !named("timers.preset.focus")
                                                  && /^1:19:[0-5]\d$/.test(c.text), { clock: c.text });  // h:mm:ss past an hour (owner, 25 Nov)
                                            shot("fluid-session-running", () => {
                                                UI.Design.form = "angular";
                                                until(() => !!named("temporal-clock") && !named("timers.sky"), 3000, () => {
                                                    check("angular.keeps.state", !!named("temporal-clock") && !named("timers.sky")
                                                          && ViewState.timerKind === "session" && room.running, {});
                                                    UI.Design.form = "fluid";
                                                    until(() => !!named("timers.sky") && shown(named("timers.endSession")), 3000, () => {
                                                        check("fluid.again", !!named("timers.sky") && shown(named("timers.endSession")), {});
                                                        console.log("CUE_DONE");
                                                        Qt.quit();
                                                    });
                                                });
                                            });
                                        });
                                    });
                                });
                            });
                        });
                    });
                });
            });
        });
    }
}
