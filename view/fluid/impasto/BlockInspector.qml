// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   B L O C K   I N S P E C T O R                                          │
// │   block inspector · size and tiles                                       │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-03: Design roles; the board (ControlsPanel) and Board.js in place of
// ControlsService. No shortcuts block here (ZÆTHERION has none), so the list is the toggles block's only.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Board.js" as Board

// Opens beside a block clicked while the grid is being arranged: the sizes the block offers, drawn as cell
// footprints, and for the toggles block which switches it carries. Fills the grid so the card can go wherever
// there is room (right of the block, then left, then below).
Item {
    id: root
    required property Item board  // ControlsPanel

    readonly property var block: board.rowOf(board.selected)
    readonly property string blockId: block ? block.id : ""
    readonly property var entry: Board.entry(blockId)
    readonly property var box: block ? board.geometry(block) : ({ x: 0, y: 0, width: 0, height: 0 })
    readonly property bool listed: blockId === "toggles"
    readonly property var order: listed ? Board.tilesOf(block) : []

    // What's on or current: the palette's highlight, as Impasto's vivid accent reads on its black island; the palette's
    // own accent is a dark surface tint here and would sink into the card.
    readonly property color mark: Design.readable(Design.selected, Design.islandFill)
    readonly property int cardWidth: 268 // scale: upstream inspector width
    readonly property int pad: 14 // scale: upstream inspector pad
    readonly property int gap: 14 // scale: upstream gap to the block

    Rectangle {
        id: card
        objectName: "blockInspector"
        readonly property bool rightFits: root.box.x + root.box.width + root.gap + width <= root.width
        readonly property bool leftFits: root.box.x - root.gap - width >= 0
        visible: root.block !== null
        x: rightFits ? root.box.x + root.box.width + root.gap
         : leftFits ? root.box.x - root.gap - width
         : Math.max(0, Math.min(root.width - width, root.box.x))
        y: Math.max(0, Math.min(root.height - height, rightFits || leftFits ? root.box.y : root.box.y + root.box.height + root.gap))
        width: root.cardWidth
        height: column.implicitHeight + 2 * root.pad
        radius: FluidTokens.imageRadius
        color: Design.islandFill
        border.color: Design.line; border.width: 1
        Tween on x { scope: card; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
        Tween on y { scope: card; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
        // Exclusive from the press, or the ground's tap underneath would close the inspector.
        TapHandler { acceptedButtons: Qt.LeftButton | Qt.RightButton; gesturePolicy: TapHandler.ReleaseWithinBounds }

        Column {
            id: column
            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
            anchors.margins: root.pad
            spacing: 12 // scale: upstream inspector rhythm

            // ── NAME ──
            Item {
                width: parent.width; height: 28 // scale: upstream name row
                Text {
                    anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                    text: root.entry ? qsTr(root.entry.name) : ""
                    font.family: FluidTokens.sans; font.pixelSize: 15; font.weight: Font.DemiBold // scale: upstream fontSizeMedium
                    color: FluidTokens.widgetText
                }
                FluidButton {
                    objectName: "inspectorRemove"
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: 26 // scale: upstream pill
                    text: qsTr("Remove")
                    onClicked: { const key = root.board.selected; root.board.selected = ""; root.board.remove(key); }
                }
            }
            Rectangle { width: parent.width; height: 1; color: Design.line }

            // ── SIZE ── every size the block offers, as its footprint in cells (the corner and the wheel do the same).
            Text {
                text: qsTr("Size")
                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption; font.weight: Font.DemiBold
                color: FluidTokens.widgetMuted
            }
            Flow {
                width: parent.width
                spacing: 8 // scale: upstream size gap
                Repeater {
                    model: Board.sizesFor(root.blockId)
                    Rectangle {
                        id: sizeTile
                        required property string modelData
                        readonly property var shape: Board.parse(modelData)
                        readonly property bool current: Board.sizeOf(root.block) === modelData
                        objectName: "inspectorSize-" + modelData
                        width: Math.max(48, shape.cols * 11 + 16); height: 58 // scale: upstream size tile
                        radius: 8 // scale: upstream radiusSmall
                        color: current ? Design.hover : "transparent"
                        border.color: current ? root.mark : Design.line; border.width: 1
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Size %1").arg(modelData)
                        Accessible.onPressAction: root.board.setSize(root.board.selected, modelData)
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: sizeLabel.top; anchors.bottomMargin: 6 // scale: upstream footprint gap
                            width: sizeTile.shape.cols * 11; height: sizeTile.shape.rows * 4; radius: 2 // scale: upstream footprint cell
                            color: sizeTile.current ? root.mark : FluidTokens.indicatorDim
                        }
                        Text {
                            id: sizeLabel
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom; anchors.bottomMargin: 6 // scale: upstream label inset
                            text: sizeTile.modelData.replace("x", "×")
                            font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
                            color: sizeTile.current ? FluidTokens.widgetText : FluidTokens.widgetMuted
                        }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.board.setSize(root.board.selected, sizeTile.modelData) }
                    }
                }
            }

            // ── TILES ── every toggle there is, ticked when it is on this block; a newly ticked one goes to the end,
            // the arrows reorder.
            Text {
                visible: root.listed
                text: qsTr("Toggles")
                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption; font.weight: Font.DemiBold
                color: FluidTokens.widgetMuted
            }
            Column {
                visible: root.listed
                width: parent.width
                spacing: 2 // scale: upstream row gap
                Repeater {
                    model: root.listed ? Board.TILES : []
                    Rectangle {
                        id: tickRow
                        required property var modelData
                        readonly property int at: root.order.indexOf(modelData.key)
                        readonly property bool on: at >= 0
                        objectName: "inspectorTile-" + modelData.key
                        width: parent.width; height: 24 // scale: upstream tick row
                        radius: 8 // scale: upstream radiusSmall
                        color: tickHover.hovered ? Design.hover : "transparent"
                        Accessible.role: Accessible.CheckBox
                        Accessible.name: qsTr(modelData.name)
                        Accessible.checked: on
                        Accessible.onPressAction: root.board.toggleTile(root.board.selected, modelData.key)
                        Row {
                            anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 6; anchors.rightMargin: 6 // scale: upstream row inset
                            spacing: 8 // scale: upstream row gap
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 14; height: 14; radius: 4 // scale: upstream tick box
                                color: tickRow.on ? root.mark : "transparent"
                                border.color: tickRow.on ? root.mark : FluidTokens.widgetMuted; border.width: 1.5
                                Text {
                                    anchors.centerIn: parent
                                    visible: tickRow.on
                                    text: "󰄬"
                                    font.family: FluidTokens.iconFamily; font.pixelSize: 9 // scale: upstream tick
                                    color: Design.inkOn(root.mark)
                                }
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 16; horizontalAlignment: Text.AlignHCenter // scale: upstream glyph column
                                text: tickRow.modelData.icon
                                font.family: FluidTokens.iconFamily; font.pixelSize: 12 // scale: upstream glyph
                                color: tickRow.on ? root.mark : FluidTokens.widgetMuted
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 46 - (tickRow.on ? 44 : 0) // scale: upstream text room beside the arrows
                                text: qsTr(tickRow.modelData.name)
                                elide: Text.ElideRight
                                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
                                color: tickRow.on ? FluidTokens.widgetText : FluidTokens.widgetMuted
                            }
                        }
                        HoverHandler { id: tickHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.board.toggleTile(root.board.selected, tickRow.modelData.key) }
                        // After the row's tap, so a press on an arrow goes to the arrow.
                        Row {
                            anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter // scale: upstream arrow inset
                            visible: tickRow.on
                            spacing: 2 // scale: upstream arrow gap
                            Repeater {
                                model: [{ glyph: "󰅃", delta: -1, name: "earlier" }, { glyph: "󰅀", delta: 1, name: "later" }]
                                Rectangle {
                                    id: arrow
                                    required property var modelData
                                    readonly property bool usable: modelData.delta < 0 ? tickRow.at > 0 : tickRow.at < root.order.length - 1
                                    objectName: "inspectorMove-" + tickRow.modelData.key + "-" + modelData.name
                                    width: 20; height: 20; radius: 8 // scale: upstream arrow
                                    color: arrowHover.hovered && usable ? Design.line : "transparent"
                                    opacity: usable ? 1 : 0.3 // scale: upstream disabled arrow
                                    Text {
                                        anchors.centerIn: parent
                                        text: arrow.modelData.glyph
                                        font.family: FluidTokens.iconFamily; font.pixelSize: 11 // scale: upstream arrow glyph
                                        color: FluidTokens.widgetText
                                    }
                                    HoverHandler { id: arrowHover }
                                    // Takes the press even when unusable, so a tap doesn't fall through and untick the row.
                                    TapHandler {
                                        gesturePolicy: TapHandler.ReleaseWithinBounds
                                        onTapped: if (arrow.usable) root.board.moveTile(root.board.selected, tickRow.modelData.key, arrow.modelData.delta)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
