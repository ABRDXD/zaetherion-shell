import QtQuick

// FMenuItem's skin today, in both forms (MONTAGE.md §4.4): a ruled line with a small square node and the label;
// a lit row wipes to ink and sets the pointer beside it. `detail` is a right-aligned caption.
// A skin reads its row (label, detail, lit, flash, down) and draws; it holds no behaviour (P3.4).
Item {
    id: skin
    required property Item row
    Rectangle {
        x: 16
        anchors.bottom: parent.bottom
        width: parent.width - 16
        height: 1
        color: Qt.alpha(Design.line, 0.7)
    }
    Wipe {
        id: wipe
        x: 16
        width: parent.width - 16
        height: parent.height
        scope: skin.row
        on: skin.row.lit
    }
    Pointer {
        x: 1
        anchors.verticalCenter: parent.verticalCenter
        visible: skin.row.lit
    }
    Rectangle {
        x: 26
        anchors.verticalCenter: parent.verticalCenter
        width: 5
        height: 5
        color: wipe.inverted ? wipe.ink : Design.accent
    }
    FText {
        x: 40
        width: parent.width - x - detailText.width - 12
        anchors.verticalCenter: parent.verticalCenter
        text: skin.row.label
        font.pixelSize: Design.control
        color: wipe.ink
    }
    FText {
        id: detailText
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        visible: text !== ""
        text: skin.row.detail
        technical: true
        color: wipe.inverted ? wipe.ink : Design.muted
    }
}
