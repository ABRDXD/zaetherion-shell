// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C A R D
// │   a surface for grouped content
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: Design roles for the veil and hairline (components/Card.qml).

import QtQuick
import qs.view.ui
import qs.view.fluid

// A rounded surface with a hairline; its content sits inside the padding.
Rectangle {
    id: root
    default property alias content: inner.data
    property int padding: 14 // scale: upstream Card padding
    radius: 12 // scale: upstream radiusMedium
    color: Design.hover
    border.color: Design.line
    border.width: 1
    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: root.padding
    }
}
