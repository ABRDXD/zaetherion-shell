import QtQuick.Effects

// The Fluid lock's ground going out of focus as it wakes (docs/design/lock-deck): `blur` (0–1 of 64 px) and
// `brightness` (an offset, −1–1) are the caller's.
MultiEffect {
    blurEnabled: true
    blurMax: 64 // scale: up to the design's 30 px blur, with room
    autoPaddingEnabled: false
}
