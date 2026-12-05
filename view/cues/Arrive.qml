import QtQuick
import "Grammar.js" as Grammar

// Arrive / leave (Z247): something that comes and goes, from its source: `fromX`, `fromY` point to the side it
// comes from (0, −1: down from the island above), `distance` px it travels. In the language's direction
// (Motion.language; "" is Appear's fade, as before). Leaving is quicker and goes back the way it came. Reduced
// motion or a hidden scope lands at once. Wraps its content, laid out in this item's box.
//
//     Arrive { anchors.fill: parent; shown: notice !== null; fromY: -1; distance: 40; fluid: Design.fluid; name: "notice"
//              NoticeCard { … } }
//
// `emphasise()` asks for attention once; `stressOnArrival` does it when it has arrived (a notification). Something
// made already shown sets `entering` to arrive anyway (a card created for the notice it shows).
Item {
    id: root
    property bool shown: false
    property real fromX: 0
    property real fromY: -1
    property real distance: 24
    property bool fluid: false
    property string direction: Motion.language
    property string name: "arrive"
    property Item scope: root
    property bool entering: false
    property bool stressOnArrival: false
    property bool born: !entering
    Component.onCompleted: if (entering) Qt.callLater(() => { if (root) root.born = true; })  // gone already: a card replaced at once
    default property alias content: seam.content
    readonly property bool present: shown || cue.value > 0
    readonly property real value: cue.value
    // Not `visible: present`: gone, it would hide its own scope, and the next arrival would land at once. The drawn
    // layer hides itself when there is nothing to draw (Seam: no opacity, or an empty window).
    readonly property bool heavy: Motion.weight && direction === "carry"
    readonly property var character: direction === "carry" ? Motion.character : null
    readonly property real eased: cue.on ? Grammar.ease(fluid, false, cue.value, heavy, character) : 1 - Grammar.ease(fluid, true, 1 - cue.value, false, character)
    readonly property var pose: Grammar.arrive(direction, fluid, eased, fromX, fromY, distance, heavy, character, cue.on ? cue.value : undefined)
    // A card casts a shadow while depth lifts it (Seam); words don't.
    property bool solid: false
    property real radius: 0
    property real emphasis: 1
    function emphasise() {
        if (!Motion.live(root.scope) || root.direction === "") return;
        emphasisRun.restart();
    }
    property NumberAnimation emphasisRun: NumberAnimation {
        target: root
        property: "emphasis"
        from: 0
        to: 1
        duration: Motion.verbDuration(root.distance, 0, false, root.fluid) * 2
        onRunningChanged: running ? Motion.begin(root.name + ".emphasis") : Motion.end(root.name + ".emphasis")
    }
    readonly property var stress: Grammar.emphasise(direction, fluid, emphasis, fromX, fromY)
    Cue {
        id: cue
        on: root.shown && (root.born || root.direction === "")
        name: root.name
        onSettled: {
            if (root.stressOnArrival && root.shown) root.emphasise();
            // Impact: it lands, and the desk feels it in the way it travelled.
            if (root.shown && root.direction === "carry") Motion.strike(root, Motion.mass(root), -root.fromX, -root.fromY);
        }
        scope: root.scope
        easing: Motion.linear
        exitEasing: Motion.linear
        enter: root.direction === "" ? Motion.navigate : Motion.verbDuration(root.distance, 0, false, root.fluid)
        exit: root.direction === "" ? Motion.feedback : Motion.verbDuration(root.distance, 0, true, root.fluid)
    }
    Seam {
        id: seam
        axis: root.pose.axis ?? "y"
        shadowed: root.solid
        radius: root.radius
        pose: emphasisRun.running ? Object.assign({}, root.pose, {
            dx: root.pose.dx + root.stress.dx, dy: root.pose.dy + root.stress.dy,
            turn: root.pose.turn + root.stress.turn, hinge: root.stress.turn ? root.stress.hinge : root.pose.hinge }) : root.pose
    }
    // The cut's emphasis: one bright seam across, on the house angle.
    Rectangle {
        visible: emphasisRun.running && root.stress.sweep !== null
        width: Math.max(6, root.width * 0.06)
        height: root.height * 1.4
        y: -root.height * 0.2
        x: -width + (root.width + width) * (root.stress.sweep ?? 0)
        rotation: root.fluid ? 0 : 12
        color: "white"
        opacity: 0.22 * Math.sin(Math.PI * (root.stress.sweep ?? 0))  // scale: the seam glint, open for Astra to retune
    }
}
