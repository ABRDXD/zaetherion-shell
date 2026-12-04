import QtQuick

// The lock deck is monochrome (owner, 3 Dec), in one of four tones (owner, 4 Dec): `tone` is one of
// view/lock/Deck.js's TONES, or any { curve (at most 12 values), steps, ink, paper }. As a layer.effect, the layer
// is `source` (shaders/locktone.frag).
ShaderEffect {
    required property var tone
    readonly property var v: tone.curve.concat([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]) // scale: padded to the shader's 12
    readonly property vector4d c0: Qt.vector4d(v[0], v[1], v[2], v[3])
    readonly property vector4d c1: Qt.vector4d(v[4], v[5], v[6], v[7])
    readonly property vector4d c2: Qt.vector4d(v[8], v[9], v[10], v[11])
    readonly property real count: tone.curve.length
    readonly property real steps: tone.steps ? 1 : 0
    readonly property vector3d ink: Qt.vector3d(tone.ink[0], tone.ink[1], tone.ink[2])
    readonly property vector3d paper: Qt.vector3d(tone.paper[0], tone.paper[1], tone.paper[2])
    fragmentShader: Qt.resolvedUrl("shaders/locktone.frag.qsb")
}
