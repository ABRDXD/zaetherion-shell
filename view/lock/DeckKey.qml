pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import qs.view.fluid

// One of the deck's piano keys (docs/design/lock-deck): a cap on a 3 px hard base that travels down when pressed or
// latched, with an optional lamp. The legend is the key's children, centred, travelling with the cap. Used by the
// transport, the unlock key and the power keys.
AbstractButton {
    id: key
    default property alias legend: face.data
    // Held down while true (play while playing, a power key once armed).
    property bool latched: false
    readonly property bool sunk: pressed || latched
    // "": none; "centre": 14 × 3 at the top (the transport's play); "corner": 10 × 3 at the top right (power).
    property string lamp: ""
    readonly property var ink: FluidTokens.deck
    implicitWidth: face.implicitWidth + leftPadding + rightPadding
    implicitHeight: 60 // scale: the design's key
    focusPolicy: Qt.TabFocus
    hoverEnabled: true
    Accessible.name: text
    background: Item {
        Rectangle { y: 3; width: parent.width; height: parent.height; color: key.ink.shade; visible: !key.sunk } // scale: the key's 3 px hard base
        Rectangle {
            id: cap
            y: key.sunk ? 3 : 0 // scale: a key travels 3 px
            width: parent.width; height: parent.height
            radius: 1 // scale: the design's key corner
            gradient: Gradient {
                GradientStop { position: 0; color: key.sunk ? key.ink.keyDownTop : key.hovered ? key.ink.keyHoverTop : key.ink.keyTop }
                GradientStop { position: 1; color: key.sunk ? key.ink.keyDownBottom : key.hovered ? key.ink.keyHoverBottom : key.ink.keyBottom }
            }
            Rectangle { width: parent.width; height: 1; visible: !key.sunk; color: Qt.alpha(key.ink.white, 0.2) } // scale: the key's top light
            Rectangle {
                width: parent.width; height: 5; visible: key.sunk // scale: the pressed key's inset
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.alpha(key.ink.shade, 0.75) } // scale: the pressed key's inset
                    GradientStop { position: 1; color: "transparent" }
                }
            }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 2; color: Qt.alpha(key.ink.shade, 0.6); visible: !key.sunk } // scale: the key's lower edge
            Rectangle {
                objectName: "deckLamp"
                visible: key.lamp !== ""
                x: key.lamp === "corner" ? parent.width - 8 - width : (parent.width - width) / 2 // scale: the power key's lamp sits 8 px in
                y: 6 // scale: the design's lamp
                width: key.lamp === "corner" ? 10 : 14; height: 3 // scale: the design's lamps
                color: key.sunk ? key.ink.lampOn : key.ink.lampOff
            }
        }
        Rectangle {
            anchors.fill: cap; anchors.margins: -5 // scale: 2 px outline, 3 px off
            color: "transparent"
            border.width: 2; border.color: key.ink.white // scale: the design's focus ring
            visible: key.visualFocus
        }
    }
    contentItem: Item {
        Item {
            id: face
            anchors.centerIn: parent
            anchors.verticalCenterOffset: key.sunk ? 3 : 0 // scale: the print travels with the key
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
            width: implicitWidth; height: implicitHeight
        }
    }
}
