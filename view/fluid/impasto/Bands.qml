pragma ComponentBehavior: Bound
import QtQuick
import qs.view.cues
import qs.view.fluid
import qs.view.ui

Item {
    id: root
    required property var bins
    required property color tint
    property int count: Math.max(1, Math.floor(width / 16))
    Repeater {
        model: root.count
        Rectangle {
            required property int index
            readonly property int bin: Math.floor(index * root.bins.length / root.count)
            readonly property real level: Math.max(0, Math.min(1, root.bins[bin] || 0))
            x: (index + 0.5) * root.width / root.count - width / 2
            anchors.bottom: parent.bottom
            width: Math.max(1, root.width / root.count * 0.62)
            height: Math.max(2, level * root.height)
            radius: width / 2
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(root.tint, 0.36) } // scale: translucent end of the October bars
                GradientStop { position: 1; color: root.tint }
            }
            Behavior on height { NumberAnimation { duration: Motion.feedback; easing.type: Motion.impastoEasing } }
        }
    }
}
