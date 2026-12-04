import QtQuick.Effects

// The lock deck's frost (docs/design/lock-deck, layer 3): what lies behind the type blurred by 64 px and darkened to
// about 0.8 (LockDeck sets the tone's), only through `maskSource` (seven soft ellipses round the hours, the minutes and the lyric).
MultiEffect {
    blurEnabled: true
    blur: 1; blurMax: 64 // scale: the design's 64 px frost
    brightness: -0.2 // scale: the design's brightness(.8)
    maskEnabled: true
    maskThresholdMin: 0.5; maskSpreadAtMin: 1 // scale: the ellipses' soft falloff passes through
    autoPaddingEnabled: false
}
