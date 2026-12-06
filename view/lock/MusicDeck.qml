pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Shapes
import qs.view.cues
import qs.view.fluid
import qs.view.strata
import qs.view.ui
import "Deck.js" as Deck

// The deck (docs/design/lock-deck): on a 12-column grid, the sleeve wearing its obi (columns 1–4), the tuning scale
// (5–8), three joined piano keys with play latching down while playing (9–10), the tape counter (11–12). The lock's
// deck as a part, for the lock (LockDeck; Home had it until Z259 brought back its media strip). It only shows and
// asks: `media(action)` with "previous", "toggle", "next".
Item {
    id: root
    // A MediaDomain player: { title, artist, artUrl, length, playing, canPrevious, canToggle, canNext }, or null.
    property var track: null
    property real position: 0
    property real battery: -1 // 0–1; below 0 hides the line under the counter
    property bool gpu: false
    // The keys' object names, so a room keeps its own (Home: "home.previous", "home.play", "home.next").
    property var keyNames: ({ previous: "deckKey-previous", toggle: "deckKey-toggle", next: "deckKey-next" })
    signal media(string action)
    readonly property var ink: FluidTokens.deck
    readonly property url cover: track?.artUrl || track?.art || ""
    readonly property real length: track?.length ?? 0
    readonly property bool playing: track?.playing === true
    readonly property real column: (width - 11 * 24) / 12 // scale: 12 columns, 24 px gutters
    function at(n) { return (column + 24) * n } // scale: gutter
    function span(n) { return column * n + 24 * (n - 1) } // scale: gutter
    implicitHeight: 104 // scale: the design's deck

    component Small: Text {
        textFormat: Text.PlainText
        font.family: FluidTokens.deckSans
        font.pixelSize: 13 // scale: the design's small deck type
        font.features: { "tnum": 1 } // scale: tabular figures
        color: Qt.alpha(root.ink.white, 0.55) // scale: the design's small deck type
    }

    // Cover, columns 1–4: the sleeve wearing its obi, two inner sleeves behind, then title and artist.
    Row {
        anchors.verticalCenter: parent.verticalCenter
        width: root.span(4)
        spacing: 24 // scale: the design's sleeve gap
        Item {
            width: 124; height: 96 // scale: sleeve and its two steps
            layer.enabled: root.gpu
            layer.effect: LockDeckShadow { shadowVerticalOffset: 2; blurMax: 4; shadowOpacity: 0.5 } // scale: the sleeve's near 0 2 4 shadow
            Item {
                anchors.fill: parent
                layer.enabled: root.gpu
                layer.effect: LockDeckShadow { shadowVerticalOffset: 16; blurMax: 32; shadowOpacity: 0.6 } // scale: the sleeve's 0 16 32 shadow
                Rectangle { x: 28; width: 96; height: 96; color: root.ink.sleeveFar } // scale: the far inner sleeve
                Rectangle { x: 14; width: 96; height: 96; color: root.ink.sleeveNear } // scale: the near inner sleeve
                Rectangle {
                    width: 96; height: 96 // scale: the design's sleeve
                    color: root.ink.sleeveNear
                    Image {
                        objectName: "deckSleeve"
                        anchors.fill: parent
                        source: root.cover
                        sourceSize: Qt.size(192, 192) // scale: twice the sleeve
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Rectangle { width: parent.width; height: 1; color: Qt.alpha(root.ink.white, 0.25) } // scale: the sleeve's top light
                    Rectangle {
                        x: 8; width: 17; height: parent.height // scale: the obi, 17 px, 8 px in
                        color: root.ink.obi
                        clip: true
                        Rectangle { anchors.left: parent.right; width: 1; height: parent.height; color: Qt.alpha(root.ink.shade, 0.35) } // scale: the obi's edge
                        DeckTate {
                            anchors.centerIn: parent
                            text: (root.track?.title ?? "") + "　" + (root.track?.artist ?? "")
                            size: 9; tracking: 1.8 // scale: 9 px Mincho, 0.2em
                            tint: root.ink.obiInk
                        }
                    }
                }
            }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: root.span(4) - 148 // scale: after the sleeve and its gap
            spacing: 4 // scale: the design's title gap
            Text {
                width: parent.width
                text: root.track?.title ?? qsTr("Nothing playing")
                textFormat: Text.PlainText; elide: Text.ElideRight
                color: root.track ? root.ink.white : Qt.alpha(root.ink.white, 0.45) // scale: the design's quiet ink
                font.family: FluidTokens.deckSans
                font.pixelSize: 20; font.weight: 650; font.letterSpacing: -0.2 // scale: the design's deck title
                style: Text.Raised; styleColor: Qt.alpha(root.ink.shade, 0.5) // scale: the title's text shadow
            }
            Text {
                width: parent.width
                text: root.track?.artist ?? ""
                textFormat: Text.PlainText; elide: Text.ElideRight
                color: Qt.alpha(root.ink.white, 0.75) // scale: the design's deck type
                font.family: FluidTokens.deckSans
                font.pixelSize: 14 // scale: the design's artist
            }
        }
    }

    // Progress, columns 5–8: a radio tuning scale and one needle.
    Item {
        id: tuning
        objectName: "deckScale"
        // Narrow (Home on a small screen), the scale gives way to the keys.
        x: root.at(4); y: (root.height - 50) / 2 + 6; width: Math.max(0, Math.min(root.span(4), transport.x - 24 - x)); height: 44 // scale: centred, 6 px top padding, 44 tall; a gutter
        visible: root.length > 0
        Accessible.role: Accessible.ProgressBar
        Accessible.name: Clock.formatSeconds(root.position) + " of " + Clock.formatSeconds(root.length)
        Repeater {
            model: Deck.ticks(root.length)
            Rectangle {
                required property var modelData
                x: Math.round(modelData.at * tuning.width); y: tuning.height - 18 - height // scale: ticks stand 18 px up
                width: 1; height: modelData.h // scale: hairline ticks
                color: Qt.alpha(root.ink.white, 0.4) // scale: the design's ticks
            }
        }
        Repeater {
            model: Deck.figures(root.length)
            Small {
                required property var modelData
                x: modelData.at * tuning.width - width / 2; y: tuning.height - height // scale: centred under the tick
                text: modelData.label
                font.pixelSize: 11 // scale: the design's minute figures
            }
        }
        Rectangle {
            objectName: "deckNeedle"
            readonly property real at: Deck.needle(root.position, root.length)
            x: at * tuning.width - 2; y: tuning.height - 12 - height - 1 // scale: 2 px needle with a 1 px dark rim
            width: 4; height: 36 // scale: the needle and its rim
            color: Qt.alpha(root.ink.shade, 0.4) // scale: the needle's rim
            Rectangle { x: 1; y: 1; width: 2; height: 34; color: root.ink.white } // scale: the design's needle
        }
    }

    // Transport, columns 9–10: three joined piano keys in one bezel. Play latches down while playing.
    DeckBezel {
        id: transport
        // Centred in its columns; when they are narrower than the keys, the keys stop a gutter short of the counter.
        x: Math.min(root.at(8) + (root.span(2) - width) / 2, root.width - counterRow.width - 24 - width); anchors.verticalCenter: parent.verticalCenter // scale: centred in its columns; a gutter
        Repeater {
            model: [
                { id: "previous", label: "前曲", name: qsTr("Previous"), cap: "canPrevious", glyph: "M19 5.5v13L9.5 12zM5 5.5h2.6v13H5z" },
                { id: "toggle", label: "再生", name: qsTr("Play"), cap: "canToggle", glyph: "M7 4.5v15l12-7.5z" },
                { id: "next", label: "次曲", name: qsTr("Next"), cap: "canNext", glyph: "M5 5.5v13l9.5-6.5zM16.4 5.5h2.6v13h-2.6z" }
            ]
            DeckKey {
                id: key
                required property var modelData
                readonly property bool latch: modelData.id === "toggle"
                objectName: root.keyNames[modelData.id]
                width: 72 // scale: the design's key
                latched: latch && root.playing
                lamp: latch ? "centre" : ""
                enabled: !!root.track && root.track[modelData.cap] !== false
                text: latch && root.playing ? qsTr("Pause") : modelData.name
                Accessible.checkable: latch
                Accessible.checked: latch && root.playing
                onClicked: root.media(modelData.id)
                Column {
                    spacing: 5 // scale: the design's glyph-to-label gap
                    Shape {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 16; height: 16 // scale: the design's glyph
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            scale: Qt.size(16 / 24, 16 / 24) // scale: the glyph's 24 px drawing
                            strokeColor: "transparent"
                            fillColor: Qt.alpha(root.ink.white, key.enabled ? 0.91 : 0.35) // scale: #e8e8e8, dim when unavailable
                            PathSvg { path: key.modelData.glyph }
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: key.modelData.label
                        textFormat: Text.PlainText
                        color: Qt.alpha(root.ink.white, 0.72) // scale: the design's key print
                        font.family: FluidTokens.deckMincho
                        font.pixelSize: 12; font.letterSpacing: 2.16 // scale: 12 px Mincho, 0.18em
                        font.weight: Font.Medium
                    }
                }
            }
        }
    }

    // Counter, columns 11–12: mm ss in sunken windows, the length, the battery.
    Column {
        x: root.at(10); width: root.span(2)
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8 // scale: the design's counter gap
        Row {
            id: counterRow
            anchors.right: parent.right
            spacing: 3 // scale: the design's window gap
            Repeater {
                model: Deck.counter(root.position)
                Rectangle {
                    required property string modelData
                    width: 20; height: 30; radius: 1 // scale: the design's counter window
                    color: root.ink.window
                    Rectangle { anchors.top: parent.bottom; width: parent.width; height: 1; color: Qt.alpha(root.ink.white, 0.12) } // scale: the window's lower light
                    Rectangle {
                        width: parent.width; height: 4 // scale: the window's sunken top
                        gradient: Gradient {
                            GradientStop { position: 0; color: Qt.alpha(root.ink.shade, 0.9) } // scale: sunk
                            GradientStop { position: 1; color: "transparent" }
                        }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: parent.modelData
                        textFormat: Text.PlainText
                        color: root.ink.lampOn
                        font.family: FluidTokens.deckSans
                        font.pixelSize: 18; font.weight: Font.Medium // scale: the design's counter figures
                    }
                }
            }
            Small {
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: 8 // scale: the design's gap before the length
                text: "/ " + Clock.formatSeconds(root.length)
                // Hidden, it still holds its place: the keys clear the counter by its full width and don't jump when a length arrives.
                opacity: root.length > 0 ? 1 : 0
            }
        }
        Small {
            anchors.right: parent.right
            visible: root.battery >= 0
            text: qsTr("Battery %1%").arg(Math.round(root.battery * 100)) // scale: a percentage
        }
    }
}
