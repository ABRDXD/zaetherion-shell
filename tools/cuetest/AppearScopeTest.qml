import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.core.client
import qs.view.cues
import qs.view.shell
import qs.view.ui as Fart

// Motion audit (30 Nov 2026): a room's empty-state message comes and goes through Appear, which animates only while
// its scope can be seen (CUES rule 3). Without a scope it ran on a folded panel: the Inbox emptying while nobody
// looked reported "empty.state" for a navigate beat. Hidden, it lands at once; shown, it still animates.
Scope {
    id: root
    function after(ms, fn) {
        const timer = Qt.createQmlObject("import QtQuick; Timer {}", root);
        timer.interval = ms;
        timer.triggered.connect(() => { timer.destroy(); fn(); });
        timer.start();
    }
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail)); }
    function untilIdle(fn) {
        const poll = () => Motion.active > 0 || dashboard.loadedPage !== dashboard.currentPage ? after(10, poll) : fn();
        poll();
    }
    // Every name that reaches Motion.activeNames while `act` runs and `ms` after it.
    function record(act, ms, fn) {
        const seen = new Set();
        const watch = () => Motion.activeNames.forEach(n => seen.add(n));
        Motion.activeNamesChanged.connect(watch);
        act();
        watch();
        after(ms, () => {
            Motion.activeNamesChanged.disconnect(watch);
            fn([...seen]);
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

    // A copy taken once (a binding would follow the list to empty).
    property var full: []
    function run(form, done) {
        Fart.Design.form = form;
        fixture.notifications.items = root.full;
        dashboard.navigate("notifications");
        after(200, () => root.untilIdle(() => {
            window.visible = false;
            record(() => { fixture.notifications.items = []; }, 400, hidden => {
                fixture.notifications.items = root.full;
                window.visible = true;
                root.after(200, () => root.untilIdle(() => record(() => { fixture.notifications.items = []; }, 400, shown => {
                    check("appear.scope.hidden." + form, !hidden.includes("empty.state") && shown.includes("empty.state"),
                          { hidden: hidden, shown: shown });
                    fixture.notifications.items = root.full;
                    root.untilIdle(done);
                })));
            });
        }));
    }
    Component.onCompleted: {
        ViewState.ambientEnabled = false;
        Host.adapter = fixture;
        Fart.Design.source = fixture.palette;
        full = fixture.notifications.items.slice();
        after(500, () => run("angular", () => run("fluid", () => after(50, () => {
            console.log("CUE_ACTIVE", Motion.active, JSON.stringify(Motion.activeNames));
            console.log("CUE_DONE");
            Qt.quit();
        }))));
    }
}
