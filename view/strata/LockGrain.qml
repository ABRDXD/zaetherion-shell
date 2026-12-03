import QtQuick

// The lock deck's grain (view/lock/LockDeck.qml): still noise laid over the poster (shaders/lockgrain.frag).
ShaderEffect {
    readonly property vector2d size: Qt.vector2d(width, height)
    fragmentShader: Qt.resolvedUrl("shaders/lockgrain.frag.qsb")
}
