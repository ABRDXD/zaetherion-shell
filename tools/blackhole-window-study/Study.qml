//@ pragma UseQApplication
// Off-axis study of the overview's black hole (view/strata/BlackHole.qml): renders it from several eye positions, over a stand-in sky.
import QtQuick
import Quickshell
import qs.view.strata
ShellRoot {
    id: root
    readonly property string out: Quickshell.env("BH_OUT") ?? "/tmp"
    readonly property var eyes: [[0, 0], [-1, 0], [1, 0], [0, -1], [0, 1], [0.7, 0.7]]
    property int shot: 0
    FloatingWindow {
        implicitWidth: 960
        implicitHeight: 600
        color: "black"
        Item {
            id: stage
            anchors.fill: parent
            // A stand-in for the Medium: a grid, so the bending and the shadow read.
            Canvas {
                id: grid
                anchors.fill: parent
                onPaint: {
                    const g = getContext("2d");
                    g.fillStyle = "#1b2430"; g.fillRect(0, 0, width, height);
                    g.strokeStyle = "#3d5a73"; g.lineWidth = 1;
                    for (let x = 0; x < width; x += 32) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, height); g.stroke(); }
                    for (let y = 0; y < height; y += 32) { g.beginPath(); g.moveTo(0, y); g.lineTo(width, y); g.stroke(); }
                }
            }
            ShaderEffectSource { id: sight; sourceItem: grid; hideSource: true; live: false }
            BlackHole {
                id: hole
                anchors.fill: parent
                sky: sight
                radius: 70
                elevation: 45
                time: 3
                accent: "#e0705a"
                hot: "#f4ead8"
                background: "#151c24"
                viewer: root.shot < root.eyes.length ? Qt.vector2d(root.eyes[root.shot][0], root.eyes[root.shot][1]) : Qt.vector2d(0, 0)
            }
        }
        Timer {
            interval: 700
            running: true
            repeat: true
            onTriggered: stage.grabToImage(r => {
                r.saveToFile(root.out + "/" + root.shot + ".png");
                if (++root.shot >= root.eyes.length) Qt.quit();
            })
        }
    }
}
