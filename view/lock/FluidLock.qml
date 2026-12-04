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

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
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
    property date now: Clock.date
    readonly property string userName: lock.userName ?? (Quickshell.env("USER") || "")
    signal fieldRequested()
    signal submitRequested()

    readonly property bool failed: lock.rejectionMs >= 0 // scale: LockHost clears rejection with a negative timestamp
    readonly property bool awake: roused || lock.maskLength > 0 || failed || !!lock.notice // scale: first character wakes every output
    property bool roused: false
    property string armed: ""
    readonly property var track: lock.track
    color: Design.islandFill
    clip: true
    // The deck is monochrome (owner, 3 Dec): the whole face goes grey while it shows.
    layer.enabled: !!root.track && GraphicsInfo.api !== GraphicsInfo.Software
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

    // Sample at low resolution and interpolate, including on the software renderer.
    // Only a wallpaper or album cover can occupy this surface.
    Image {
        anchors.fill: parent
        source: root.lock.wallpaper ? "file://" + root.lock.wallpaper : ""
        sourceSize: Qt.size(32, 18) // scale: blur the wallpaper across the whole output
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
    }
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Design.islandFill, 0.30) // scale: shade the wallpaper under the clock
    }
    // With music, the poster and deck (LockDeck) is the whole face behind the pill, power and notch.
    Loader {
        id: deck
        anchors.fill: parent
        active: !!root.track
        opacity: root.lock.leaving ? 0 : 1 // scale: reveal wallpaper as the lock leaves
        Tween on opacity { scope: deck; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
        sourceComponent: LockDeck {
            lock: root.lock
            now: root.now
            onFieldRequested: root.fieldRequested()
        }
    }
    TapHandler { onTapped: { root.wake(); root.fieldRequested() } }

    component Label: Text {
        color: FluidTokens.widgetText
        textFormat: Text.PlainText
        font.family: FluidTokens.sans
        font.pixelSize: FluidTokens.widgetBody
    }
    component Chip: AbstractButton {
        id: chip
        required property string glyph
        property int glyphSize: FluidTokens.widgetMinimum
        property bool marked: false
        property bool captioned: false
        focusPolicy: Qt.TabFocus
        Accessible.name: text
        hoverEnabled: true
        width: height + (captioned ? caption.implicitWidth + FluidTokens.gap : 0) // scale: expand only the armed chip
        height: FluidTokens.barHeight
        Tween on width { scope: chip; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
        background: Rectangle {
            radius: height / 2 // scale: Impasto capsule
            color: chip.marked ? FluidTokens.mark : chip.hovered ? Design.hover : Design.islandFill
            border.color: Design.focused(chip) ? FluidTokens.mark : Design.line
            border.width: Design.focused(chip) ? FluidTokens.focusWidth : 1 // scale: hairline rim
        }
        contentItem: Item {
            Row {
                anchors.centerIn: parent
                spacing: FluidTokens.unit
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: FluidTokens.iconFamily
                    font.pixelSize: chip.glyphSize
                    text: chip.glyph
                    color: chip.marked ? FluidTokens.onMark : FluidTokens.widgetText
                }
                Label {
                    id: caption
                    visible: chip.captioned
                    text: chip.text
                    color: FluidTokens.onMark
                }
            }
        }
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
            Label {
                anchors.centerIn: parent
                font.family: FluidTokens.iconFamily
                font.pixelSize: 21 // scale: upstream closed padlock
                text: "󰌾"
            }
        }
        Rectangle {
            id: battery
            anchors.right: parent.right
            anchors.margins: 10 // scale: upstream corner inset
            y: FluidTokens.unit * 2 // scale: align with the island
            width: 28; height: width; radius: width / 2 // scale: round battery chip
            color: Design.islandFill
            visible: root.lock.batteryFraction >= 0 && !root.track // scale: unknown level has no chip; the deck shows its own
            Shape {
                anchors.fill: parent
                ShapePath {
                    fillColor: Qt.alpha(Design.islandFill, 0) // scale: transparent ring centre
                    strokeColor: Design.success
                    strokeWidth: 2 // scale: ring weight
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: battery.width / 2; centerY: centerX // scale: centred ring
                        radiusX: battery.radius - 1 // scale: align ring to chip rim
                        radiusY: radiusX
                        startAngle: -90; sweepAngle: 360 * root.lock.batteryFraction // scale: clockwise from noon
                    }
                }
            }
            Label {
                anchors.centerIn: parent
                font.pixelSize: FluidTokens.widgetCaption
                text: "󰁹"
                font.family: FluidTokens.iconFamily
            }
        }
        Column {
            id: clockFace
            visible: !root.track // the deck sets its own hours
            anchors.horizontalCenter: parent.horizontalCenter
            readonly property string displayFont: FluidTokens.sans === "Inter" ? "Inter Display" : FluidTokens.sans
            readonly property bool raised: root.awake || !!root.track
            y: raised ? Math.min(170, stage.height * 0.18) : (stage.height - height) / 2 - 40 // scale: rise from just above centre
            scale: root.track ? Math.min(0.9, 380 / height) : raised ? 0.9 : 1 // scale: upstream player clearance
            transformOrigin: Item.Top
            spacing: 18 // scale: reference date-to-digits gap
            Tween on y { scope: clockFace; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
            Tween on scale { scope: clockFace; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(root.now, "dddd, d MMMM")
                font.family: clockFace.displayFont
                font.pixelSize: 26 // scale: upstream date
                font.weight: Font.DemiBold
            }
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: -126; topPadding: -72 // scale: overlap the empty leading of two 300px clock lines
                Repeater {
                    model: ["HH", "mm"]
                    Label {
                        required property string modelData
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatTime(root.now, modelData)
                        font.pixelSize: 300; font.letterSpacing: -12 // scale: native Impasto stacked figures
                        font.family: clockFace.displayFont
                        font.features: { "tnum": 1 } // scale: upstream tabular clock figures
                        font.weight: Font.Bold
                        opacity: modelData === "mm" ? 0.48 : 1 // scale: upstream softer minute line
                    }
                }
            }
        }
        Rectangle {
            id: account
            visible: opacity > 0 // scale: accept clicks once visible
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.awake ? 100 : 76 // scale: upstream account and message insets, awake and at rest
            height: 60 // scale: upstream account capsule
            width: root.lock.maskLength || root.failed ? 380 : hint.implicitWidth + 52 // scale: expand for the password
            radius: height / 2 // scale: capsule ends
            color: Design.islandFill
            border.color: root.failed ? Design.danger : root.lock.maskLength ? FluidTokens.mark : Design.line
            opacity: root.awake ? 1 : 0 // scale: reveal at wake
            Tween on width { scope: account; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
            Tween on opacity { scope: account; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
            TapHandler { onTapped: root.fieldRequested() }
            Column {
                id: hint
                anchors.centerIn: parent
                visible: !root.lock.maskLength
                Label { anchors.horizontalCenter: parent.horizontalCenter; visible: !!text; text: root.userName; font.bold: true; font.pixelSize: FluidTokens.widgetMinimum }
                Label { text: qsTr("Enter your password"); color: FluidTokens.widgetMuted }
            }
            Label {
                objectName: "fluidLockDots"
                anchors.left: parent.left; anchors.right: send.left
                anchors.margins: FluidTokens.street
                anchors.verticalCenter: parent.verticalCenter
                text: "●".repeat(root.lock.maskLength)
                font.letterSpacing: 3 // scale: upstream mask tracking
                elide: Text.ElideLeft
            }
            Chip {
                id: send
                anchors.right: parent.right; anchors.rightMargin: FluidTokens.unit * 2 // scale: inset the submit action
                anchors.verticalCenter: parent.verticalCenter
                visible: !!root.lock.maskLength
                text: qsTr("Submit password"); glyph: "󰁔"; marked: true
                onClicked: root.submitRequested()
            }
            Label {
                objectName: "fluidLockNotice"
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.bottom; anchors.topMargin: FluidTokens.gap
                text: root.lock.notice || (root.failed ? qsTr("Incorrect password") : "")
                font.weight: Font.DemiBold
            }
        }
        Row {
            anchors.left: parent.left; anchors.bottom: parent.bottom
            anchors.margins: FluidTokens.gap
            spacing: 8 // scale: upstream power chip gap
            opacity: account.opacity
            visible: account.visible
            Repeater {
                model: Session.ACTIONS.filter(action => ["suspend", "reboot", "powerOff"].includes(action.id))
                Chip {
                    required property var modelData
                    objectName: "fluidLock-" + modelData.id
                    text: qsTr(modelData.label)
                    glyph: modelData.icon
                    marked: root.armed === modelData.id
                    captioned: marked
                    onClicked: root.power(modelData.id)
                    Keys.onEscapePressed: { root.rest(); root.fieldRequested() }
                }
            }
        }
    }
}
