import QtQuick
import QtQuick.Controls
import qs.view.ui
import qs.view.cues
import "FluidKeys.js" as Keys_

// A shared action on the continuous surface; separators carry the grouping.
Button {
    id: root
    property string detail: ""
    // The catalogue's forced state (Design.stateOf); empty in use.
    property string previewState: ""
    implicitHeight: FluidTokens.controlHeight
    implicitWidth: title.implicitWidth + note.implicitWidth + FluidTokens.gap * 2
    Accessible.name: text + (detail ? ", " + detail : "")
    hoverEnabled: true
    // Radix-style focus: the ring is for the keyboard only (a click does not take focus), Enter presses as Space
    // does, and ←/→ move along a row of sibling controls.
    focusPolicy: Qt.TabFocus
    // The same acknowledgement as Angular's FButton: the host's click sound, through the core's gate (Feedback).
    onClicked: Feedback.play("ui.click")
    Keys.onReturnPressed: root.click()
    Keys.onEnterPressed: root.click()
    Keys.onLeftPressed: event => { const to = Keys_.sibling(root, -1); if (to) to.forceActiveFocus(Qt.TabFocusReason); else event.accepted = false; }
    Keys.onRightPressed: event => { const to = Keys_.sibling(root, 1); if (to) to.forceActiveFocus(Qt.TabFocusReason); else event.accepted = false; }
    Keys.onUpPressed: event => { const to = Keys_.along(root, false); if (to) to.forceActiveFocus(Qt.TabFocusReason); else event.accepted = false; }
    Keys.onDownPressed: event => { const to = Keys_.along(root, true); if (to) to.forceActiveFocus(Qt.TabFocusReason); else event.accepted = false; }
    opacity: enabled ? 1 : 0.5
    // A press settles the control to Design.pressScale and lets it back, on Motion.pressIn / pressOut.
    scale: Design.stateOf(root) === "press" ? Design.pressScale : 1
    Tween on scale {
        scope: root
        NumberAnimation { duration: Design.stateOf(root) === "press" ? Motion.pressIn : Motion.pressOut; easing.type: Motion.roles.settle.easing }
    }
    background: Rectangle {
        // The state rule's reach, moving on the feedback beat (audit F5: it snapped).
        color: Qt.alpha(FluidTokens.control, Design.reachOf(root))
        radius: FluidTokens.controlRadius
        border.width: Design.focused(root) ? FluidTokens.focusWidth : 0
        border.color: Design.focusColor
        Tween on color { scope: root; ColorAnimation { duration: Motion.feedback; easing.type: Motion.roles.feedback.easing } }
    }
    contentItem: Item {
        FluidText {
            id: title
            anchors.left: parent.left
            anchors.right: note.left
            anchors.rightMargin: FluidTokens.gap
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            elide: Text.ElideRight
        }
        FluidText {
            id: note
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, parent.width * 0.45)
            text: root.detail
            color: FluidTokens.secondary
            font.pixelSize: FluidTokens.caption
            elide: Text.ElideRight
        }
    }
}
