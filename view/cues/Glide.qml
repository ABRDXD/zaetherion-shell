import QtQuick
import "Grammar.js" as Grammar

// Glide (Z247): a number that retargets in the language: a list row's place, a body's spot on an orbit. From where
// it is shown now to the new target, over the verb duration for `pixels`·|change| px of travel, on the form's curve.
// Lands at once when reduced, hidden, or with no direction (""). Starts at its target.
QtObject {
    id: root
    property real target: 0
    property real value: 0
    property real pixels: 100
    property bool fluid: false
    property string direction: Motion.language
    property string name: "glide"
    property Item scope: null
    property real start: 0
    property real t: 1
    property bool ready: false
    Component.onCompleted: {
        value = target;
        ready = true;
    }
    onTargetChanged: {
        if (!ready) return;
        run.stop();
        const ms = direction === "" ? 0 : Motion.verbDuration(Math.abs(target - value) * pixels, 0, false, fluid);
        if (ms <= 0 || !Motion.live(scope)) {
            t = 1;
            value = target;
            return;
        }
        start = value;
        t = 0;
        run.duration = ms;
        run.start();
    }
    onTChanged: if (ready) value = start + (target - start) * Grammar.ease(fluid, false, t, Motion.weight && direction === "carry", direction === "carry" ? Motion.character : null)
    property NumberAnimation run: NumberAnimation {
        target: root
        property: "t"
        from: 0
        to: 1
        onRunningChanged: running ? Motion.begin(root.name) : Motion.end(root.name)
    }
    Component.onDestruction: if (run.running) Motion.end(root.name)
}
