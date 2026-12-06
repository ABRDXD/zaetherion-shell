// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L O C K   S U R F A C E                                                │
// │   lock surface for one screen · blurred desktop behind                   │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-03: Fluid lock visuals follow LockHost state.
// LockScreen retains the input field and owns password submission.
// 5 Dec 2026 (owner's yes to both boards): the face is LockDeck's poster with or without music, and awake its
// password strip and power keys (LockWake); the round pill, chips, battery ring and centred clock are gone. This file
// keeps the wake state, two-press power and the island's lock notch.

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.view.cues
import qs.view.fluid
import qs.view.ui
import qs.view.strata
import "../fluid/impasto/Session.js" as Session
import "Deck.js" as Deck

Rectangle {
    id: root
    objectName: "fluidLock"
    required property var lock
    property var pull: null
    property date now: Clock.date
    readonly property string userName: lock.userName ?? (Quickshell.env("USER") || "")
    signal fieldRequested()
    signal submitRequested()

    readonly property bool failed: lock.rejectionMs >= 0 // scale: LockHost clears rejection with a negative timestamp
    readonly property bool awake: roused || lock.maskLength > 0 || failed || !!lock.notice // scale: first character wakes every output
    property bool roused: false
    property string armed: ""
    color: FluidTokens.deck.ground
    clip: true
    // The poster is monochrome (owner, 3 Dec), in the owner's tone (FluidTokens.deckTone).
    layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
    layer.effect: LockDeckTone { tone: Deck.tone(FluidTokens.deckTone) }

    function wake() { roused = true }
    function rest() { roused = false; armed = ""; disarm.stop() }
    function power(action) {
        if (armed === action && disarm.running) {
            armed = ""
            disarm.stop()
            lock.power(action === "powerOff" ? "poweroff" : action) // LockHost owns power; it names shut down "poweroff"
            fieldRequested()
        } else {
            armed = action
            disarm.restart()
        }
    }
    Timer { id: disarm; interval: Session.ARM_MS; onTriggered: root.armed = "" }

    // Under the poster, so a click a key or the season takes doesn't also wake (a TapHandler here would see it too).
    MouseArea { anchors.fill: parent; onClicked: { root.wake(); root.fieldRequested() } }
    LockDeck {
        id: deck
        anchors.fill: parent
        lock: root.lock
        pull: root.pull
        now: root.now
        awake: root.awake
        armed: root.armed
        failed: root.failed
        userName: root.userName
        onFieldRequested: root.fieldRequested()
        onSubmitRequested: root.submitRequested()
        onPowerRequested: action => root.power(action)
    }

    Item {
        id: stage
        readonly property real fit: Math.min(1, root.height / 920, root.width / 900) // scale: preserve the upstream composition on shorter outputs
        width: root.width / fit
        height: root.height / fit
        scale: fit
        transformOrigin: Item.TopLeft
        enabled: !root.lock.leaving
        opacity: root.lock.leaving ? 0 : 1 // scale: lock host keeps the opaque base during departure
        Tween on opacity { scope: stage; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            id: notch
            visible: Design.fluid // Angular's island is a trapezoid; this rounded notch only matches Fluid's (Z255)
            width: 200; height: 37 // scale: attached notch in the owner's 1920px reference
            radius: 19 // scale: lower corners in the reference
            topLeftRadius: 0; topRightRadius: 0 // scale: flush with screen edge
            color: Design.islandFill
            // Concave shoulders join the flat screen edge to the notch.
            Repeater {
                model: [false, true]
                Shape {
                    required property bool modelData
                    width: 12; height: width // scale: notch fillet
                    x: modelData ? notch.width : -width
                    transform: Scale { origin.x: 6; xScale: modelData ? -1 : 1 } // scale: mirror the right shoulder
                    ShapePath {
                        strokeWidth: -1 // scale: fill only
                        fillColor: Design.islandFill
                        startX: 0; startY: 0 // scale: outer edge of the shoulder
                        PathQuad { x: 12; y: 12; controlX: 12; controlY: 0 } // scale: concave quarter corner
                        PathLine { x: 12; y: 0 } // scale: complete the shoulder
                    }
                }
            }
            Text {
                anchors.centerIn: parent
                color: FluidTokens.widgetText
                textFormat: Text.PlainText
                font.family: FluidTokens.iconFamily
                font.pixelSize: 21 // scale: upstream closed padlock
                text: "󰌾"
            }
        }
    }
}
