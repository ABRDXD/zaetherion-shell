import QtQuick
import QtQuick.Shapes

// Geometry, and relief when the caller asks for it: callers own palette, interaction and the geometric/round switch.
// An Item wrapper keeps Shape bounds out of a control's implicit-size calculation.
Item {
    id: root
    implicitWidth: 0
    implicitHeight: 0
    property bool chamfered: true
    property real radius: 8
    property real cutSize: 4
    property color fillColor: "transparent"
    property color lineColor: "transparent"
    property real lineWidth: 1
    readonly property real cut: Math.max(0, Math.min(cutSize, width / 3, height / 3))
    // Relief (FFrame passes Design.relief): an opaque, unchamfered frame stands up as Plane does (Design's lighting).
    property real relief: 0
    readonly property bool raised: relief > 0 && !chamfered && fillColor.a > 0.99
    // Pressed in (a key held or chosen): the slab sinks, so only a sliver of its edge shows and its shadow tucks in.
    property bool sunk: false
    readonly property real thickness: sunk ? Design.slab * 0.25 : Design.slab // scale: a key pressed home
    // How far a sunk key's face moves down into its slab (its control translates by it).
    readonly property real sink: raised && sunk ? Design.slab - thickness : 0
    BorderImage {
        visible: root.raised
        readonly property real spread: 56 // scale: soft-shadow.png's ramp, half outside the frame
        x: -spread - Design.lean.x * 8 * Design.relief // scale: how far the light swings it
        y: -spread + root.thickness + (root.sunk ? 2 : Design.lift / 2) - Design.lean.y * 5 * Design.relief // scale: a key sits lower than a tile
        width: root.width + 2 * spread
        height: root.height + 2 * spread
        source: Qt.resolvedUrl("../../assets/soft-shadow.png")
        border { left: 80; right: 80; top: 80; bottom: 80 } // scale: the image's ramp
        opacity: root.sunk ? 0.5 : 0.85 // scale: a pressed key's shadow is close
    }
    Rectangle {
        visible: root.raised
        y: root.thickness
        width: root.width
        height: root.height
        radius: Math.min(root.radius, width / 2, height / 2)
        color: Design.edgeOf(root.fillColor)
    }
    Rectangle {
        anchors.fill: parent
        visible: !root.chamfered
        radius: Math.min(root.radius, width / 2, height / 2)
        color: root.fillColor
        gradient: root.raised ? light : undefined
        border.width: root.lineWidth
        border.color: root.lineColor
        Gradient {
            id: light
            GradientStop { position: 0; color: Design.raisedTop(root.fillColor) }
            GradientStop { position: 1; color: Design.raisedFoot(root.fillColor) }
        }
    }
    Shape {
        anchors.fill: parent
        visible: root.chamfered
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: root.lineWidth
            strokeColor: root.lineColor
            fillColor: root.fillColor
            startX: root.cut + 0.5
            startY: 0.5
            PathLine { x: root.width - root.cut - 0.5; y: 0.5 }
            PathLine { x: root.width - 0.5; y: root.cut + 0.5 }
            PathLine { x: root.width - 0.5; y: root.height - root.cut - 0.5 }
            PathLine { x: root.width - root.cut - 0.5; y: root.height - 0.5 }
            PathLine { x: root.cut + 0.5; y: root.height - 0.5 }
            PathLine { x: 0.5; y: root.height - root.cut - 0.5 }
            PathLine { x: 0.5; y: root.cut + 0.5 }
            PathLine { x: root.cut + 0.5; y: 0.5 }
        }
    }
}
