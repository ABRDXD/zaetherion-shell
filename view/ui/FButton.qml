import qs.view.cues
import QtQuick
import QtQuick.Controls
import Quickshell

AbstractButton {
    id: root
    property string symbol: ""
    property string label: ""
    property string hint: ""
    property bool selected: false
    property bool primary: false
    property bool danger: false
    property int iconSize: 22
    property color baseColor: Design.buttonSurface
    property color outlineColor: Design.line
    // The catalogue's forced state (Design.stateOf); empty in use.
    property string previewState: ""
    implicitHeight: 38
    implicitWidth: symbol === "" ? textLabel.implicitWidth + 22 : label === "" ? 38 : textLabel.implicitWidth
                                                                                 + 49
    hoverEnabled: true
    leftPadding: 10
    rightPadding: 10
    topPadding: 5
    bottomPadding: 5
    opacity: enabled ? 1 : 0.45
    Accessible.name: label || hint
    // The host's own click sound, through the core's gate (Feedback).
    onClicked: Feedback.play("ui.click")
    // Hover, press and selection wipe the button to ink (the sheet's inversion); selection adds the rules.
    // Primary and danger buttons keep their own fills.
    readonly property bool plain: !primary && !danger
    readonly property real wipeProgress: wipe.progress
    readonly property color contentColor: danger ? Design.danger : primary ? Design.readable(Design.background, Design.selected) : wipe.ink
    background: Item {
        property alias frame: frame
        FFrame {
            id: frame
            anchors.fill: parent
            fillColor: root.danger ? Qt.alpha(Design.danger, root.hovered ? 0.25 : 0.12) : root.primary ? Design.selected : root.baseColor
            lineColor: Design.focused(root) ? Design.focusColor : root.danger ? Design.danger : root.selected ? Design.ink : root.outlineColor
            sunk: root.selected || Design.stateOf(root) === "press"
            Tween on fillColor {
                scope: root
                ColorAnimation {
                    duration: Motion.feedback
                    easing.type: Motion.roles.feedback.easing
                }
            }
        }
        Wipe {
            id: wipe
            anchors.fill: parent
            scope: root
            // The state rule: hover and press wipe as far as Design.reach takes them; selection all the way.
            progress: root.plain ? Math.max(root.selected ? 1 : 0, Design.reachOf(root)) : 0
            ruled: root.plain && root.selected
        }
    }
    // Explicit glyph box avoids font baseline metrics shifting icon-only controls.
    contentItem: Item {
        Row {
            anchors.centerIn: parent
            spacing: 7
            Item {
                visible: root.symbol !== ""
                width: root.iconSize
                height: root.iconSize
                MaterialSymbol {
                    visible: root.symbol !== "pause"
                    anchors.fill: parent
                    text: root.symbol
                    iconSize: root.iconSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: root.contentColor
                }
                Row {
                    visible: root.symbol === "pause"
                    anchors.centerIn: parent
                    spacing: root.iconSize * 0.16
                    Repeater {
                        model: 2
                        Rectangle {
                            width: root.iconSize * 0.22
                            height: root.iconSize * 0.7
                            color: root.contentColor
                        }
                    }
                }
            }
            FText {
                id: textLabel
                visible: root.label !== ""
                text: root.label
                width: Math.min(implicitWidth, Math.max(0, root.availableWidth - (root.symbol !== "" ? 27 :
                                                                                                       0)))

                height: root.iconSize
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: Design.control
                color: root.contentColor
            }
        }
    }
    transform: Translate {
        // With relief a key held or chosen sits pressed into its slab (the frame shows only a sliver of edge).
        y: frame.raised && frame.sunk ? Design.slab * 0.75 : Design.stateOf(root) === "press" ? Design.pressNudge : 0 // scale: the slab less its sliver
        // In quick, out a little slower (Motion.pressIn / pressOut), so the press reads as a press.
        Tween on y {
            scope: root
            NumberAnimation { duration: Design.stateOf(root) === "press" ? Motion.pressIn : Motion.pressOut; easing.type: Motion.roles.settle.easing }
        }
    }
    ToolTip.visible: hovered && hint !== ""
    ToolTip.text: hint
    ToolTip.delay: 600
}
