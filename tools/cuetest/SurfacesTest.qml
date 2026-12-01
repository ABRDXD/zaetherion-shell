import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.view.satellites
import qs.view.cues
import qs.view.shell
import qs.view.ui
import qs.view.widgets

// Surfaces brought into the motion language one by one (Z247 step 2) whose own tests don't reach the motion:
// each moves while seen in the way of its change, lands exactly at rest, and lands at once under reduced motion.
ShellRoot {
    id: root
    FixtureAdapter { id: fixture }
    function after(ms, fn) {
        const timer = Qt.createQmlObject("import QtQuick; Timer {}", root);
        timer.interval = ms;
        timer.triggered.connect(() => { timer.destroy(); fn(); });
        timer.start();
    }
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail)); }
    function untilIdle(fn) { const poll = () => Motion.active > 0 ? after(10, poll) : fn(); poll(); }
    function series(steps, done) { steps.length ? steps[0](() => series(steps.slice(1), done)) : done(); }

    FloatingWindow {
        implicitWidth: 300; implicitHeight: 360; visible: true
        IslandTrayMenu {
            id: tray
            entries: [{ id: "a", label: "Open" }, { id: "more", label: "More", children: [{ id: "b", label: "Inner" }] }]
        }
    }
    FloatingWindow {
        implicitWidth: 300; implicitHeight: 120; visible: true
        Loader { id: cardLoader; active: false; sourceComponent: SatelliteCard { fade: true; value: root.track } }
    }
    FloatingWindow {
        implicitWidth: 400; implicitHeight: 80; visible: true
        FartHeaderOsd { id: osd; width: 400; height: 80; headerTop: 8 }
    }
    function find(item, name) {
        if (item.objectName === name) return item;
        for (const c of item.children) { const f = find(c, name); if (f) return f; }
        return null;
    }
    FloatingWindow {
        implicitWidth: 260; implicitHeight: 360; visible: true
        DesktopMenu { id: deskMenu; fluid: false; fontFamily: "sans"; unfold: 1 }
    }
    Item { id: replaySpot; width: 10; height: 10; parent: tray }
    Appear { id: again; shown: true; scope: replaySpot; name: "test.replay"; fromX: 1; fromY: 0; distance: 40 }
    FloatingWindow {
        implicitWidth: 200; implicitHeight: 200; visible: true
        KeyedModel { id: keyed; source: root.rows }
        ListView {
            id: rowList
            anchors.fill: parent
            model: keyed
            add: ListArrive {}
            remove: ListLeave {}
            displaced: ListShift {}
            delegate: Rectangle { required property var modelData; objectName: "row-" + modelData.id; width: 200; height: 30 }
        }
    }
    property var rows: [{ id: "a" }, { id: "b" }]
    FloatingWindow {
        implicitWidth: 900; implicitHeight: 120; visible: true
        IslandSurface { id: island; host: fixture; pointerInside: false; x: 200; y: 10 }
    }
    property string track: "First Light"
    readonly property Item trayRows: tray.children.find(c => c.hasOwnProperty("currentIndex")) ?? null

    // A submenu comes in from the side it opens to (right); going back, the parent comes from the left.
    function trayStep(label, act, side) {
        return done => {
            let first = null;
            const watch = () => { if (first === null && root.trayRows.x !== 0) first = root.trayRows.x; };
            root.trayRows.xChanged.connect(watch);
            act();
            watch();
            check("tray." + label + ".reports", Motion.activeNames.includes("tray.depth"), Motion.activeNames);
            after(30, () => untilIdle(() => {
                root.trayRows.xChanged.disconnect(watch);
                check("tray." + label + ".from", first !== null && Math.sign(first) === side, first);
                check("tray." + label + ".lands", root.trayRows.x === 0, root.trayRows.x);
                done();
            }));
        };
    }
    // A new palette blends in from the one showing: mid-way the background is neither, then it lands exactly.
    function paletteStep(label, to) {
        return done => {
            const was = String(Design.background);  // a copy: a read colour follows its property
            let between = false;
            const watch = () => {
                const b = Design.background;
                if (!Qt.colorEqual(b, was) && !Qt.colorEqual(b, to)) between = true;
            };
            Design.backgroundChanged.connect(watch);
            Design.selection = Object.assign({}, Design.palette, { background: to });
            check("palette." + label + ".reports", Motion.activeNames.includes("design.palette"), Motion.activeNames);
            after(30, () => untilIdle(() => {
                Design.backgroundChanged.disconnect(watch);
                check("palette." + label + ".between", between, null);
                check("palette." + label + ".lands", Qt.colorEqual(Design.background, to), String(Design.background));
                done();
            }));
        };
    }
    Component.onCompleted: {
        Design.source = fixture.palette;
        after(300, () => {
            const steps = [];
            for (const form of ["angular", "fluid"]) {
                steps.push(done => { Design.form = form; done(); });
                steps.push(trayStep(form + ".in", () => tray.showSubMenu(tray.entries[1]), 1));
                steps.push(trayStep(form + ".back", () => tray.goBack(), -1));
            }
            steps.push(done => { Design.form = "angular"; done(); });
            steps.push(paletteStep("angular", "#203040"));
            steps.push(done => { Design.form = "fluid"; done(); });
            steps.push(paletteStep("fluid", "#402010"));
            steps.push(done => {
                Motion.reduced = true;
                Design.selection = Object.assign({}, Design.palette, { background: "#102030" });
                check("palette.reduced", Qt.colorEqual(Design.background, "#102030") && Motion.active === 0, Motion.activeNames);
                Motion.reduced = false;
                done();
            });
            // The volume plate drops out of the edge with weight, past its rest and back, and lands on the row.
            for (const form of ["angular", "fluid"]) steps.push(done => {
                Design.form = form;
                const plate = root.find(osd, "fartHeaderOsd");
                let deepest = -Infinity;
                const watch = () => { deepest = Math.max(deepest, plate.y); };
                plate.yChanged.connect(watch);
                osd.event = { kind: "volume", value: 0.4, muted: false };
                check("osd." + form + ".reports", Motion.activeNames.includes("fart.osd"), Motion.activeNames);
                after(30, () => untilIdle(() => {
                    plate.yChanged.disconnect(watch);
                    check("osd." + form + ".weight", deepest > osd.headerTop + 0.5, deepest);
                    check("osd." + form + ".lands", plate.y === osd.headerTop, plate.y);
                    osd.event = null;
                    after(30, () => untilIdle(() => {
                        check("osd." + form + ".leaves", !plate.parent.visible, plate.y);
                        done();
                    }));
                }));
            });
            // The desk menu's rows unfold after the sheet, from the top; at rest every row is in place.
            steps.push(done => {
                const top = root.find(deskMenu, "desktopAction0"), bottom = root.find(deskMenu, "desktopAction" + deskMenu.last);
                deskMenu.unfold = 0.5;
                check("deskmenu.follows", top.opacity > bottom.opacity && bottom.transform[0].y < 0, [top.opacity, bottom.opacity]);
                deskMenu.unfold = 1;
                check("deskmenu.rests", top.opacity === 1 && bottom.opacity === 1 && bottom.transform[0].y === 0, [bottom.opacity]);
                done();
            });
            // Appear.replay: new content in a place that stays shown arrives again from its side (week, message).
            steps.push(done => {
                again.replay();
                check("replay.from", again.shift.x > 0 && Motion.activeNames.includes("test.replay"), again.shift.x);
                after(30, () => untilIdle(() => {
                    check("replay.lands", again.value === 1 && again.shift.x === 0, [again.value, again.shift.x]);
                    Motion.reduced = true;
                    again.replay();
                    check("replay.reduced", again.value === 1 && Motion.active === 0, Motion.activeNames);
                    Motion.reduced = false;
                    done();
                }));
            });
            // A list row rises into place with weight (past rest, then exactly at rest); the rows below make room.
            steps.push(done => {
                root.rows = [{ id: "c" }, { id: "a" }, { id: "b" }];
                after(20, () => {
                    const row = root.find(rowList.contentItem, "row-c"), below = root.find(rowList.contentItem, "row-b");
                    if (!row || !below) { check("list.arrives.found", false, rowList.contentItem.children.map(c => c.objectName)); done(); return; }
                    let highest = Infinity;
                    const watch = () => { highest = Math.min(highest, row.y); };
                    row.yChanged.connect(watch);
                    check("list.arrives.below", row.y > 0, row.y);
                    after(600, () => {
                        row.yChanged.disconnect(watch);
                        check("list.arrives.weight", highest < 0, highest);
                        check("list.arrives.lands", row.y === 0 && row.opacity === 1 && below.y === 60, [row.y, row.opacity, below.y]);
                        done();
                    });
                });
            });
            // The island at rest is not hovered in any form (a reveal of 2e-16 once laid the title under the clock).
            for (const form of ["angular", "fluid"]) steps.push(done => {
                Design.form = form;
                after(30, () => untilIdle(() => {
                    const rest = island.restPaneItem;
                    check("island.rest." + form, rest.reveal === 0 && !rest.hovered, [rest.reveal, rest.hovered]);
                    done();
                }));
            });
            // The track card rises in when it first shows, and a new title is carried in.
            steps.push(done => {
                const seen = new Set();
                const watch = () => Motion.activeNames.forEach(n => seen.add(n));
                Motion.activeNamesChanged.connect(watch);
                cardLoader.active = true;
                after(30, () => untilIdle(() => {
                    Motion.activeNamesChanged.disconnect(watch);
                    check("satellite.arrives.reports", seen.has("satellite.fade"), [...seen]);
                    const card = cardLoader.item;
                    check("satellite.arrives.lands", card.opacity === 1 && card.transform[0].y === 0, [card.opacity, card.transform[0].y]);
                    root.track = "Second Light";
                    check("satellite.title.reports", Motion.activeNames.includes("satellite.value"), Motion.activeNames);
                    after(30, () => untilIdle(done));
                }));
            });
            steps.push(done => {
                Motion.reduced = true;
                tray.showSubMenu(tray.entries[1]);
                check("tray.reduced", root.trayRows.x === 0 && Motion.active === 0, [root.trayRows.x, Motion.activeNames]);
                tray.goBack();
                Motion.reduced = false;
                done();
            });
            series(steps, () => after(50, () => {
                console.log("CUE_ACTIVE", Motion.active, JSON.stringify(Motion.activeNames));
                console.log("CUE_DONE");
                Qt.quit();
            }));
        });
    }
}
