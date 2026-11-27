import QtQuick
import Quickshell
import qs.view.cues

// Fluid's timing rule (POLISH_PLAN P3.2), offscreen: Motion.flowDuration gives each surface today's value, read from
// the same roles as before, so a host profile still applies; reduced motion gives 0.
Scope {
    id: root
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail ?? {})); }
    Timer { running: true; interval: 50; onTriggered: root.run() }
    function run() {
        const f = (kind, out) => Motion.flowDuration(120, 0.4, out, kind);
        check("panel.is.unfold", f("panel", false) === Motion.unfold && f("panel", true) === Motion.fold, [f("panel", false), f("panel", true)]);
        check("pane.is.unfold", f("pane", false) === Motion.unfold && f("pane", true) === Motion.fold, [f("pane", false), f("pane", true)]);
        check("notice.is.navigate", f("notice", false) === Motion.navigate && f("notice", true) === Motion.feedback,
              [f("notice", false), f("notice", true)]);
        check("morph.is.today", f("morph", false) === Motion.scaled(560) && f("morph", true) === Motion.scaled(320),
              [f("morph", false), f("morph", true)]);
        Motion.profile = { unfold: { duration: 300 }, fold: { duration: 90 }, navigate: { duration: 200 } };
        check("host.profile.applies", f("panel", false) === Motion.scaled(300) && f("panel", true) === Motion.scaled(90)
              && f("notice", false) === Motion.scaled(200), [f("panel", false), f("panel", true), f("notice", false)]);
        Motion.profile = {};
        Motion.reduced = true;
        check("reduced.is.zero", ["panel", "pane", "notice", "morph"].every(k => f(k, false) === 0 && f(k, true) === 0), {});
        console.log("CUE_DONE");
        Qt.quit();
    }
}
