import QtQuick
import QtQuick.Shapes

// The montage's only surface (MONTAGE.md §3.1). Two renderers behind one API: a sheared Rectangle for
// planes with no cut and parallel slants (batches with other rectangles), and a Shape for cut or
// one-sided slants. Geometry is computed from width and height, so it changes only on resize.
Item {
    id: root
    property string role: "paper"   // paper | ink | signal | clear
    property int slant: 0          // bit 1: left edge at 78°, bit 2: right edge at 78°, 3: both
    property real cut: 0           // corner cut, px
    property bool backing: false   // carries small text, so it is always opaque
    property int depth: 0          // layer order 0–2; Silent never animates it

    readonly property real shear: Math.tan(12 * Math.PI / 180)   // horizontal run per vertical px of a 78° edge
    readonly property real run: height * shear
    readonly property bool sheared: cut === 0 && (slant === 0 || slant === 3)
    // A backing plane never ends up transparent: small text needs an opaque surface under it.
    readonly property string effectiveRole: role === "clear" && backing ? "paper" : role
    readonly property color fillColor: effectiveRole === "ink" ? Design.ink
        : effectiveRole === "signal" ? Design.accent
        : effectiveRole === "paper" ? Design.surface : "transparent"
    // onInk/onSignal arrive with the contrast guard (m6-contrast); until it merges, the unguarded background.
    readonly property color textColor: effectiveRole === "ink" ? (Design.onInk ?? Design.background)
        : effectiveRole === "signal" ? (Design.onSignal ?? Design.background) : Design.ink

    // Relief (Design.relief, Sumi's depth): an opaque plane stands up as the lock's keys do: lit at the top, dark at the
    // foot, a hard shadow under it and a lit top edge.
    readonly property bool raised: Design.relief > 0 && fillColor.a > 0.99
    // The 78° lean of a plane with both slants, about the top-left (the face and its shadow share it).
    readonly property matrix4x4 lean: Qt.matrix4x4(1, slant === 3 ? -shear : 0, 0, slant === 3 ? run : 0,
        0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)

    readonly property var polygon: cutCorners([
        Qt.point(slant & 1 ? run : 0, 0),
        Qt.point(width, 0),
        Qt.point(slant & 2 ? width - run : width, height),
        Qt.point(0, height)
    ], cut)

    z: depth

    // Each corner is replaced by two points on its adjacent edges, `size` px from the vertex.
    function cutCorners(points, size) {
        if (size <= 0)
            return points;
        const out = [];
        for (let i = 0; i < points.length; i++) {
            const p = points[i];
            out.push(towards(p, points[(i + points.length - 1) % points.length], size));
            out.push(towards(p, points[(i + 1) % points.length], size));
        }
        return out;
    }
    function towards(p, q, size) {
        const dx = q.x - p.x;
        const dy = q.y - p.y;
        const len = Math.hypot(dx, dy);
        const t = len > 0 ? Math.min(size, len / 2) / len : 0;
        return Qt.point(p.x + dx * t, p.y + dy * t);
    }

    // The shadow under a raised plane: its own shape, dropped.
    Rectangle {
        visible: root.sheared && root.raised
        transformOrigin: Item.TopLeft
        y: Design.shadowDrop
        width: face.width
        height: root.height
        color: Design.shadowInk
        transform: Matrix4x4 { matrix: root.lean }
    }
    Shape {
        visible: !root.sheared && root.raised
        y: Design.shadowDrop
        width: root.width
        height: root.height
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillColor: Design.shadowInk
            PathPolyline { path: root.polygon }
        }
    }
    Rectangle {
        id: face
        // Shear about the top-left: the top edge moves right by `run`, the bottom stays on the origin.
        visible: root.sheared
        transformOrigin: Item.TopLeft
        x: 0
        y: 0
        width: root.width - (root.slant === 3 ? root.run : 0)
        height: root.height
        color: root.fillColor
        gradient: root.raised ? faceLight : undefined
        transform: Matrix4x4 { matrix: root.lean }
        Gradient {
            id: faceLight
            GradientStop { position: 0; color: Design.raisedTop(root.fillColor) }
            GradientStop { position: 1; color: Design.raisedFoot(root.fillColor) }
        }
        // The lit top edge.
        Rectangle {
            visible: root.raised
            width: parent.width
            height: 1
            color: Qt.alpha("#ffffff", 0.3 * Design.relief) // scale: the key's lit edge
        }
    }
    Shape {
        anchors.fill: parent
        visible: !root.sheared
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.fillColor
            fillGradient: root.raised ? shapeLight : null
            PathPolyline { path: root.polygon }
        }
        LinearGradient {
            id: shapeLight
            x1: 0; y1: 0; x2: 0; y2: root.height
            GradientStop { position: 0; color: Design.raisedTop(root.fillColor) }
            GradientStop { position: 1; color: Design.raisedFoot(root.fillColor) }
        }
    }
}
