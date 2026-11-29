pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui

Item {
    id: face
    property var previousNote: null
    property var currentNote: null
    property real progress: 1
    implicitWidth: 338  // scale: approved desktop preset slot.
    implicitHeight: 178 // scale: approved desktop preset slot.
    Item {
        id: book
        width: 488
        height: 252
        anchors.centerIn: parent
        scale: Math.min(face.width / width, face.height / height)
        Repeater {
            model: 2
            Rectangle {
                required property int index
                x: 12 - index * 5
                y: 13 - index * 6
                width: book.width - 16
                height: book.height - 16
                radius: 1
                color: Qt.tint(Design.islandFill, Qt.alpha(Design.accent, 0.23 + 0.18 * index)) // scale: approved ink density in the printed margin and folds.
                border.color: Qt.alpha(Design.accent, 0.65) // scale: approved ink density in the printed margin and folds.
            }
        }
        Item {
            id: aperture
            width: book.width - 13
            height: book.height - 16
            clip: true
            // The crop and the pointer share a coordinate. Each row becomes the
            // new note precisely as the marker passes it on the printed rule.
            readonly property real topStop: 39
            readonly property real bottomStop: height - 22
            readonly property real travel: Math.max(0, Math.min(1, (face.progress - 0.10) / 0.75))
            readonly property real ruleY: topStop + (bottomStop - topStop) * travel
            readonly property int number: (face.progress >= 0.85 ? face.currentNote?.ordinal : face.previousNote?.ordinal) ?? 0
            AngularNotePage {
                anchors.fill: parent
                visible: face.progress > 0
                entry: face.currentNote
                ordinal: aperture.number
                count: face.currentNote?.count ?? 0
            }
            Item {
                id: oldInk
                y: face.progress === 0 ? 0 : face.progress === 1 ? aperture.height : aperture.ruleY
                width: aperture.width
                height: aperture.height - y
                clip: true
                visible: height > 0
                Loader {
                    width: aperture.width
                    height: aperture.height
                    y: -oldInk.y
                    active: oldInk.visible
                    sourceComponent: AngularNotePage {
                        entry: face.previousNote
                        ordinal: aperture.number
                        count: face.previousNote?.count ?? 0
                    }
                }
            }
            Canvas {
                id: margin
                anchors.fill: parent
                visible: face.progress > 0 && face.progress < 1
                property real phase: face.progress
                property color accent: Design.accent
                property color ink: Design.ink
                onPhaseChanged: requestPaint()
                onAccentChanged: requestPaint()
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.reset();
                    const y = aperture.ruleY, top = aperture.topStop;
                    const strength = Math.max(0, Math.min(1, phase / 0.10, (1 - phase) / 0.15));
                    c.globalAlpha = strength;
                    const rail = c.createLinearGradient(0, top - 1, 0, y + 1);
                    rail.addColorStop(0, Qt.alpha(accent, 0.40));
                    rail.addColorStop(1, accent); // scale: approved ink density in the printed margin and folds.
                    c.fillStyle = rail;
                    c.fillRect(16, top, 4, Math.max(1, y - top));
                    for (let n = 0; n < 5; n++) {
                        const tick = 52 + n * 32;
                        if (tick <= y) {
                            c.fillStyle = accent;
                            c.fillRect(12, tick - 1, 12, 2);
                        }
                    }
                    // A clipped flag sits on the physical margin, with a fine
                    // leading edge over the row currently changing underneath.
                    const edge = c.createLinearGradient(28, 0, 295, 0);
                    edge.addColorStop(0, Qt.alpha(accent, 0.94));
                    edge.addColorStop(1, Qt.alpha(accent, 0)); // scale: approved ink density in the printed margin and folds.
                    c.fillStyle = edge;
                    c.fillRect(28, y - 1, 267, 2);
                    c.fillStyle = accent;
                    c.beginPath();
                    c.moveTo(10, y - 7);
                    c.lineTo(23, y - 7);
                    c.lineTo(32, y);
                    c.lineTo(22, y + 6);
                    c.lineTo(10, y + 6);
                    c.closePath();
                    c.fill();
                    c.fillStyle = ink;
                    c.fillRect(15, y - 1, 8, 2);
                }
            }
        }
    }
}
