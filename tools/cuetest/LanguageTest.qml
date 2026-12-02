import QtQuick
import Quickshell
import qs.view.cues

// The motion language's parts (Z247, docs/MOTION_LANGUAGE.md): in every direction and form, Replace, Arrive and Glide
// move while seen, then hold still; Replace keeps the old value in its own layer (never reloaded mid-change);
// reduced motion and a hidden window land at once; "" (today) swaps in one frame.
Scope {
    id: root
    function after(ms, fn) {
        const timer = Qt.createQmlObject("import QtQuick; Timer {}", root);
        timer.interval = ms;
        timer.triggered.connect(() => { timer.destroy(); fn(); });
        timer.start();
    }
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail)); }
    function untilIdle(fn) { const poll = () => Motion.active > 0 ? after(10, poll) : fn(); poll(); }
    // Every name that reaches Motion.activeNames while `act` runs and until everything is still again.
    function record(act, fn) {
        const seen = new Set();
        const watch = () => Motion.activeNames.forEach(n => seen.add(n));
        Motion.activeNamesChanged.connect(watch);
        act();
        watch();
        after(30, () => untilIdle(() => {
            Motion.activeNamesChanged.disconnect(watch);
            fn([...seen]);
        }));
    }
    function series(steps, done) { steps.length ? steps[0](() => series(steps.slice(1), done)) : done(); }

    property int n: 0
    // Every sound the language asks for (Motion.sounded); none may come under reduced motion or from a hidden window.
    property int sounds: 0
    Connections { target: Motion; function onSounded(kind, strength) { root.sounds++; } }
    FloatingWindow {
        id: window
        implicitWidth: 400; implicitHeight: 300; visible: true
        Replace {
            id: rep
            width: 200; height: 40
            name: "lang.replace"
            value: "A"
            delegate: Text { property var value; text: value ?? "" }
        }
        Arrive {
            id: arr
            y: 60; width: 200; height: 80
            shown: true
            name: "lang.arrive"
            Rectangle { anchors.fill: parent; color: "grey" }
        }
        Item { id: spot; y: 160; width: 10; height: 10 }
        Item { id: feltSpot; x: 220; y: 0; width: 100; height: 100; transform: felt.shift }
        Felt { id: felt; item: feltSpot; name: "lang.felt" }
    }
    Glide { id: glide; name: "lang.glide"; scope: spot; pixels: 40 }

    function moving(direction, fluid) {
        return done => {
            Motion.language = direction;
            rep.fluid = arr.fluid = glide.fluid = fluid;
            const tag = direction + "." + (fluid ? "fluid" : "angular");
            const old = rep.current, next = "v" + (++root.n);
            record(() => { rep.value = next; }, seen => {
                check("replace.moves." + tag, seen.includes("lang.replace"), seen);
                check("replace.lands." + tag, rep.current === next && rep.progress === 1, { current: rep.current, progress: rep.progress });
                check("replace.keeps.old." + tag, rep.previous === old, { previous: rep.previous, old: old });
                record(() => { arr.shown = false; }, gone => record(() => { arr.shown = true; }, back => {
                    check("arrive.moves." + tag, gone.includes("lang.arrive") && back.includes("lang.arrive"), { gone, back });
                    check("arrive.lands." + tag, arr.value === 1, arr.value);
                    record(() => { glide.target += 3; }, slid => {
                        check("glide.moves." + tag, slid.includes("lang.glide") && glide.value === glide.target, { slid, value: glide.value });
                        done();
                    });
                }));
            });
        };
    }
    function landsAtOnce(label, enter, leave) {
        return done => {
            Motion.language = "carry";
            enter();
            const next = "w" + (++root.n);
            rep.value = next;
            arr.shown = false;
            glide.target += 2;
            check("replace." + label, rep.progress === 1 && rep.current === next, rep.progress);
            check("arrive." + label, arr.value === 0 && !arr.present, arr.value);
            check("glide." + label, glide.value === glide.target, { value: glide.value, target: glide.target });
            check("still." + label, Motion.active === 0, Motion.activeNames);
            arr.shown = true;
            leave();
            after(30, () => untilIdle(done));
        };
    }
    Component.onCompleted: after(300, () => {
        const steps = [];
        for (const d of ["cut", "turn", "carry"])
            for (const fluid of [false, true]) steps.push(moving(d, fluid));
        // Carry's traits: with impact, a push jolts the Felt beside it, which then settles back exactly at rest.
        for (const fluid of [false, true]) steps.push(done => {
            Motion.language = "carry";
            Motion.impact = Motion.weight = Motion.follow = Motion.edge = true;
            rep.fluid = felt.fluid = fluid;
            rep.sound = "tick";
            const tag = fluid ? "fluid" : "angular", heard = root.sounds;
            record(() => { rep.value = "x" + (++root.n); }, seen => {
                check("impact.felt." + tag, seen.includes("lang.felt") && seen.includes("lang.replace"), seen);
                check("sound.heard." + tag, root.sounds > heard, root.sounds - heard);
                check("impact.rests." + tag, felt.k === 0 && rep.progress === 1, { k: felt.k, progress: rep.progress });
                done();
            });
        });
        steps.push(done => {
            Motion.reduced = true;
            const heard = root.sounds;
            record(() => { rep.value = "y" + (++root.n); }, seen => {
                check("impact.reduced", !seen.includes("lang.felt") && felt.k === 0, seen);
                Motion.sound_("land", 5, rep);   // the gate itself, not only Replace's own early landing
                check("sound.reduced", root.sounds === heard, root.sounds - heard);
                Motion.reduced = false;
                Motion.impact = Motion.weight = Motion.follow = Motion.edge = false;
                done();
            });
        });
        steps.push(landsAtOnce("reduced", () => { Motion.reduced = true; }, () => { Motion.reduced = false; }));
        steps.push(done => {
            Motion.language = "";
            const next = "t" + (++root.n);
            rep.value = next;
            check("replace.today.swaps", rep.progress === 1 && rep.current === next && Motion.active === 0, rep.progress);
            done();
        });
        // Hidden last: the Glide's scope is in the window, so hiding it hides every part's scope.
        steps.push(landsAtOnce("hidden", () => { window.visible = false; }, () => {}));
        steps.push(done => {
            Motion.language = "carry";
            const heard = root.sounds;
            rep.value = "h" + (++root.n);
            Motion.sound_("land", 5, rep);
            after(50, () => { check("sound.hidden", root.sounds === heard, root.sounds - heard); done(); });
        });
        series(steps, () => after(50, () => {
            console.log("CUE_ACTIVE", Motion.active, JSON.stringify(Motion.activeNames));
            console.log("CUE_DONE");
            Qt.quit();
        }));
    })
}
