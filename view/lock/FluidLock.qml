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
import Quickshell.Widgets
import qs.view.cues
import qs.view.fluid
import qs.view.ui
import qs.view.strata
import "../fluid/impasto/Session.js" as Session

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
    readonly property url cover: track?.artUrl || track?.art || ""
    color: Design.islandFill
    clip: true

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
    Item {
        id: wash
        readonly property bool software: GraphicsInfo.api === GraphicsInfo.Software
        width: Math.ceil(root.width / 10); height: Math.ceil(root.height / 10) // scale: blur at a tenth of screen size as upstream
        scale: 10; transformOrigin: Item.TopLeft // scale: stretch the blurred cover to the full surface
        visible: !!root.cover.toString()
        layer.enabled: !software && visible
        layer.smooth: true
        opacity: root.lock.leaving ? 0 : 1 // scale: reveal wallpaper as the lock leaves
        Tween on opacity { scope: wash; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
        Image {
            id: washCover
            anchors.fill: parent
            source: root.cover
            sourceSize: wash.software ? Qt.size(18, 18) : Qt.size(96, 96) // scale: small sample for the cover wash
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: wash.software
        }
        LockCoverBlur {
            anchors.fill: parent
            visible: !wash.software
            source: washCover
        }
    }
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Design.islandFill, root.cover.toString() ? 0.32 : 0.30) // scale: shade the wash under the clock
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
        property bool solid: true
        focusPolicy: Qt.TabFocus
        Accessible.name: text
        hoverEnabled: true
        width: height + (captioned ? caption.implicitWidth + FluidTokens.gap : 0) // scale: expand only the armed chip
        height: FluidTokens.barHeight
        Tween on width { scope: chip; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
        background: Rectangle {
            radius: height / 2 // scale: Impasto capsule
            color: chip.marked ? FluidTokens.mark : chip.hovered ? Design.hover : Qt.alpha(Design.islandFill, chip.solid ? 1 : 0) // scale: transport keys float over the cover wash
            border.color: Design.focused(chip) ? FluidTokens.mark : Design.line
            border.width: Design.focused(chip) ? FluidTokens.focusWidth : Number(chip.solid)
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
            visible: root.lock.batteryFraction >= 0 // scale: unknown level has no chip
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
        Loader {
            id: music
            active: !!root.track
            anchors.horizontalCenter: parent.horizontalCenter
            readonly property real roomTop: clockFace.y + clockFace.height * clockFace.scale
            readonly property real room: Math.max(0, account.y - roomTop - 24) // scale: gap on each side of the player
            y: roomTop + (account.y - roomTop - height) / 2 // scale: centre between clock and account
            scale: Math.min(1, room / Math.max(1, height)) // scale: short-screen fit
            sourceComponent: Row {
                id: playerRow
                spacing: 56 // scale: upstream gap to lyric sheet
                Column {
                    id: player
                    width: 220 // scale: native cover size
                    spacing: 12 // scale: player rhythm
                    component Cover: Image {
                        source: root.cover
                        sourceSize: Qt.size(440, 440) // scale: decode at twice the cover size
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        Label { visible: parent.status !== Image.Ready; anchors.centerIn: parent; text: "♫"; font.pixelSize: FluidTokens.widgetDisplay }
                    }
                    Loader {
                        width: player.width; height: width
                        sourceComponent: GraphicsInfo.api === GraphicsInfo.Software ? flatCover : roundedCover
                        Component { id: flatCover; Cover {} }
                        Component {
                            id: roundedCover
                            ClippingRectangle {
                                radius: 28 // scale: rounded sleeve corners in the owner's reference
                                color: Design.islandFill
                                Cover { anchors.fill: parent }
                            }
                        }
                    }
                    Column {
                        width: parent.width
                        Label { width: parent.width; text: root.track?.title ?? ""; elide: Text.ElideRight; font.pixelSize: FluidTokens.widgetMinimum; font.bold: true }
                        Label { width: parent.width; text: root.track?.artist ?? ""; elide: Text.ElideRight; color: FluidTokens.widgetMuted }
                    }
                    Item {
                        width: parent.width
                        height: 22 // scale: progress and time labels under the artist
                        visible: (root.track?.length ?? 0) > 0 // scale: omit progress for streams without a length
                        readonly property real elapsed: root.lock.host?.media?.position ?? 0 // scale: seconds from LockHost's position lease
                        Rectangle {
                            width: parent.width; height: FluidTokens.unit; radius: height / 2 // scale: round progress bar
                            color: FluidTokens.indicatorDim
                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(1, parent.parent.elapsed / (root.track?.length || 1))) // scale: fraction of track played
                                height: parent.height; radius: parent.radius; color: FluidTokens.mark
                            }
                        }
                        Label { anchors.left: parent.left; anchors.bottom: parent.bottom; text: Clock.formatSeconds(parent.elapsed); font.pixelSize: FluidTokens.widgetCaption }
                        Label { anchors.right: parent.right; anchors.bottom: parent.bottom; text: Clock.formatSeconds(root.track?.length || 0); font.pixelSize: FluidTokens.widgetCaption } // scale: unknown length has no progress
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: FluidTokens.street
                        Repeater {
                            model: root.transports
                            Chip {
                                required property var modelData
                                text: modelData.id === "toggle" && root.track?.playing ? qsTr("Pause") : modelData.label
                                glyph: modelData.id === "toggle" && root.track?.playing ? "󰏤" : modelData.glyph
                                glyphSize: modelData.id === "toggle" ? 28 : 20 // scale: larger centre transport
                                width: 44; height: 44 // scale: upstream transport target
                                solid: false
                                enabled: root.track?.[modelData.cap] === true
                                onClicked: { root.lock.media(modelData.id); root.fieldRequested() }
                            }
                        }
                    }
                }
                ListView {
                    id: verses
                    width: 500; height: player.height // scale: upstream lyric sheet
                    visible: !!root.lock.lyric
                    clip: true; interactive: false
                    layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
                    layer.effect: LockLyricFade { maskSource: feather }
                    model: visible ? root.lock.lyricLines : []
                    spacing: 12 // scale: reference verse gap
                    currentIndex: root.lock.lyricIndex
                    highlightRangeMode: ListView.StrictlyEnforceRange
                    preferredHighlightBegin: 93; preferredHighlightEnd: 127 // scale: current verse aligns with the cover's middle
                    highlightMoveDuration: Motion.impastoMedium
                    delegate: Label {
                        required property var modelData
                        required property int index
                        readonly property int away: Math.abs(index - verses.currentIndex)
                        width: verses.width
                        text: modelData.text
                        color: ListView.isCurrentItem ? FluidTokens.mark : FluidTokens.widgetText
                        opacity: ListView.isCurrentItem ? 1 : Math.max(0.18, 0.45 - 0.09 * (away - 1)) // scale: upstream lyric falloff
                        font.pixelSize: 26 // scale: upstream lyrics
                        font.bold: true
                        wrapMode: Text.Wrap
                    }
                }
                Rectangle {
                    id: feather
                    visible: false
                    width: verses.width; height: verses.height
                    layer.enabled: verses.layer.enabled
                    gradient: Gradient {
                        GradientStop { position: 0; color: Qt.alpha(Design.ink, 0) } // scale: invisible at the upper edge
                        GradientStop { position: 0.2; color: FluidTokens.widgetText } // scale: full opacity inside top fifth
                        GradientStop { position: 0.8; color: FluidTokens.widgetText } // scale: fade through bottom fifth
                        GradientStop { position: 1; color: Qt.alpha(Design.ink, 0) } // scale: invisible at lower edge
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
    readonly property var transports: [
        { id: "previous", glyph: "󰒮", label: qsTr("Previous"), cap: "canPrevious" },
        { id: "toggle", glyph: "󰐊", label: qsTr("Play"), cap: "canToggle" },
        { id: "next", glyph: "󰒭", label: qsTr("Next"), cap: "canNext" }
    ]
}
