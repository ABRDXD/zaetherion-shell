import QtQuick.Effects

// The lock deck: show the source only through `maskSource`'s alpha (the hours as a window onto the cover, the frost
// only round the type). A soft spread keeps antialiased glyph edges.
MultiEffect {
    maskEnabled: true
    maskThresholdMin: 0.5; maskSpreadAtMin: 1 // scale: the mask's alpha passes through as it is
    autoPaddingEnabled: false
}
