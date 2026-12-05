import QtQuick

// Figures (Z247): a figure whose changed characters are replaced one by one in the language's direction (a clock's
// minute: only the last digit moves), the rest standing still. Slots are aligned from the right, as RollingDigits'
// are, each at its own character's width. `delegate` is a Text with `property var value`, styled by the caller.
// `sense` +1 moves forward (a clock), −1 back (a countdown).
Row {
    id: root
    property string text
    property Component delegate
    property int sense: 1
    property bool fluid: false
    property string name: "figures"
    property Item scope: root
    layoutDirection: Qt.RightToLeft
    Repeater {
        model: root.text.length
        Item {
            id: slot
            required property int index
            readonly property string glyph: root.text.charAt(root.text.length - 1 - index)
            width: probe.item?.implicitWidth ?? 0
            height: probe.item?.implicitHeight ?? 0
            // The character's own size, unseen.
            Loader {
                id: probe
                visible: false
                sourceComponent: root.delegate
                onLoaded: item.value = Qt.binding(() => slot.glyph)
            }
            Replace {
                anchors.fill: parent
                value: slot.glyph
                // With Motion.follow, the last digit first (an odometer): its place counts the digits to its right.
                order: (root.text.slice(root.text.length - slot.index).match(/[0-9]/g) ?? []).length
                sound: /[0-9]/.test(slot.glyph) ? "tick" : ""
                delegate: root.delegate
                sense: root.sense
                axis: "y"
                fluid: root.fluid
                name: root.name
                scope: root.scope
            }
        }
    }
}
