import QtQuick

// Draws its content at a Grammar pose (Z247): shifted, scaled, turned on a hinge, faded, and shown only through the
// window [pose.from, pose.to] along `axis`, whose edges lean `pose.tilt` degrees (a cut's seam on the house angle).
// Fills its parent; the content is laid out in the parent's coordinates. Used by Replace and Arrive.
Item {
    id: root
    property var pose: ({ dx: 0, dy: 0, opacity: 1, scale: 1, turn: 0, hinge: 0.5, from: 0, to: 1, tilt: 0 })
    property string axis: "x"
    // Depth (carry's trait): a thing lifted toward the person casts a soft shadow that grows and drops away from it
    // with its `pose.elevation`; nothing is drawn at rest. Only for solid things (a card), never for words.
    property bool shadowed: false
    property real radius: 0
    default property alias content: body.data
    anchors.fill: parent
    readonly property bool across: axis === "x"
    readonly property bool windowed: pose.from > 0 || pose.to < 1
    // An upright seam leans to 78° (+12°); a level one falls to the right as the house's planes do (−12°).
    readonly property real theta: windowed ? (pose.tilt ?? 0) * (across ? 1 : -1) : 0
    readonly property real span: across ? width : height
    readonly property real breadth: across ? height : width
    // The window's open edges run past the slot, so a leaning seam never shows a gap at a corner.
    readonly property real a: pose.from <= 0 ? -0.5 : pose.from
    readonly property real b: pose.to >= 1 ? 1.5 : pose.to
    opacity: pose.opacity
    visible: opacity > 0 && pose.to > pose.from
    Item {
        id: win
        readonly property real len: (root.b - root.a) * root.span
        readonly property real thick: root.breadth * 2 + root.span
        clip: root.windowed
        rotation: root.theta
        width: root.across ? len : thick
        height: root.across ? thick : len
        x: root.across ? root.a * root.span : (root.width - width) / 2
        y: root.across ? (root.height - height) / 2 : root.a * root.span
        Item {
            id: body
            // Back in the slot's coordinates: undo the window's lean about the same centre.
            x: -win.x
            y: -win.y
            width: root.width
            height: root.height
            // Applied in order: the hinge turn, the scale, the shift, then the window's lean undone (last).
            transform: [
                Rotation { axis { x: 1; y: 0; z: 0 } angle: root.pose.turn ?? 0; origin.x: root.width / 2; origin.y: (root.pose.hinge ?? 0.5) * root.height },
                Scale {
                    xScale: (root.pose.scale ?? 1) * (root.pose.sx ?? 1); yScale: (root.pose.scale ?? 1) * (root.pose.sy ?? 1)
                    origin.x: root.width / 2; origin.y: root.height / 2
                },
                Translate { x: root.pose.dx ?? 0; y: root.pose.dy ?? 0 },
                Rotation { angle: -root.theta; origin.x: win.x + win.width / 2; origin.y: win.y + win.height / 2 }
            ]
            // The shadow: three soft layers, wider and fainter outwards, falling further below as it lifts.
            Repeater {
                model: root.shadowed && (root.pose.elevation ?? 0) > 0 ? 3 : 0
                Rectangle {
                    required property int index
                    readonly property real spread: [3, 8, 15][index]  // scale: a soft edge from three layers
                    readonly property real lift: root.pose.elevation ?? 0
                    z: -1
                    x: -spread
                    y: -spread + 18 * lift  // scale: how far the shadow falls at full lift, open for Astra
                    width: root.width + 2 * spread
                    height: root.height + 2 * spread
                    radius: root.radius + spread
                    color: "black"
                    opacity: [0.22, 0.12, 0.06][index] * lift
                }
            }
        }
    }
}
