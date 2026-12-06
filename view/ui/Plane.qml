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

    // Relief (Design.relief, Sumi's depth): an opaque plane is a slab as the lock's keys are: lit at the top, dark at the
    // foot, a lit top edge, its own edge showing below it, and a soft shadow that the pointer's light moves.
    readonly property bool raised: Design.relief > 0 && standing && fillColor.a > 0.99
    // False keeps a plane flat whatever the palette (the Orbit's tiles: the owner's "only change its colors").
    property bool standing: true
    // Each raised panel turns toward the pointer on its own, in perspective, by where it sits (Design.pointer, eased by
    // Design.tilt); big panels turn less, so a room-sized sheet only breathes.
    readonly property vector2d turn: {
        if (!raised || Design.tilt <= 0 || width <= 0)
            return Qt.vector2d(0, 0);
        // shortcut: mapToItem isn't a binding, so a panel that moves under a still pointer keeps its turn until the
        // pointer moves; bind to the panel's position if that ever shows.
        const at = mapToItem(null, width / 2, height / 2);
        const p = Design.pointer;
        const most = Design.tiltMost * Design.tilt * Math.max(0.3, Math.min(1, 520 / Math.max(width, height))); // scale: full turn up to 520 px
        const pull = v => Math.max(-1, Math.min(1, v / Design.tiltReach));
        return Qt.vector2d(pull(p.x - at.x) * most, pull(p.y - at.y) * most);
    }
    transform: [
        Rotation { origin.x: root.width / 2; origin.y: root.height / 2; axis { x: 0; y: 1; z: 0 } angle: root.turn.x },
        Rotation { origin.x: root.width / 2; origin.y: root.height / 2; axis { x: 1; y: 0; z: 0 } angle: -root.turn.y }
    ]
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

    // The soft shadow, away from the light in the pointer (Design.lean).
    BorderImage {
        visible: root.raised
        readonly property real spread: 56 // scale: soft-shadow.png's ramp, half outside the plane
        x: -spread + (root.slant ? root.run / 2 : 0) - Design.lean.x * 12 * Design.relief // scale: how far the light swings it
        y: -spread + Design.lift - Design.lean.y * 8 * Design.relief // scale: how far the light swings it
        width: root.width - (root.slant ? root.run : 0) + 2 * spread
        height: root.height + 2 * spread
        source: Qt.resolvedUrl("../../assets/soft-shadow.png")
        border { left: 80; right: 80; top: 80; bottom: 80 } // scale: the image's ramp
        opacity: 0.9 // scale: deep, as the lock's sleeve shadow
    }
    // The slab's edge: its own shape `slab` lower, in the fill's shade.
    Rectangle {
        visible: root.sheared && root.raised
        transformOrigin: Item.TopLeft
        y: Design.slab
        width: face.width
        height: root.height
        color: Design.edgeOf(root.fillColor)
        transform: Matrix4x4 { matrix: root.lean }
    }
    Shape {
        visible: !root.sheared && root.raised
        y: Design.slab
        width: root.width
        height: root.height
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillColor: Design.edgeOf(root.fillColor)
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
