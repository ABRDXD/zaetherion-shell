import QtQuick
import QtQuick.Controls
import qs.view.ui
import qs.view.cues
import "FluidKeys.js" as Keys_

Button {
    id: root
    property bool selected: false
    property bool primary: false
    // The catalogue's forced state (Design.stateOf); empty in use.
    property string previewState: ""
    implicitHeight: FluidTokens.controlHeight
    implicitWidth: label.implicitWidth + FluidTokens.gap * 2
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
    Accessible.name: text
    Accessible.role: Accessible.Button
    Accessible.checkable: checkable
    Accessible.checked: selected
    opacity: enabled ? 1 : 0.5
    // A press settles the control to Design.pressScale and lets it back, on Motion.pressIn / pressOut.
    scale: Design.stateOf(root) === "press" ? Design.pressScale : 1
    Tween on scale {
        scope: root
        NumberAnimation { duration: Design.stateOf(root) === "press" ? Motion.pressIn : Motion.pressOut; easing.type: Motion.roles.settle.easing }
    }
    background: Rectangle {
        radius: FluidTokens.controlRadius
        // The state rule: the tint toward `control` goes as far as Design.reach takes it (selection all the way),
        // and moves on the feedback beat as FButton's wipe does (audit F5: it snapped).
        color: root.primary ? FluidTokens.accent
            : Qt.tint(FluidTokens.base, Qt.alpha(FluidTokens.control, Math.max(root.selected ? 1 : 0, Design.reachOf(root))))
        border.width: Design.focused(root) ? FluidTokens.focusWidth : 1
        border.color: Design.focused(root) ? Design.focusColor : root.selected ? FluidTokens.accent : FluidTokens.rule
        Tween on color { scope: root; ColorAnimation { duration: Motion.feedback; easing.type: Motion.roles.feedback.easing } }
    }
    contentItem: FluidText {
        id: label
        font.pixelSize: Design.control
        text: root.text
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: root.primary ? Design.readable(FluidTokens.base, FluidTokens.accent) : FluidTokens.ink
        elide: Text.ElideRight
    }
}
