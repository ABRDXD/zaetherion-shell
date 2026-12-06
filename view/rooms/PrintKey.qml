import qs.view.cues
import qs.view.fluid
import qs.view.ui
import QtQuick
import QtQuick.Controls

// A square key in the lock's inks (Z259): the shape of Home's keys before Z256 (FButton's square), black with a white
// rule; hover, press, focus and `on` invert it to white. FButton reads the palette, and Home follows the lock's colours.
AbstractButton {
    id: root
    property string symbol
    property string hint
    property bool on: false
    property int iconSize: 22 // scale: FButton's glyph
    readonly property var ink: FluidTokens.deck
    readonly property bool lit: on || down || hovered || visualFocus
    implicitWidth: 38; implicitHeight: 38 // scale: FButton's square
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45 // scale: FButton's disabled ink
    Accessible.name: hint
    onClicked: Feedback.play("ui.click")
    background: Rectangle {
        color: root.lit ? root.ink.white : Qt.alpha(root.ink.shade, 0.94) // scale: FButton's backed fill
        border.width: 1
        border.color: root.activeFocus ? root.ink.white : Qt.alpha(root.ink.white, 0.42) // scale: the old outline's ink
    }
    contentItem: Item {
        MaterialSymbol {
            anchors.centerIn: parent
            visible: root.symbol !== "pause"
            text: root.symbol
            iconSize: root.iconSize
            color: root.lit ? root.ink.shade : root.ink.white
        }
        // The symbol font has no pause glyph that sits right; two bars, as FButton draws it.
        Row {
            anchors.centerIn: parent
            visible: root.symbol === "pause"
            spacing: root.iconSize * 0.16 // scale: FButton's pause bars
            Repeater {
                model: 2
                Rectangle {
                    width: root.iconSize * 0.22; height: root.iconSize * 0.7 // scale: FButton's pause bars
                    color: root.lit ? root.ink.shade : root.ink.white
                }
            }
        }
    }
    transform: Translate { y: root.down ? Design.pressNudge : 0 }
    ToolTip.visible: hovered && hint !== ""
    ToolTip.text: hint
    ToolTip.delay: 600 // scale: FButton's tooltip delay
}
