pragma ComponentBehavior: Bound
import QtQuick
import qs.view.cues
import qs.view.fluid
import qs.view.strata

// The secure surface carries a frozen shell desktop. The poster stays registered to the output while
// the four edges of its clipping rectangle travel out from the measured clock tile.
Item {
    id: root
    objectName: "clockPull"
    default property alias poster: posterOrigin.data
    property var frame: null
    property bool awake: false
    property bool leaving: false
    signal wakeRequested()
    signal returned()
    readonly property var origin: frame?.origin ?? null
    readonly property bool fits: !!origin && width === origin.width && height === origin.height
    property bool spent: false
    property var startedFrame: null
    readonly property bool usable: fits && !spent && !Motion.reduced
    property real time: 1280 // scale: study playhead in ms
    property real departure: 0
    readonly property real t: usable ? time : 1280 // scale: fully registered poster
    readonly property bool traveling: usable && t < 1280 // scale: captured layers only while in transit
    readonly property rect tile: origin?.tile ?? Qt.rect(0, 0, width, height)
    readonly property real spread: track(0, 300) // scale: the colon opens first
    readonly property real swing: track(165, 910) // scale: type carries into its print position
    readonly property real printed: track(215, 420) // scale: hand off the captured strokes while still moving
    readonly property real impression: printed * track(225, 625) // scale: opacity of the incoming native print
    readonly property real release: leaving ? curve(departure / 180) : 0 // scale: accept strip returns to the rule first
    readonly property real support: leaving ? curve((departure - 65) / 270) : 0 // scale: the furniture follows the strip
    function mix(a, b, p) { return a + (b - a) * p }
    function curve(p) { return p <= 0 ? 0 : p >= 1 ? 1 : ease.easing.valueForProgress(p) }
    function track(start, span) { return curve((t - start) / span) }
    property PropertyAnimation ease: PropertyAnimation {
        easing.type: Easing.BezierSpline // scale: evaluate the shared wake curve
        easing.bezierCurve: Motion.wakeCurve
    }
    function begin() {
        enter.stop()
        exit.stop()
        departure = 0
        time = usable && !awake && !leaving ? 0 : 1280 // scale: start at the tile or land on the poster
        if (time === 0) {
            enter.duration = Motion.scaled(1280) // scale: the studied pull
            enter.start()
        }
    }
    function registerFrame() {
        if (!usable || leaving || startedFrame === frame) return
        startedFrame = frame
        begin()
    }
    // A Wayland surface gets its output and final size after construction. Read all bindings
    // together once the configure has landed, even if the grab arrived before the surface.
    Component.onCompleted: Qt.callLater(registerFrame)
    onFrameChanged: {
        enter.stop()
        exit.stop()
        spent = false
        startedFrame = null
        departure = 0
        time = 0 // scale: frame zero is ready as soon as the output is configured
        Qt.callLater(registerFrame)
    }
    onUsableChanged: if (usable) Qt.callLater(registerFrame)
    onFitsChanged: if (!fits && frame && startedFrame === frame) { spent = true; enter.stop() }
    onAwakeChanged: if (awake && enter.running) {
        enter.stop()
        enter.duration = Motion.scaled(Math.min(240, 1280 - time)) // scale: wake takes over the remaining stroke
        enter.start()
    }
    property real returnFrom: 0
    onLeavingChanged: if (leaving && usable) {
        enter.stop()
        returnFrom = time
        exit.start()
    }
    onDepartureChanged: if (leaving)
        time = returnFrom * (1 - Math.min(1, Math.max(0, (departure - 135) / 725))) // scale: return from the current registration
    NumberAnimation { id: enter; target: root; property: "time"; to: 1280 } // scale: poster end of the pull
    NumberAnimation { id: exit; target: root; property: "departure"; from: 0; to: 910; duration: Motion.scaled(910); onFinished: root.returned() } // scale: authenticated return
    Activity { name: "lock.clockPull"; running: enter.running || exit.running }
    Timer {
        interval: 150 // scale: abandon a late shell-layer grab before the tile starts spreading
        running: root.traveling && !root.frame?.board
        onTriggered: { root.spent = true; enter.stop() }
    }

    // Only the compositor-owned lock surface receives input. The frozen layers are images.
    Loader {
        anchors.fill: parent
        active: root.traveling
        sourceComponent: Item {
            Rectangle { anchors.fill: parent; color: FluidTokens.deck.ground }
            Image {
                anchors.fill: parent
                source: root.origin?.wallpaper ? "file://" + root.origin.wallpaper : ""
                fillMode: Image.PreserveAspectCrop
            }
            Image { anchors.fill: parent; source: root.frame?.board?.url ?? "" }
            component LayerImage: Image {
                required property rect box
                x: box.x; y: box.y; width: box.width; height: box.height
            }
            LayerImage { box: root.frame?.notchRect ?? Qt.rect(0, 0, 0, 0); source: root.frame?.notch?.url ?? "" }
        }
    }

    Item {
        id: plate
        x: root.mix(root.tile.x - (root.origin?.hours.height ?? 0) * 0.75 * root.spread, 0, root.track(155, 850)) // scale: the left edge pulls first
        y: root.mix(root.tile.y, 0, root.track(280, 750)) // scale: the upper margin follows
        width: root.mix(root.tile.x + root.tile.width + (root.origin?.minutes.height ?? 0) * 3 * root.spread, root.width, root.track(160, 800)) - x // scale: the right edge leads the minutes
        height: root.mix(root.tile.y + root.tile.height, root.height, root.track(470, 810)) - y // scale: the foot closes last
        clip: root.traveling
        Rectangle {
            anchors.fill: parent
            visible: root.traveling
            radius: FluidTokens.cardRadius * (1 - root.spread)
            // Let the black stock pick up the poster's silver before the wallpaper grain comes through it.
            readonly property color stock: Qt.tint(FluidTokens.deck.shade, Qt.alpha(FluidTokens.deck.paper, 0.32)) // scale: the stock catches one third of the paper light
            color: Qt.tint(root.origin?.fill ?? FluidTokens.deck.shade, Qt.alpha(stock, root.track(35, 560))) // scale: the card lightens before it opens
            opacity: root.track(0, 120) // scale: retain the clock's printed furniture on the first beat
        }
        Item {
            id: slit
            readonly property real open: root.track(130, 740) // scale: the two lips separate at the clock baseline
            readonly property real hinge: Math.max(0, Math.min(plate.height, (root.origin ? root.origin.hours.y + root.origin.hours.height : plate.y) - plate.y))
            y: hinge * (1 - open)
            width: plate.width; height: plate.height * open
            clip: root.traveling
            Item {
                id: posterOrigin
                x: -plate.x; y: -plate.y - slit.y; width: root.width; height: root.height
                opacity: root.track(225, 625) // scale: the silver resolves into the actual poster ground
            }
        }
    }
    Loader {
        anchors.fill: parent
        active: root.traveling && !!root.frame?.shelf
        sourceComponent: LockFoot { pull: root; poster: posterOrigin }
    }
    // Keep each desktop glyph's own font and ink as the black stock lifts away underneath it.
    // Both printings use the same moving bounds, even during an interrupted password wake.
    property var hoursFigure: null
    property var minutesFigure: null
    Repeater {
        model: root.traveling && root.impression < 1 && root.origin?.digits ? [root.hoursFigure, root.minutesFigure, null] : []
        Text {
            id: stroke
            required property int index
            required property var modelData
            readonly property rect box: {
                if (modelData) return modelData.moving
                if (index !== 2 || !root.origin) return Qt.rect(0, 0, 0, 0)
                const h = root.origin.hours, remaining = 1 - root.spread
                return Qt.rect(h.x + h.width, h.y + h.height * root.spread / 2,
                               Math.max(0, root.origin.minutes.x - h.x - h.width), h.height * remaining)
            }
            x: box.x; y: box.y
            font: root.origin.font
            color: root.origin.ink
            text: index === 2 ? ":" : root.origin.digits[index]
            textFormat: Text.PlainText
            transform: Scale { xScale: stroke.box.width / (stroke.implicitWidth || 1); yScale: stroke.box.height / (stroke.implicitHeight || 1) }
            opacity: 1 - root.impression
        }
    }
    MouseArea {
        anchors.fill: parent
        visible: root.traveling && !root.awake && !root.leaving
        onPressed: root.wakeRequested()
    }
}
