// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C O N T R O L S   T R A Y                                              │
// │   block tray · shown while arranging the control centre                  │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: EditTray's fixed card only (no grip, corner, scroll bar or group labels: eight
// blocks fit in one card under the island); packing in Board.pack; Restore added, as upstream keeps it in settings.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Board.js" as Board

// Every block at the smallest size it offers, which is the size it is added at, packed in the board's own cells
// at a smaller scale. A click adds it at the first free cell; a drag carries it onto the board. A block dragged
// off the board onto the card is taken off.
Rectangle {
    id: root
    required property Item board  // ControlsPanel
    // Parent for the drag ghost, so it can cross onto the island.
    required property Item host
    property int maxWidth: 940 // scale: the island's controls width
    readonly property int pad: 24 // scale: upstream EditTray pad
    readonly property real factor: 0.5 // scale: the card under the island has one board-height of room, not upstream's 0.9
    readonly property real strideX: board.strideX * factor
    readonly property real strideY: board.strideY * factor
    readonly property real street: board.gutter * factor
    readonly property int columns: Math.max(3, Math.floor((maxWidth - 2 * pad + street) / strideX)) // scale: the widest block
    readonly property var pieces: Board.pack(columns)
    readonly property int usedColumns: pieces.reduce((most, piece) => Math.max(most, piece.col + piece.cols), 0)
    readonly property int usedRows: pieces.reduce((most, piece) => Math.max(most, piece.row + piece.rows), 0)
    // The block being pulled out, or "".
    property string pulling: ""
    // A block from the board is over the card: letting go takes it off.
    readonly property bool receiving: board.dragging !== "" && board.landing === null

    objectName: "controlsTray"
    width: usedColumns * strideX - street + 2 * pad
    height: usedRows * strideY - street + 2 * pad + restore.height + pad / 2
    radius: FluidTokens.imageRadius
    color: Design.islandFill
    border.color: receiving ? Design.danger : Design.line
    border.width: receiving ? 2 : 1
    Tween on border.color { scope: root; ColorAnimation { duration: Motion.impastoFast } }
    // The card's own surface takes every press, so nothing under it reacts.
    TapHandler { acceptedButtons: Qt.LeftButton | Qt.RightButton; gesturePolicy: TapHandler.ReleaseWithinBounds }

    Repeater {
        model: root.pieces
        Item {
            id: tile
            required property var modelData
            readonly property string blockId: modelData.id
            readonly property bool pulled: root.pulling === blockId
            objectName: "trayTile-" + blockId
            x: root.pad + modelData.col * root.strideX
            y: root.pad + modelData.row * root.strideY
            width: modelData.cols * root.strideX - root.street
            height: modelData.rows * root.strideY - root.street
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Add %1").arg(Board.entry(blockId)?.name ?? "")
            Accessible.onPressAction: root.board.add(blockId, -1, -1)
            // The face at board size, scaled down; never live.
            Loader {
                id: miniature
                width: tile.width / root.factor; height: tile.height / root.factor
                scale: root.factor; transformOrigin: Item.TopLeft
                enabled: false
                sourceComponent: root.board.faceFor(tile.blockId)
                Binding { when: miniature.item?.hasOwnProperty("cols") ?? false; target: miniature.item; property: "cols"; value: tile.modelData.cols }
                Binding { when: miniature.item?.hasOwnProperty("rows") ?? false; target: miniature.item; property: "rows"; value: tile.modelData.rows }
            }
            Rectangle {
                anchors.fill: parent; anchors.margins: -2 // scale: the held outline, as on the board
                radius: 8 // scale: upstream radiusMedium at the tray's scale
                color: "transparent"
                border.color: tile.pulled ? FluidTokens.mark : Design.line
                border.width: tile.pulled ? 2 : 1
            }
            HoverHandler { cursorShape: tile.pulled ? Qt.ClosedHandCursor : Qt.OpenHandCursor }
            TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.board.add(tile.blockId, -1, -1) }
            DragHandler {
                id: pull
                target: null
                onActiveChanged: {
                    if (active) { root.pulling = tile.blockId; root.aim(centroid.scenePosition); return; }
                    const spot = root.board.landing;
                    root.pulling = "";
                    root.board.landing = null;
                    if (spot) root.board.add(tile.blockId, spot.col, spot.row);
                }
                onCentroidChanged: if (active) root.aim(centroid.scenePosition)
            }
        }
    }

    // ── RESTORE ── the shipped board back.
    Text {
        id: restore
        objectName: "trayRestore"
        anchors.right: parent.right; anchors.rightMargin: root.pad
        anchors.bottom: parent.bottom; anchors.bottomMargin: root.pad / 2
        text: qsTr("Restore default")
        font.family: FluidTokens.sans; font.pixelSize: 13 // scale: upstream fontSizeRegular
        color: restoreHover.hovered ? FluidTokens.widgetText : FluidTokens.widgetMuted
        Accessible.role: Accessible.Button
        Accessible.name: text
        Accessible.onPressAction: root.board.restore()
        HoverHandler { id: restoreHover; cursorShape: Qt.PointingHandCursor }
        MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: root.board.restore() } // scale: a finger's slack around the words
    }

    // ── GHOST ── the pulled block at its landing size, its landing cell lit on the board; hidden over the card.
    function aim(scene: point): void {
        const at = host.mapFromItem(null, scene.x, scene.y);
        ghost.x = at.x - ghost.width / 2;
        ghost.y = at.y - ghost.height / 2;
        if (board.overTray(scene)) { board.landing = null; return; }
        const corner = board.grid.mapFromItem(host, ghost.x, ghost.y);
        const spot = board.nearestFree(board.cellX(corner.x), board.cellY(corner.y), ghost.size, "");
        board.landing = spot ? { col: spot.col, row: spot.row, size: ghost.size } : null;
    }
    Item {
        id: ghost
        readonly property string size: Board.sizesFor(root.pulling)[0]
        readonly property var shape: Board.parse(size)
        parent: root.host
        z: 100
        visible: root.pulling !== "" && root.board.landing !== null
        width: shape.cols * root.board.strideX - root.board.gutter
        height: shape.rows * root.board.strideY - root.board.gutter
        opacity: 0.9 // scale: upstream ghost
        Rectangle {
            anchors.fill: parent; anchors.margins: -6 // scale: upstream ghost rim
            radius: FluidTokens.imageRadius
            color: Design.islandFill
            border.color: FluidTokens.mark; border.width: 2
        }
        Loader { anchors.fill: parent; enabled: false; sourceComponent: root.pulling !== "" ? root.board.faceFor(root.pulling) : null }
    }
}
