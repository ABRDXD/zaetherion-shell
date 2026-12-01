import QtQuick
import "Grammar.js" as Grammar

// Replace (Z247): new content where old was: a title, a cover, a digit, a status word. While the new value arrives
// the old one is kept and leaves, in the language's direction (Motion.language: cut, turn, carry; "" swaps, as the
// shell did before). Reduced motion or a hidden scope lands at once; nothing moves at rest.
//
//     Replace { width: 200; height: 40; value: player.title; fluid: Design.fluid; name: "music.title"
//               delegate: Text { property var value; text: value } }
//
// The delegate fills the slot and shows `value`. `sense` is the change's way (+1 next, −1 previous); 0 compares
// numbers (rising is +1) and is +1 otherwise.
Item {
    id: root
    property var value
    property Component delegate
    property int sense: 0
    property string axis: "y"
    property bool fluid: false
    property string direction: Motion.language
    property string name: "replace"
    property Item scope: root
    // Two layers take turns: the new value goes into the one at the back, so the old one leaves as it was drawn (an
    // image is never reloaded mid-change). `current` shows now; `previous` leaves.
    property var first
    property var second
    property bool firstFront: true
    readonly property var current: firstFront ? first : second
    readonly property var previous: firstFront ? second : first
    property int way: 1
    property real progress: 1
    readonly property real size: axis === "x" ? width : height
    readonly property bool moving: progress < 1
    clip: direction === "carry" || direction === "cut"
    property bool ready: false
    Component.onCompleted: {
        first = value;
        second = value;
        ready = true;
    }
    onValueChanged: {
        if (!ready || String(value) === String(current))
            return;
        const old = current;
        if (firstFront) second = value; else first = value;
        firstFront = !firstFront;
        const a = Number(old), b = Number(value);
        way = sense !== 0 ? sense : (isFinite(a) && isFinite(b) && old !== "" && value !== "" && b < a ? -1 : 1);
        run.stop();
        const ms = root.direction === "" ? 0 : Motion.verbDuration(root.size, 0, false, root.fluid);
        if (ms <= 0 || !Motion.live(root.scope)) {
            progress = 1;
            return;
        }
        progress = 0;
        run.duration = ms;
        run.start();
    }
    property NumberAnimation run: NumberAnimation {
        target: root
        property: "progress"
        to: 1
        onRunningChanged: running ? Motion.begin(root.name) : Motion.end(root.name)
    }
    Component.onDestruction: if (run.running) Motion.end(root.name)
    Repeater {
        model: 2
        Seam {
            required property int index
            readonly property bool front: (index === 0) === root.firstFront
            axis: root.axis
            visible: (front || root.moving) && opacity > 0 && pose.to > pose.from
            z: front ? 1 : 0
            pose: !root.moving ? Grammar.replace("", false, "in", 1, 1, root.axis, root.size)
                : Grammar.replace(root.direction, root.fluid, front ? "in" : "out", root.progress, root.way, root.axis, root.size)
            Loader {
                anchors.fill: parent
                sourceComponent: root.delegate
                onLoaded: item.value = Qt.binding(() => index === 0 ? root.first : root.second)
            }
        }
    }
}
