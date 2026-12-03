// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C O N T R O L S   B L O C K
// │   one block on the board · its face, and the handles while arranging
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: Design roles; the board (ControlsPanel) owns the rows and Board.js the rules,
// in place of ControlsService (bar/island/controls/Block.qml).

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Board.js" as Board

// Built once per key and reading its row from the board, so a drop or a resize reshapes it in place instead of
// rebuilding it (a player keeps playing, a list keeps its scroll).
Item {
    id: root
    required property string modelData
    required property Item board  // ControlsPanel
    property Component face: null
    readonly property string key: modelData
    // Null briefly after the row is removed, before the Repeater lets the delegate go.
    readonly property var block: board.rowOf(key)
    readonly property string size: Board.sizeOf(block)
    readonly property var box: block ? board.geometry(block) : ({ x: 0, y: 0, width: 0, height: 0 })
    readonly property bool editing: board.editing
    readonly property bool held: board.dragging === key
    // Shown on hover: the badge removes the block, the handle resizes it.
    readonly property bool dressed: editing && !held && hover.hovered
    objectName: "controlsBlock-" + (block?.id ?? "")
    width: box.width; height: box.height
    visible: block !== null
    z: held ? 2 : 0
    // A drag sets x and y itself, which would break a plain binding.
    Binding { target: root; property: "x"; value: root.box.x; when: !drag.active; restoreMode: Binding.RestoreBindingOrValue }
    Binding { target: root; property: "y"; value: root.box.y; when: !drag.active; restoreMode: Binding.RestoreBindingOrValue }
    // The snap to the nearest cell after a drop or resize.
    Tween on x { scope: root; enabled: Motion.live(root) && !drag.active; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
    Tween on y { scope: root; enabled: Motion.live(root) && !drag.active; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
    Tween on width { scope: root; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
    Tween on height { scope: root; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }

    // Disabled while arranging, so a drag can't also press a button.
    Loader {
        id: faceLoader
        anchors.fill: parent
        enabled: !root.editing
        sourceComponent: root.face
    }
    // A face laid out in cells (the toggles' tiles) follows the block's size.
    readonly property var shape: Board.parse(size)
    Binding { when: faceLoader.item?.hasOwnProperty("cols") ?? false; target: faceLoader.item; property: "cols"; value: root.shape.cols }
    Binding { when: faceLoader.item?.hasOwnProperty("rows") ?? false; target: faceLoader.item; property: "rows"; value: root.shape.rows }
    // A toggles block carries the tiles chosen for it.
    Binding { when: faceLoader.item?.hasOwnProperty("chosen") ?? false; target: faceLoader.item; property: "chosen"; value: Board.tilesOf(root.block) }

    // ── ARRANGING ── nothing below is live outside it.
    Rectangle {
        anchors.fill: parent; anchors.margins: -3 // scale: upstream outline offset
        visible: root.editing
        radius: 15 // scale: upstream radiusMedium + 3
        color: "transparent"
        border.color: root.held || root.inspected ? Design.readable(Design.selected, Design.islandFill) : Design.line
        border.width: root.held || root.inspected ? 2 : 1
    }
    // A click opens the inspector beside it (a second click closes it); exclusive from the press, so the ground's
    // tap underneath doesn't close it again, while a drag still takes over.
    readonly property bool inspected: board.selected === key
    TapHandler {
        enabled: root.editing
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: root.board.selected = root.inspected ? "" : root.key
    }
    DragHandler {
        id: drag
        enabled: root.editing && root.block !== null
        target: root
        xAxis.minimum: 0; xAxis.maximum: Math.max(0, root.board.boardWidth - root.width)
        yAxis.minimum: 0; yAxis.maximum: Math.max(0, root.board.boardHeight - root.height)
        onActiveChanged: {
            if (active) { root.board.dragging = root.key; return; }
            const dropped = root.board.overTray(centroid.scenePosition);
            root.board.dragging = "";
            root.board.landing = null;
            // Later: removing it now would destroy this block inside its own handler.
            if (dropped) Qt.callLater(root.board.remove, root.key);
            else root.board.place(root.key, root.board.cellX(root.x), root.board.cellY(root.y));
        }
    }
    // Lights the landing cell while held.
    function aim(): void {
        if (!drag.active) return;
        if (board.overTray(drag.centroid.scenePosition)) { board.landing = null; return; }
        const spot = board.nearestFree(board.cellX(x), board.cellY(y), size, key);
        board.landing = spot ? { col: spot.col, row: spot.row, size: size } : null;
    }
    onXChanged: aim()
    onYChanged: aim()
    // The wheel steps through the block's sizes, one step per notch and then a pause (touchpads send one per pixel).
    property real wheelSpent: 0
    WheelHandler {
        enabled: root.editing
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            if (wheelRest.running) return;
            root.wheelSpent += event.angleDelta.y;
            if (Math.abs(root.wheelSpent) < 120) return; // scale: one wheel notch
            const step = root.wheelSpent < 0 ? 1 : -1;
            root.wheelSpent = 0;
            root.board.cycleSize(root.key, step);
            wheelRest.restart();
        }
    }
    Timer { id: wheelRest; interval: 250; onTriggered: root.wheelSpent = 0 } // scale: upstream wheel rest
    HoverHandler { id: hover; enabled: root.editing; cursorShape: root.held ? Qt.ClosedHandCursor : Qt.OpenHandCursor }

    // ── BADGE AND HANDLE ──
    Rectangle {
        objectName: "blockRemove"
        x: -7; y: -7 // scale: upstream badge offset
        width: 20; height: 20; radius: 10 // scale: upstream badge
        color: Design.islandFill
        border.color: Design.line; border.width: 1
        visible: opacity > 0
        opacity: root.dressed ? 1 : 0
        Tween on opacity { scope: root; NumberAnimation { duration: Motion.impastoFast } }
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Remove %1").arg(Board.entry(root.block?.id ?? "")?.name ?? "")
        Accessible.onPressAction: root.board.remove(root.key)
        Rectangle { anchors.centerIn: parent; width: 8; height: 2; radius: 1; color: FluidTokens.widgetText } // scale: upstream minus
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.board.remove(root.key) }
    }
    Rectangle {
        objectName: "blockResize"
        x: parent.width - 13; y: parent.height - 13 // scale: upstream handle offset
        width: 20; height: 20; radius: 10 // scale: upstream handle
        color: Design.islandFill
        border.color: resize.active ? Design.accent : Design.line
        border.width: resize.active ? 2 : 1
        visible: opacity > 0
        opacity: root.dressed || resize.active ? 1 : 0
        Tween on opacity { scope: root; NumberAnimation { duration: Motion.impastoFast } }
        Item {
            anchors.centerIn: parent; width: 8; height: 8 // scale: upstream corner mark
            Rectangle { anchors.right: parent.right; anchors.bottom: parent.bottom; width: 8; height: 2; radius: 1; color: FluidTokens.widgetText } // scale: upstream corner mark
            Rectangle { anchors.right: parent.right; anchors.bottom: parent.bottom; width: 2; height: 8; radius: 1; color: FluidTokens.widgetText } // scale: upstream corner mark
        }
        HoverHandler { cursorShape: Qt.SizeFDiagCursor }
        // Claims the press before the block's drag, which would otherwise take the point.
        TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds }
        DragHandler {
            id: resize
            target: null
            onCentroidChanged: {
                if (!active) return;
                const pointer = root.board.grid.mapFromItem(null, centroid.scenePosition.x, centroid.scenePosition.y);
                const cols = (pointer.x - root.box.x + root.board.gutter) / root.board.strideX;
                const rows = (pointer.y - root.box.y + root.board.gutter) / root.board.strideY;
                const next = Board.sizeNearest(root.block.id, cols, rows);
                if (next !== root.size) root.board.setSize(root.key, next);
            }
        }
    }
}
