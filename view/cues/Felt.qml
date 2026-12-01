import QtQuick
import "Grammar.js" as Grammar

// Felt (Z247, carry's impact): a surface that feels what lands or is pushed near it (Motion.strike). The jolt reaches
// `item` after its distance at 2400 px/s, at the source's strength falling off over `reach` px, and moves it along the
// jolt once: Angular a knock, Fluid a damped wobble. Back exactly at rest; reduced or hidden, it feels nothing.
//
//     Felt { id: clockFelt; item: clockItem; fluid: Design.fluid; name: "desktop.clock.felt" }
//     DesktopClock { id: clockItem; transform: [widgetsIn.shift, clockFelt.shift] … }
QtObject {
    id: root
    property Item item: null
    property bool fluid: false
    property string name: "felt"
    property real reach: 700  // scale: px over which a jolt falls to a third, open for Astra to retune
    property real amp: 0
    property real ux: 0
    property real uy: 0
    property real t: 1
    readonly property real k: Grammar.felt(fluid, t)
    readonly property Translate shift: Translate { x: root.ux * root.amp * root.k; y: root.uy * root.amp * root.k }
    property Connections listen: Connections {
        target: Motion
        function onJolt(at, strength, dx, dy) {
            const item = root.item;
            if (!item || !Motion.live(item)) return;
            const c = item.mapToGlobal(item.width / 2, item.height / 2);
            const d = Math.hypot(c.x - at.x, c.y - at.y);
            const a = strength * Math.exp(-d / root.reach);
            const n = Math.hypot(dx, dy);
            // Too faint to see, no way to go, or weaker than the jolt it is still feeling.
            if (a < 0.4 || n === 0 || (run.running && a < root.amp * 0.5)) return;
            root.amp = a;
            root.ux = dx / n;
            root.uy = dy / n;
            wait.duration = Motion.scaled(d / 2.4);
            travel.duration = Motion.scaled(root.fluid ? 640 : 420);  // scale: a knock is quick, a wobble settles
            run.restart();
        }
    }
    property SequentialAnimation run: SequentialAnimation {
        PauseAnimation { id: wait }
        NumberAnimation { id: travel; target: root; property: "t"; from: 0; to: 1 }
        onRunningChanged: running ? Motion.begin(root.name) : Motion.end(root.name)
    }
    Component.onDestruction: if (run.running) Motion.end(root.name)
}
