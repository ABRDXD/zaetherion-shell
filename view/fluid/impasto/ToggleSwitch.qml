// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   T O G G L E   S W I T C H
// │   the knob slides, so the switch shows which way it went
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: Design roles (components/ToggleSwitch.qml).

import QtQuick
import qs.view.ui
import qs.view.cues
import qs.view.fluid

Rectangle {
    id: root
    property bool checked: false
    property string label: ""
    signal toggled(bool checked)
    implicitWidth: 40; implicitHeight: 22 // scale: upstream ToggleSwitch
    radius: height / 2
    opacity: enabled ? 1 : 0.45 // scale: upstream unavailable dim
    color: checked ? FluidTokens.mark : Design.hover
    border.color: checked ? FluidTokens.mark : Design.line
    border.width: 1
    Tween on color { scope: root; ColorAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoTintEasing } }
    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checked: checked
    Accessible.onToggleAction: if (enabled) toggled(!checked)
    Rectangle {
        y: 3 // scale: upstream knob inset
        x: root.checked ? root.width - width - 3 : 3 // scale: upstream knob inset
        width: root.height - 6; height: width // scale: upstream knob inset
        radius: width / 2
        color: root.checked ? FluidTokens.onMark : FluidTokens.widgetMuted
        Tween on x { scope: root; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
    }
    MouseArea {
        anchors.fill: parent
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
