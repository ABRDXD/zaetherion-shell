import QtQuick
import qs.view.fluid

// The sunken bezel joined piano keys sit in (docs/design/lock-deck): 3 px padding, 2 px joints, a dark sunk top and a
// light lower edge. Its children are the keys, in a row.
Rectangle {
    id: bezel
    default property alias keys: row.data
    readonly property var ink: FluidTokens.deck
    width: row.width + 6; height: row.height + 6 // scale: 3 px padding
    radius: 2 // scale: the bezel's corner
    color: ink.bezel
    Rectangle { anchors.top: parent.bottom; x: 1; width: parent.width - 2; height: 1; color: Qt.alpha(bezel.ink.white, 0.14) } // scale: the bezel's lower light
    Rectangle {
        width: parent.width; height: 4 // scale: the bezel's sunken top
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(bezel.ink.shade, 0.9) } // scale: sunk
            GradientStop { position: 1; color: "transparent" }
        }
    }
    Row {
        id: row
        x: 3; y: 3 // scale: the bezel's padding
        spacing: 2 // scale: the joints between keys
    }
}
