import QtQuick

// A full poster sheet carrying one native figure, measured before applying this item's transform.
// Coordinates for the captured strokes stay in logical output pixels, including the letterbox.
Item {
    id: root
    required property var pull
    required property Item label
    required property Item output
    required property real fit
    required property real wakeProgress
    property bool minutes: false
    readonly property rect sourceBox: (minutes ? pull?.origin?.minutes : pull?.origin?.hours) ?? Qt.rect(0, 0, 0, 0)
    readonly property rect targetBox: {
        const wake = wakeProgress // mapToItem also depends on the label's animated ancestor transforms
        const rect = label.mapToItem(root, Qt.rect(0, 0, label.width, label.height))
        return parent.mapToItem(output, rect)
    }
    readonly property rect moving: {
        if (!pull?.traveling) return targetBox
        const slip = sourceBox.height * (minutes ? 3 : -0.75) * pull.spread // scale: split at the colon, proportional to the desktop reading
        return Qt.rect(pull.mix(sourceBox.x + slip, targetBox.x, pull.swing), pull.mix(sourceBox.y, targetBox.y, pull.swing),
                       pull.mix(sourceBox.width, targetBox.width, pull.swing), pull.mix(sourceBox.height, targetBox.height, pull.swing))
    }
    readonly property real sx: targetBox.width > 0 ? moving.width / targetBox.width : 1
    readonly property real sy: targetBox.height > 0 ? moving.height / targetBox.height : 1
    x: pull?.traveling && fit > 0 ? (moving.x - targetBox.x) / fit : 0
    y: pull?.traveling && fit > 0 ? (moving.y - targetBox.y) / fit : 0
    transform: Scale {
        origin.x: (root.targetBox.x - (root.output.width - root.width * root.fit) / 2) / (root.fit || 1)
        origin.y: (root.targetBox.y - (root.output.height - root.height * root.fit) / 2) / (root.fit || 1)
        xScale: root.sx; yScale: root.sy
    }
    opacity: pull?.printed ?? 1
}
