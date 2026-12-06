pragma ComponentBehavior: Bound
import QtQuick
import qs.view.fluid
import "Deck.js" as Deck

// Type set top to bottom (tate), as vertical-rl does: CJK upright in vertical forms, Latin runs on their side.
// The lock deck's own column (LockDeck's inline Tate) as a part, for Home's spread and the island (Z256).
// shortcut: LockDeck still has its inline copy (the lock is left alone while its transitions are studied); switch it
// to this part when that work merges.
Column {
    id: tate
    property string text
    property int size: 16 // scale: a caption's tate
    property real tracking: 0
    property color tint: FluidTokens.deck.white
    property int weight: Font.Medium
    property string family: FluidTokens.deckMincho
    spacing: tracking
    Accessible.role: Accessible.StaticText
    Accessible.name: text
    Repeater {
        model: Deck.runs(tate.text)
        Item {
            id: run
            required property var modelData
            width: run.modelData.upright ? tate.size : face.height
            height: run.modelData.upright ? tate.size : face.width
            anchors.horizontalCenter: parent?.horizontalCenter
            Text {
                id: face
                anchors.centerIn: parent
                rotation: run.modelData.upright ? 0 : 90 // scale: vertical-rl lays Latin on its side
                text: run.modelData.text
                textFormat: Text.PlainText
                color: tate.tint
                font.family: tate.family
                font.pixelSize: tate.size
                font.weight: tate.weight
                font.letterSpacing: run.modelData.upright ? 0 : tate.tracking
                font.features: run.modelData.upright ? { "vert": 1 } : {} // scale: OpenType on/off
            }
        }
    }
}
