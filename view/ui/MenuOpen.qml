import QtQuick

// A menu opening from its origin and folding back into it on exit (POLISH_PLAN P3.4, audit S5/G9). The menu
// grows from where it was asked for (the pointer), even when it was moved to stay on screen, as it fades in, and
// shrinks back there as it leaves. `presence` is the menu's appear part (0 gone … 1 open); at 1 nothing changes.
//
//     MenuOpen { id: open; presence: sheet.presence; origin: Qt.point(at.x - menu.x, at.y - menu.y) }
//     Item { opacity: open.value; transform: open.grow }
//
// Today's look: the old 0.96 → 1 grow and a plain fade. `from` is Astra's to tune with the menu skins.
QtObject {
    id: root
    property real presence: 1
    // Where the menu was asked for, in the menu's own coordinates.
    property point origin: Qt.point(0, 0)
    property real from: 0.96 // scale: the menu's size at presence 0, as a fraction; today's value
    readonly property real value: presence
    readonly property real size: from + (1 - from) * presence
    readonly property Scale grow: Scale {
        origin.x: root.origin.x
        origin.y: root.origin.y
        xScale: root.size
        yScale: root.size
    }
}
