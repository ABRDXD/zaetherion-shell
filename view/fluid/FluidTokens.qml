pragma Singleton
import QtQuick
import Quickshell
import qs.view.ui

// Fluid keeps its geometry and typeface. Both forms use the Reading first scale.
Singleton {
    // Impasto Modern and Analogue faces at their native logical pixel sizes.
    readonly property int widgetReading: 30
    readonly property int widgetMinimum: 16
    readonly property int widgetDisplay: 68
    readonly property int widgetCaption: 11
    readonly property int widgetBody: 13
    readonly property int fillet: 12
    readonly property int barHeight: 40
    readonly property int cardRadius: 22
    readonly property int street: 18
    // Impasto's default fontMono: the Mono cut keeps each glyph to one cell, which sets the icons' size.
    readonly property string iconFamily: "JetBrainsMono Nerd Font Mono"
    readonly property color widgetText: Design.readable(Design.ink, Design.islandFill)
    readonly property color widgetMuted: Design.readable(Design.muted, Design.islandFill)
    // Impasto's island indicators, white and dim on the always-black island (Theme.indicator, indicatorDim #4d4d4d).
    readonly property color indicator: widgetText
    readonly property color indicatorDim: Qt.tint(Design.islandFill, Qt.alpha(widgetText, 0.3))
    // What's on, chosen or current on the island: the palette's highlight, as Impasto's vivid accent reads on its black
    // island; the palette's own accent is a dark surface tint and sinks into the black. `onMark`: ink on top of it.
    readonly property color mark: Design.readable(Design.selected, Design.islandFill)
    readonly property color onMark: Design.inkOn(mark)
    // The dock's running dots: Impasto's fixed accent blue (Theme.accent), the owner's pick over the mark (5 Dec).
    readonly property color dockDot: "#0a84ff"
    readonly property var widgetInk: ({
        text: widgetText,
        muted: widgetMuted,
        raised: Design.hover, dim: Design.line, accent: Design.accent
    })
    readonly property int unit: 4
    readonly property int gap: 16
    readonly property int sectionGap: 32
    readonly property int controlHeight: 34
    readonly property int controlRadius: 8
    readonly property int imageRadius: 18
    readonly property int body: Design.body
    readonly property int caption: Design.caption
    readonly property int title: Design.headline
    readonly property int clock: Design.display
    readonly property int heading: Design.readout
    readonly property int lyric: 24
    readonly property int lyricEmphasis: 30
    readonly property string sans: "Inter"
    readonly property color base: Design.background
    readonly property color ink: Design.ink
    readonly property color secondary: Design.muted
    readonly property color accent: Design.accent
    readonly property color rule: Design.line
    readonly property color control: Design.hover
    readonly property int focusWidth: Design.focusMark.fluid
}
