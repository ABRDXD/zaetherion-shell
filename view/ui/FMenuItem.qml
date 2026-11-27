import QtQuick
import QtQuick.Controls
import qs.view.cues

// One menu row (POLISH_PLAN P3.4, audit S5/G9): the behaviour here, the look in a skin.
// - Choosing (click, or `choose()` from a menu's Return key) flashes the row, then emits `chosen`. Menus act on
//   `chosen`, not `clicked`, so the flash plays before the menu folds. The flash lasts the `choose` role, 0 today:
//   `chosen` fires at once, as before, until Astra sets it.
// - The look is `skin`, picked per form from `skins`. Today both forms wear MenuRowWipe (the sheet's wipe).
//   Z86's Angular band and Fluid rail drop in as two more skins; a skin reads `row` (label, detail, lit, flash,
//   down) and keeps no behaviour of its own.
// - Opening from the menu's origin and folding on exit is the menu's: MenuOpen.
AbstractButton {
    id: root
    property string label: ""
    property string detail: ""
    // The catalogue's forced state (Design.stateOf); empty in use.
    property string previewState: ""
    // 0 … 1 as the chosen row's flash plays, back to 0 once it's chosen; a skin draws it.
    readonly property real flash: flashCue.value
    readonly property bool flashing: flashRun.running
    // The state rule's reach; in a menu the focused row is the current one, so focus lights it too, and a
    // chosen row stays lit while it flashes.
    readonly property bool lit: Design.reachOf(root) > 0 || Design.focused(root) || flashing
    // Astra's seam: a skin per form (Design.form). Missing forms fall back to today's.
    property var skins: ({ angular: wipeSkin, fluid: wipeSkin })
    property Component skin: skins[Design.form] ?? wipeSkin
    signal chosen()
    implicitHeight: 30
    implicitWidth: 220
    hoverEnabled: true
    padding: 0
    opacity: enabled ? 1 : 0.45
    Accessible.name: label

    function choose() {
        if (!enabled || flashRun.running) return;
        if (Motion.choose <= 0) {
            chosen();
            return;
        }
        flashRun.restart();
    }
    onClicked: {
        Feedback.play("ui.click");
        choose();
    }
    // The wait before `chosen` is a timing (as `hold` is); the flash a skin draws rides a cue over the same length.
    Timer {
        id: flashRun
        interval: Math.max(1, Motion.choose)
        onTriggered: root.chosen()
    }
    readonly property Cue flashCue: Cue {
        on: flashRun.running
        name: "menu.choose"
        scope: root
        enter: Motion.choose
        exit: 0 // scale: the flash ends the moment the row is chosen
        easing: Motion.roles.choose.easing
    }
    Component {
        id: wipeSkin
        MenuRowWipe { row: root }
    }
    background: null
    contentItem: Loader {
        sourceComponent: root.skin
    }
    transform: Translate { y: root.down ? 1 : 0 }
}
