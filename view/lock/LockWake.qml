pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Shapes
import qs.view.cues
import qs.view.fluid
import qs.view.strata
import "Deck.js" as Deck

// The Fluid lock awake (docs/design/lock-deck/README.md, "Awake" and "Music playing, awake"), over the poster in its
// 1920 × 1080 frame: a giant outlined 鍵 brushed in from the top, a rule drawn across, the password strip rising out of
// it (a white square per character, the unlock key), the name and 合言葉を above it, the notice under it, and two power
// keys. Nothing round. The parts move on `line` (WakeLine); the password itself stays in LockScreen's field.
Item {
    id: root
    required property var lock
    required property QtObject line
    property real release: 0
    property real support: 0
    property bool awake: false
    property bool music: false
    property bool failed: false
    property string armed: ""
    property string userName: ""
    property bool gpu: true
    signal fieldRequested()
    signal submitRequested()
    signal powerRequested(string action)

    readonly property var ink: FluidTokens.deck
    width: 1920; height: 1080 // scale: the design's frame

    // 鍵, Mincho 800 at 980 px, a 1.5 px outline, brushed in from the top. With music it fades out over its lower 30%
    // above y 920, so it never meets the deck's rule with a hard edge.
    Item {
        id: keyBox
        width: parent.width; height: root.music ? 920 : parent.height // scale: the music board's mask ends at y 920
        clip: true
        layer.enabled: root.gpu && root.music
        layer.effect: LockDeckMask { maskSource: keyFade }
        Text {
            id: keyProbe
            visible: false
            text: "鍵"
            font.family: FluidTokens.deckMincho
            font.pixelSize: 980 // scale: the design's 鍵
            font.weight: 800 // scale: Mincho 800
        }
        Item {
            objectName: "lockKeyBrush"
            x: root.width - 40 - keyProbe.width // scale: 40 px from the right
            y: 10 + (980 - keyProbe.height) / 2 // scale: 10 px down, line-height 1
            width: keyProbe.width
            height: keyProbe.height * root.line.brush * (1 - root.support)
            clip: true
            Shape {
                width: keyProbe.width; height: keyProbe.height
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: Qt.alpha(root.ink.white, 0.42) // scale: the design's outline
                    strokeWidth: 1.5 // scale: the design's outline
                    fillColor: "transparent"
                    PathText { text: "鍵"; font: keyProbe.font }
                }
            }
        }
    }
    Rectangle {
        id: keyFade
        width: keyBox.width; height: keyBox.height
        visible: false
        layer.enabled: root.gpu && root.music
        gradient: Gradient {
            GradientStop { position: 0.7; color: "black" } // scale: linear-gradient(#000 70%, transparent)
            GradientStop { position: 1; color: "transparent" }
        }
    }

    // The rule, drawn from the left margin to the right one.
    Rectangle {
        x: 120; y: 640; width: 1680; height: 1 // scale: the design's rule, 120 px in each side
        color: Qt.alpha(root.ink.white, 0.6) // scale: the design's rule
        transform: Scale { xScale: root.line.rule * (1 - root.support) }
    }

    // The name and 合言葉を ("the password"), rising 16 px into place.
    Item {
        x: 120; y: 560 + 16 * (1 - root.line.label + root.support) // scale: the design's label, rising 16 px
        opacity: root.line.label * (1 - root.support)
        Text {
            id: name
            text: root.userName
            textFormat: Text.PlainText
            color: root.ink.paper
            font.family: FluidTokens.deckSans
            font.pixelSize: 26; font.weight: Font.Medium; font.letterSpacing: -0.26 // scale: 26 px, −0.01em
        }
        Text {
            x: name.text ? name.width + 20 : 0 // scale: the design's gap
            anchors.baseline: name.baseline
            text: "合言葉を"
            textFormat: Text.PlainText
            color: Qt.alpha(root.ink.white, 0.65) // scale: the design's label
            font.family: FluidTokens.deckMincho
            font.pixelSize: 16; font.letterSpacing: 4.8 // scale: 16 px, 0.3em
        }
    }

    // The strip, revealed from the top as it rises out of the rule. It shakes when the password is wrong.
    Item {
        x: 120; y: 656 - 16 * root.release; width: 760 // scale: the design's strip
        height: 84 * root.line.strip * (1 - root.release) // scale: the strip's height, revealed
        clip: true
        enabled: root.awake
        Rectangle {
            id: strip
            y: -height * root.release
            objectName: "lockStrip"
            width: 760; height: 84 // scale: the design's strip
            x: root.lock.rejectionMs >= 0 && !Motion.reduced ? Deck.shake(root.lock.rejectionMs / 320) : 0 // scale: LockHost's 320 ms rejection
            color: root.ink.strip
            border.width: 1; border.color: Qt.alpha(root.ink.white, 0.16) // scale: the strip's hairline
            TapHandler { onTapped: root.fieldRequested() }
            Item {
                id: cells
                x: 24; width: unlock.x - 16 - x; height: parent.height // scale: 24 px in, 16 px before the key
                clip: true
                Row {
                    id: squares
                    objectName: "lockCells"
                    readonly property int count: root.lock.maskLength ?? 0
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.min(0, cells.width - width) // the newest square stays in view
                    spacing: 8 // scale: the design's square gap
                    Repeater {
                        model: squares.count
                        Rectangle {
                            id: cell
                            required property int index
                            width: 22; height: 22 // scale: the design's square
                            color: root.ink.paper
                            property bool shown: false
                            scale: pop.value
                            Cue { id: pop; on: cell.shown; scope: cell; name: "lock.square"; enter: Motion.scaled(180); easing: Motion.expressive } // scale: the design's .18 s pop
                            Component.onCompleted: Qt.callLater(() => cell.shown = true)
                        }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: squares.count === 0
                    text: qsTr("Password")
                    textFormat: Text.PlainText
                    color: Qt.alpha(root.ink.white, 0.4) // scale: the design's placeholder
                    font.family: FluidTokens.deckSans
                    font.pixelSize: 16 // scale: the design's placeholder
                }
            }
            DeckKey {
                id: unlock
                objectName: "lockUnlock"
                anchors.right: parent.right; anchors.rightMargin: 12 // scale: the strip's right padding
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: 18; rightPadding: 18 // scale: the design's key padding
                text: qsTr("Unlock")
                onClicked: root.submitRequested()
                Row {
                    spacing: 10 // scale: the design's key gap
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "解錠"
                        textFormat: Text.PlainText
                        color: Qt.alpha(root.ink.white, 0.8) // scale: the design's key print
                        font.family: FluidTokens.deckMincho
                        font.pixelSize: 14; font.letterSpacing: 2.24 // scale: 14 px, 0.16em
                    }
                    Shape {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16; height: 16 // scale: the design's arrow
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            scale: Qt.size(16 / 24, 16 / 24) // scale: the arrow's 24 px drawing
                            strokeColor: Qt.alpha(root.ink.white, 0.91) // scale: #e8e8e8
                            strokeWidth: 1.6 * 24 / 16 // scale: 1.6 px at 16 px
                            capStyle: ShapePath.SquareCap
                            fillColor: "transparent"
                            PathSvg { path: "M4 12h15M13 6l6 6-6 6" }
                        }
                    }
                }
            }
        }
    }

    Text {
        objectName: "lockNotice"
        x: 120; y: 760 // scale: under the strip
        text: root.lock.notice || qsTr("That wasn’t it. Try again")
        textFormat: Text.PlainText
        color: root.ink.white
        font.family: FluidTokens.deckSans
        font.pixelSize: 14; font.weight: Font.DemiBold // scale: the design's notice
        opacity: root.awake && (root.failed || !!root.lock.notice) ? 1 : 0
        Tween on opacity { scope: root; NumberAnimation { duration: Motion.scaled(300); easing.type: Motion.standard } } // scale: the design's .3 s
    }

    // Power: two joined keys. The first press latches the key down and lights its lamp; the second, within
    // Session.ARM_MS, runs it (FluidLock). Without music at the bottom right; with music standing on the deck's rule.
    DeckBezel {
        id: power
        x: root.width - 64 - width // scale: 64 px from the right
        y: (root.music ? 846 : root.height - 40 - height) + 24 * (1 - root.line.power + root.support) // scale: on the deck's rule, or 40 px up; rising 24 px
        opacity: root.line.power * (1 - root.support)
        visible: opacity > 0
        enabled: root.awake
        Repeater {
            model: [
                { id: "reboot", label: "再起動", name: qsTr("Restart") },
                { id: "powerOff", label: "電源", name: qsTr("Shut down") }
            ]
            DeckKey {
                id: key
                required property var modelData
                readonly property bool marked: root.armed === modelData.id
                objectName: "lockPower-" + modelData.id
                leftPadding: 18; rightPadding: 18 // scale: the design's key padding
                lamp: "corner"
                latched: marked
                text: marked ? qsTr("%1: press again to confirm").arg(modelData.name) : modelData.name
                onClicked: root.powerRequested(modelData.id)
                Keys.onEscapePressed: root.fieldRequested()
                Row {
                    spacing: 10 // scale: the design's key gap
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: key.modelData.label
                        textFormat: Text.PlainText
                        color: Qt.alpha(root.ink.white, 0.8) // scale: the design's key print
                        font.family: FluidTokens.deckMincho
                        font.pixelSize: 14; font.letterSpacing: 2.24 // scale: 14 px, 0.16em
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: key.marked ? qsTr("Press again") : key.modelData.name
                        textFormat: Text.PlainText
                        color: Qt.alpha(root.ink.white, 0.91) // scale: #e8e8e8
                        font.family: FluidTokens.deckSans
                        font.pixelSize: 14; font.weight: Font.Medium // scale: the design's key type
                    }
                }
            }
        }
    }
}
