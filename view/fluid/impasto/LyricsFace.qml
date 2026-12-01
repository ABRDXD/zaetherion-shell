// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L Y R I C S   F A C E                                                  │
// │   the words of what is playing · the sung line held in the middle        │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: fed by a lines list and the current index from LyricsDomain; the
// edge mask (an effect shader, which lives in view/strata here) becomes a per-line opacity by distance
// from the edges, over the same 20 % bands.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.cues
import qs.view.fluid

// Only the words, the same in every theme: the player is its own widget. In
// every family the lines running past, with the sung one held in the middle
// and the ones around it fading. With no line to show, the reason, where the
// lines would be.
Item {
    id: root
    property string family: "2x2" // scale: a face family, not a font
    property var lines: []
    property int current: -1
    property bool synced: true
    property string reason: ""

    readonly property int padding: root.width > 300 ? 22 : 18 // scale: WidgetFace padding
    readonly property int size: root.family === "2x2" ? 16 // scale: LyricsFace type by family
        : root.family === "8x2" ? 22 : root.family === "4x4" ? 21 : 19 // scale: LyricsFace type by family

    Text {
        anchors.centerIn: lines
        width: lines.width
        visible: root.lines.length === 0
        text: root.reason
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        font.family: FluidTokens.sans
        font.pixelSize: root.size
        font.weight: Font.Bold
        color: FluidTokens.widgetMuted
    }

    ListView {
        id: lines
        anchors.fill: parent
        anchors.leftMargin: root.padding; anchors.rightMargin: root.padding
        anchors.topMargin: 8; anchors.bottomMargin: 8 // scale: LyricsFace inset
        clip: true
        visible: root.lines.length > 0
        model: root.lines
        spacing: Math.round(root.size / 2)
        interactive: false
        currentIndex: root.synced ? root.current : -1
        highlightRangeMode: root.synced ? ListView.StrictlyEnforceRange : ListView.NoHighlightRange
        preferredHighlightBegin: height / 2 - root.size
        preferredHighlightEnd: height / 2 + root.size
        highlightMoveDuration: Motion.impastoMorph
        header: Item { width: 1; height: root.synced ? lines.height / 2 : root.padding }
        footer: Item { width: 1; height: lines.height / 2 }

        delegate: Text {
            id: verse
            required property var modelData
            required property int index
            readonly property int away: root.current < 0
                ? (root.synced ? verse.index + 1 : 1)
                : Math.abs(verse.index - root.current)
            // The mask: clear in the middle 60 %, fading to nothing over the outer 20 % each side.
            readonly property real middle: (verse.y - lines.contentY + verse.height / 2) / Math.max(1, lines.height)
            readonly property real edge: Math.max(0, Math.min(1, Math.min(middle, 1 - middle) / 0.2))
            width: lines.width
            text: verse.modelData.text !== "" ? verse.modelData.text : "♪"
            wrapMode: Text.Wrap
            font.family: FluidTokens.sans
            font.pixelSize: root.size
            font.weight: Font.Bold
            color: FluidTokens.widgetText
            opacity: verse.edge * strength
            property real strength: verse.away === 0 ? 1 : Math.max(0.2, 0.45 - 0.1 * (verse.away - 1)) // scale: LyricsFace falloff
            Tween on strength { NumberAnimation { duration: Motion.impastoMorph; easing.type: Motion.impastoEasing } }
        }
    }
}
