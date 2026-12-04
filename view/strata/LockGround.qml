import QtQuick

// The lock deck's ground (view/lock/LockDeck.qml, docs/design/lock-deck): the cover, blown up and drifting in two
// copies, the second blended by difference (shaders/lockground.frag). Sizes are the design's 1920 × 1080 px.
ShaderEffect {
    required property Item source
    property vector4d a: Qt.vector4d(2.2, 0, 0, 0)
    property vector4d b: Qt.vector4d(2.8, 0, 0, 0)
    property color ground: "black"
    property real gain: 0.78 // scale: the first grey tone's brightness(.78)
    readonly property vector2d size: Qt.vector2d(width, height)
    readonly property vector2d centre: Qt.vector2d(960, 540) // scale: the 800 px box at (560, 140) in the design
    readonly property real box: 800 // scale: the design's ground box
    fragmentShader: Qt.resolvedUrl("shaders/lockground.frag.qsb")
}
