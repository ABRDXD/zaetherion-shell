// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L O C K   D E C K                                                      │
// │   the Fluid lock with music · a poster over the cover, a deck below      │
// │                                                                          │
// │   docs/design/lock-deck (the owner's pick, 3 Dec 2026)                   │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// The Fluid lock's whole face (FluidLock keeps the wake state, power arming and the notch). With music: the cover
// zoomed into a drifting ground, the hours as a window onto the sharp cover, the sung line, and the deck along the
// bottom (sleeve with its obi, tuning scale, piano keys, tape counter). Without (the owner's "Japanese editorial
// poster", 5 Dec): the wallpaper as the ground and inside the hours, today's micro-season as the headline (click it for
// its meaning). Awake, both wake the same way into LockWake's password strip (WakeLine). Laid out at the design's
// 1920 × 1080 and scaled to the screen. Monochrome; nothing round. The maths is in Deck.js (tests/test_lock_deck.py).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Shapes
import qs.view.cues
import qs.view.fluid
import qs.view.ui
import qs.view.strata
import "Deck.js" as Deck
import "../fluid/Seasons.js" as Seasons

Item {
    id: root
    objectName: "lockDeck"
    required property var lock
    property date now: Clock.date
    property var pull: null
    property bool awake: false
    property string armed: ""
    property bool failed: false
    property string userName: ""
    signal fieldRequested()
    signal submitRequested()
    signal powerRequested(string action)

    readonly property var track: lock.track
    readonly property bool music: !!track
    readonly property url wallpaper: lock.wallpaper ? "file://" + lock.wallpaper : ""
    // What the hours are a window onto: the cover, or the wallpaper in the same place as the ground.
    readonly property url lensSource: music ? cover : wallpaper
    readonly property var season: Seasons.at(now.getMonth() + 1, now.getDate(), now.getFullYear())
    property bool meaning: false // the season's meaning, shown by clicking it
    onAwakeChanged: if (awake) meaning = false
    readonly property url cover: track?.artUrl || track?.art || ""
    readonly property real length: track?.length ?? 0
    readonly property bool playing: track?.playing === true
    readonly property bool gpu: GraphicsInfo.api !== GraphicsInfo.Software
    readonly property var ink: FluidTokens.deck
    readonly property var tone: Deck.tone(FluidTokens.deckTone)
    readonly property real fit: Math.min(width / 1920, height / 1080) // scale: the design's frame

    // The play position (lock.lyricClock) and the second hand, sampled while the deck shows.
    property real position: 0
    property real second: 0
    Timer {
        interval: 100 // scale: fine enough for a word's fill and the seconds line
        repeat: true; triggeredOnStart: true
        running: root.visible
        onTriggered: {
            root.position = root.lock.lyricClock?.now?.() ?? root.lock.host?.media?.position ?? 0
            root.second = (Date.now() % 60000) / 60000 // scale: a minute in ms
        }
    }

    Binding { target: root.pull; property: "hoursFigure"; value: hoursGroup; when: !!root.pull }
    Binding { target: root.pull; property: "minutesFigure"; value: minutesGroup; when: !!root.pull }
    WakeLine { id: wake; on: root.awake; scope: root }
    // The cover's brightness sets the scrim: 64 samples, averaged once per cover.
    // shortcut: a bilinear 8 × 8 sample, not a true mean; upgrade if a cover with fine bright detail reads wrong.
    property real luma: NaN
    readonly property real scrim: Deck.scrimFor(luma) * tone.scrim
    Canvas {
        id: meter
        width: 8; height: 8 // scale: the sample grid
        opacity: 0
        property string src: root.cover.toString()
        onSrcChanged: { root.luma = NaN; if (src) loadImage(src); requestPaint() }
        onImageLoaded: requestPaint()
        onPaint: {
            if (!src || !isImageLoaded(src)) return
            const ctx = getContext("2d")
            ctx.drawImage(src, 0, 0, width, height)
            const d = ctx.getImageData(0, 0, width, height).data
            let sum = 0
            for (let i = 0; i < d.length; i += 4) sum += (0.2126 * d[i] + 0.7152 * d[i + 1] + 0.0722 * d[i + 2]) / 255 // scale: Rec. 709 luma
            root.luma = sum / (d.length / 4) // scale: four channels a pixel
        }
    }

    // Drift: each copy eases out and back, A over 46 s, B over 61 s (half each way). Still when motion is reduced.
    property bool outA: false
    property bool outB: false
    Timer { interval: 23000; repeat: true; triggeredOnStart: true; running: root.visible && root.music && !Motion.reduced; onTriggered: root.outA = !root.outA } // scale: half of driftA
    Timer { interval: 30500; repeat: true; triggeredOnStart: true; running: root.visible && root.music && !Motion.reduced; onTriggered: root.outB = !root.outB } // scale: half of driftB
    property real driftA: outA && !Motion.reduced ? 1 : 0
    property real driftB: outB && !Motion.reduced ? 1 : 0
    Tween on driftA { scope: root; NumberAnimation { duration: 23000; easing.type: Easing.InOutSine } } // scale: driftA's ease-in-out half
    Tween on driftB { scope: root; NumberAnimation { duration: 30500; easing.type: Easing.InOutSine } } // scale: driftB's ease-in-out half

    Rectangle { anchors.fill: parent; color: root.ink.ground }

    Item {
        id: sheet
        width: 1920; height: 1080 // scale: the design's frame
        anchors.centerIn: parent
        scale: root.fit

        // 1–2. Ground and scrim: what the frost blurs.
        Item {
            id: backdrop
            anchors.fill: parent
            layer.enabled: root.gpu
            // On waking the ground sinks out of focus, darkens and grows 6%: blur 10 → 30 px and brightness .85 → .55
            // without music (from the cover's own softness and .78 → .5 with it).
            Item {
                id: groundBox
                anchors.fill: parent
                scale: 1 + 0.06 * wake.ground // scale: the design's 1.06
                layer.enabled: root.gpu
                layer.effect: LockGroundFocus {
                    blur: (root.music ? 0 : 10 / 64) + 20 / 64 * wake.ground // scale: 10 px at rest without music, 20 px more awake
                    brightness: (root.music ? 0 : -0.15) - 0.3 * wake.ground // scale: brightness .85, then down a third
                }
                Image {
                    objectName: "lockWallpaper"
                    visible: !root.music
                    anchors.fill: parent
                    source: root.music ? "" : root.wallpaper
                    sourceSize: root.gpu ? Qt.size(1920, 1080) : Qt.size(192, 108) // scale: the frame; decoded small (soft) without shaders
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                }
                Image {
                    id: groundCover
                    visible: !root.gpu
                    x: 560; y: 140; width: 800; height: 800 // scale: the design's ground box
                    scale: 2.2 // scale: driftA's rest
                    opacity: 0.6 // scale: without shaders only one copy, dimmed
                    source: root.cover
                    sourceSize: Qt.size(1600 / root.tone.blur, 1600 / root.tone.blur) // scale: decoded small, the zoom makes it soft: 160 px is the design's 10 px blur
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                LockGround {
                    visible: root.gpu && root.music
                    anchors.fill: parent
                    source: groundCover
                    ground: root.ink.ground
                    gain: root.tone.gain
                    a: Qt.vector4d(2.2 + 0.3 * root.driftA, 9 * Math.PI / 180 * root.driftA, 32 * root.driftA, 24 * root.driftA) // scale: driftA at 50%: scale 2.5, 9°, translate 4% 3%
                    b: Qt.vector4d(2.8 - 0.4 * root.driftB, -12 * Math.PI / 180 * root.driftB, -40 * root.driftB, 16 * root.driftB) // scale: driftB at 50%: scale 2.4, −12°, translate −5% 2%
                }
            }
            Rectangle {
                anchors.fill: parent
                color: root.ink.shade
                // Awake it rises by 0.17 (no more than 0.75); without music it is the design's 0.28.
                opacity: Math.min(0.75, (root.music ? root.scrim : 0.28) + 0.17 * wake.scrim) // scale: the design's scrims
            }
            Canvas {
                visible: root.music
                // The darker edge: clear to 40%, then to the tone's dark at the corners (an ellipse about 30% 40%).
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.save(); ctx.translate(576, 432); ctx.scale(1901 / 916, 1) // scale: farthest-corner ellipse from (30%, 40%)
                    const g = ctx.createRadialGradient(0, 0, 0, 0, 0, 916) // scale: its vertical radius
                    g.addColorStop(0.4, "transparent"); g.addColorStop(1, Qt.alpha(root.ink.shade, root.tone.vignette))
                    ctx.fillStyle = g; ctx.fillRect(-1000, -600, 2000, 1200) // scale: past the frame
                    ctx.restore()
                }
            }
        }
        // 3. Frost behind the type only.
        LockDeckFrost {
            visible: root.gpu
            anchors.fill: parent
            source: backdrop
            maskSource: frostMask
            brightness: root.tone.frost - 1 // scale: brightness(frost) as an offset
        }
        // A plain dark under the type, for a tone whose ground runs to white: the frost alone can't hold white type.
        Rectangle {
            visible: root.gpu && root.tone.shade > 0
            anchors.fill: parent
            color: root.ink.shade
            opacity: root.tone.shade
            layer.enabled: visible
            layer.effect: LockDeckMask { maskSource: frostMask }
        }
        Canvas {
            id: frostMask
            anchors.fill: parent
            visible: false
            layer.enabled: root.gpu
            // [centre x, centre y, radius x, radius y]: the design's seven ellipses round the hours, minutes and lyric.
            readonly property var ellipses: root.music ? [[360, 320, 600, 480], [600, 520, 340, 300], [960, 470, 330, 320], [300, 810, 560, 230],
                [760, 860, 470, 210], [1170, 790, 420, 190], [1420, 880, 260, 160]] // scale: reference.dc.html .frost
                : [[360, 320, 600, 480], [600, 520, 340, 300], [960, 470, 330, 320], [1640, 420, 300, 560], [1420, 820, 260, 200]] // scale: no-music.dc.html .frost
            onEllipsesChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                for (const e of ellipses) {
                    ctx.save(); ctx.translate(e[0], e[1]); ctx.scale(e[2] / e[3], 1)
                    const g = ctx.createRadialGradient(0, 0, 0, 0, 0, e[3])
                    g.addColorStop(0.28, root.ink.shade); g.addColorStop(0.5, Qt.alpha(root.ink.shade, 0.7)) // scale: the design's falloff
                    g.addColorStop(0.72, Qt.alpha(root.ink.shade, 0.35)); g.addColorStop(1, "transparent") // scale: the design's falloff
                    ctx.fillStyle = g; ctx.fillRect(-e[3], -e[3], 2 * e[3], 2 * e[3])
                    ctx.restore()
                }
            }
        }
        // 4. Grain.
        LockGrain { visible: root.gpu; anchors.fill: parent; opacity: root.tone.grain }
        // 5. Print marks: crop corners and a centre cross.
        Shape {
            anchors.fill: parent
            ShapePath {
                strokeColor: Qt.alpha(root.ink.white, 0.4) // scale: the design's marks
                strokeWidth: 1 // scale: hairline
                fillColor: "transparent"
                PathSvg { path: "M24.5 44V24.5h20M1875.5 24.5h20v20M24.5 1036v19.5h20M1875.5 1055.5h20v-20M950 24.5h20M960.5 14v20" } // scale: the design's marks
            }
        }

        // 01 TIME. The hours: a window onto the sharp cover (or wallpaper), with a soft shadow. Awake, the hours shrink to
        // 0.34 into the top-left corner and the minutes, halved, slide in beside them on the same baseline.
        readonly property real hoursBaseline: 574 // scale: the design's shared baseline (40 + half-leading + ascent at 700 px)
        readonly property real hoursWeight: Deck.weight(root.now.getHours() * 60 + root.now.getMinutes())
        // The hours' width changes with the weight through the day ("09" at its heaviest reaches about x 950), so the
        // lens grows to cover them and the minutes stand off by the design's gap (as at 21:30), never nearer than x 812.
        // The last figure's letter spacing is added back: Qt takes it off the width, but the ink still reaches there.
        readonly property real hoursRight: hoursText.x + hoursText.implicitWidth - hoursText.font.letterSpacing
        readonly property real besideShift: Math.max(0, hoursRight + 84 - 812) // scale: the design's gap, and its minutes' x
        readonly property var months: Array.from({ length: 12 }, (_, i) => Qt.locale().standaloneMonthName(i)) // scale: a year
        readonly property real awakeBaseline: 40 + (hoursBaseline - 40) * 0.34 + 6 // scale: the hours' baseline in the corner
        Scale { id: hoursScale; origin.x: 40; origin.y: 40; xScale: 1 - 0.66 * wake.hours; yScale: xScale } // scale: to 0.34 about the design's padding
        Translate { id: hoursMove; x: 28 * wake.hours; y: 6 * wake.hours } // scale: the design's nudge
        component Figures: Text {
            textFormat: Text.PlainText
            color: root.ink.white
            font.family: FluidTokens.deckSans
            // No tabular figures: Inter's tabular 1 grows a foot the design doesn't have (Inter Tight's doesn't), and
            // these sit at fixed left edges, so equal widths buy nothing.
        }
        PullFigure {
            id: hoursGroup
            width: sheet.width; height: sheet.height
            pull: root.pull; output: root; fit: root.fit
            label: hoursText; wakeProgress: wake.hours
            Item {
                anchors.fill: parent
                visible: root.gpu && !!root.lensSource.toString()
                layer.enabled: visible
                layer.effect: LockDeckShadow {}
                transform: [hoursScale, hoursMove]
                Item {
                    anchors.fill: parent
                    layer.enabled: root.gpu
                    layer.effect: LockDeckMask { maskSource: hoursMask }
                    Image {
                        id: lens
                        readonly property real side: Math.max(820, sheet.hoursRight + 40) // scale: the design's lens, or past the hours
                        readonly property var curve: root.music ? root.tone.lens : Deck.WALL_LENS
                        // The cover in the design's lens; the wallpaper where the ground has it, so the hours are a clear window.
                        x: root.music ? -20 : 0; y: root.music ? -40 : 0 // scale: the design's lens corner
                        width: root.music ? side : 1920; height: root.music ? side : 1080 // scale: the lens, or the frame
                        source: root.lensSource
                        sourceSize: Qt.size(width, height) // scale: sharp at its size
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        layer.enabled: root.gpu && !!curve
                        layer.effect: LockDeckTone { tone: ({ curve: lens.curve, steps: false, ink: [0, 0, 0], paper: [1, 1, 1] }) }
                    }
                }
            }
            Item {
                id: hoursMask
                anchors.fill: parent
                visible: !root.gpu || !root.lensSource.toString() // without shaders or a picture, plain white hours
                layer.enabled: root.gpu
                transform: [hoursScale, hoursMove]
                Figures {
                    id: hoursText
                    objectName: "deckHours"
                    x: 40; y: sheet.hoursBaseline - baselineOffset // scale: the design's padding
                    text: Qt.formatTime(root.now, "HH")
                    font.pixelSize: 700 // scale: the design's hours
                    font.letterSpacing: -49 // scale: −0.07em
                    font.variableAxes: { "wght": sheet.hoursWeight }
                    font.weight: Deck.stepped(sheet.hoursWeight)
                }
            }
        }
        PullFigure {
            id: minutesGroup
            width: sheet.width; height: sheet.height
            pull: root.pull; output: root; fit: root.fit
            label: minutesText; wakeProgress: wake.minutes
            minutes: true
            Figures {
                id: minutesText
                objectName: "deckMinutes"
                x: 812 + sheet.besideShift; y: sheet.hoursBaseline - baselineOffset // scale: the design's minutes
                transform: [
                    Scale { origin.y: minutesText.baselineOffset; xScale: 1 - 0.5 * wake.minutes; yScale: xScale }, // scale: halved, about the baseline's start
                    Translate { x: -512 * wake.minutes; y: (sheet.awakeBaseline - sheet.hoursBaseline) * wake.minutes } // scale: the design's slide
                ]
                text: Qt.formatTime(root.now, "mm")
                font.pixelSize: 260 // scale: the design's minutes
                font.letterSpacing: -15.6 // scale: −0.06em
                font.weight: 200 // scale: the design's thin minutes
                font.variableAxes: { "wght": 200 } // scale: the design's thin minutes
            }
        }
        Rectangle {
            objectName: "deckSeconds"
            x: 826 + sheet.besideShift; y: 604; width: 236; height: 2 // scale: the seconds line
            opacity: 1 - wake.fade
            color: Qt.alpha(root.ink.white, 0.2) // scale: the design's unfilled line
            Rectangle { width: parent.width * root.second; height: parent.height; color: root.ink.white }
        }
        Figures {
            x: 826 + sheet.besideShift; y: 366 - height // scale: 14 px above the minutes
            opacity: 1 - wake.fade
            text: "01 — " + Qt.formatDate(root.now, "dddd d MMMM")
            font.pixelSize: 14 // scale: the design's date line
            font.letterSpacing: 0.14 // scale: 0.01em
            color: Qt.alpha(root.ink.white, 0.7) // scale: the design's date line
        }

        // The vertical column at the right edge: the title in Mincho, the kanji date beside it.
        component Tate: Column {
            id: tate
            property string text
            property int size
            property real tracking
            property color tint: root.ink.white
            property int weight: Font.Medium
            property string family: FluidTokens.deckMincho
            spacing: tracking
            Repeater {
                model: Deck.runs(tate.text)
                Item {
                    id: run
                    required property var modelData
                    width: run.modelData.upright ? tate.size : face.height
                    height: run.modelData.upright ? tate.size : face.width
                    anchors.horizontalCenter: parent?.horizontalCenter
                    Text {
                        id: face
                        anchors.centerIn: parent
                        rotation: run.modelData.upright ? 0 : 90 // scale: vertical-rl lays Latin on its side
                        text: run.modelData.text
                        textFormat: Text.PlainText
                        color: tate.tint
                        font.family: tate.family
                        font.pixelSize: tate.size
                        font.weight: tate.weight
                        font.letterSpacing: run.modelData.upright ? 0 : tate.tracking
                        // Vertical forms for upright glyphs (ー stands up, 、。 move to the top right), as vertical-rl does.
                        font.features: run.modelData.upright ? { "vert": 1 } : {} // scale: OpenType on/off
                    }
                }
            }
        }
        // Awake, the right column slides 70% of its width to the right and fades.
        Row {
            visible: root.music
            anchors.top: parent.top; anchors.right: parent.right
            anchors.topMargin: 64; anchors.rightMargin: 64 // scale: the design's column inset
            layoutDirection: Qt.RightToLeft
            spacing: 22 // scale: the design's column gap
            opacity: 1 - wake.column
            transform: Translate { x: 0.7 * width * wake.column } // scale: the design's 70%
            Tate { objectName: "deckTateTitle"; text: root.track?.title ?? ""; size: 64; tracking: 9; weight: 800 } // scale: Mincho 800, 64 px, 0.14em
            Tate {
                topPadding: 6 // scale: the design's date drop
                text: Deck.tateDate(root.now); size: 18; tracking: 6 // scale: 18 px, 0.34em
                tint: Qt.alpha(root.ink.white, 0.75) // scale: the design's date column
            }
        }

        // Without music the headline is today's micro-season (七十二候): the kanji, its reading, then its term. Click it
        // for its meaning at the bottom right; click again to hide it.
        AbstractButton {
            id: seasonKey
            objectName: "lockSeason"
            visible: !root.music
            enabled: !root.awake
            anchors.top: parent.top; anchors.right: parent.right
            anchors.topMargin: 72; anchors.rightMargin: 96 // scale: the design's headline inset
            implicitWidth: implicitContentWidth; implicitHeight: implicitContentHeight
            focusPolicy: Qt.TabFocus
            text: qsTr("Season: %1. Show its meaning").arg(root.season.meaning)
            Accessible.name: text
            opacity: 1 - wake.column
            transform: Translate { x: 0.7 * seasonKey.width * wake.column } // scale: the design's 70%
            onClicked: root.meaning = !root.meaning
            background: Rectangle {
                color: "transparent"
                anchors.fill: parent; anchors.margins: -8 // scale: the design's 8 px focus offset
                border.width: 2; border.color: root.ink.white // scale: the design's focus ring
                visible: seasonKey.visualFocus
            }
            contentItem: Row {
                id: seasonRow
                layoutDirection: Qt.RightToLeft
                spacing: 26 // scale: the design's headline gap
                Tate { text: root.season.kanji; size: 168; tracking: 10; weight: 800 } // scale: Mincho 800, 168 px, 0.06em
                Tate {
                    topPadding: 8 // scale: the design's drop
                    text: root.season.reading; size: 22; tracking: 6.6; weight: Font.Medium // scale: 22 px, 0.3em
                    tint: Qt.alpha(root.ink.white, 0.85) // scale: the design's reading
                }
                Tate {
                    topPadding: 8 // scale: the design's drop
                    text: root.season.term; size: 16; tracking: 6.4; weight: Font.Medium // scale: 16 px, 0.4em
                    tint: Qt.alpha(root.ink.white, 0.6) // scale: the design's term
                }
            }
        }
        Column {
            objectName: "lockSeasonMeaning"
            visible: !root.music && opacity > 0
            anchors.right: parent.right; anchors.bottom: parent.bottom
            anchors.rightMargin: 96; anchors.bottomMargin: 120 // scale: the design's meaning
            width: 360 // scale: the design's meaning
            spacing: 8 // scale: the design's gap
            opacity: !root.awake && root.meaning ? 1 : 0
            Tween on opacity { scope: root; NumberAnimation { duration: Motion.scaled(600); easing.type: Motion.standard } } // scale: the design's .6 s
            Figures {
                width: parent.width
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.WordWrap
                text: root.season.meaning
                color: root.ink.paper
                font.pixelSize: 22; font.weight: Font.Medium; font.letterSpacing: -0.22 // scale: 22 px, −0.01em
                lineHeight: 28; lineHeightMode: Text.FixedHeight // scale: the design's leading
            }
            Figures {
                width: parent.width
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.WordWrap
                text: qsTr("%1. One of the 72 seasons of the old calendar").arg(Deck.span(root.season, sheet.months))
                color: Qt.alpha(root.ink.white, 0.6) // scale: the design's note
                font.pixelSize: 14 // scale: the design's note
            }
        }
        // The foot without music: what a click does on the left, the battery on the right.
        Figures {
            visible: !root.music
            x: 64; y: 1080 - 36 - height // scale: the design's foot
            text: root.awake ? qsTr("Esc to rest") : qsTr("Click to wake. Click the season for its meaning")
            color: Qt.alpha(root.ink.white, 0.55) // scale: the design's foot
            font.pixelSize: 14 // scale: the design's foot
        }
        Figures {
            objectName: "lockBattery"
            visible: !root.music && root.lock.batteryFraction >= 0
            x: 1920 - 64 - width; y: 1080 - 36 - height // scale: the design's foot
            text: qsTr("Battery %1%").arg(Math.round(root.lock.batteryFraction * 100)) // scale: a percentage
            color: Qt.alpha(root.ink.white, 0.55) // scale: the design's foot
            font.pixelSize: 14 // scale: the design's foot
            opacity: 1 - wake.fade
        }

        // 03 LYRIC: the line before, the sung line large, the line after.
        Column {
            id: lyric
            objectName: "deckLyric"
            opacity: 1 - wake.lyric
            transform: Translate { y: 60 * wake.lyric } // scale: the design's step down
            x: 64; y: 640; width: 1300 // scale: the design's lyric block
            spacing: 16 // scale: the design's lyric gap
            readonly property var lines: root.lock.lyricLines ?? []
            readonly property int index: root.lock.lyricIndex ?? -1
            readonly property var line: index >= 0 && index < lines.length ? lines[index] : null
            readonly property string text: line?.text ?? ""
            readonly property bool ja: Deck.japanese(text)
            readonly property string small: ja ? FluidTokens.deckGothic : FluidTokens.deckSans
            visible: root.music && !!line
            component Aside: Text {
                width: lyric.width
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: root.ink.white
                font.family: lyric.small
                font.pixelSize: 22 // scale: the design's neighbour lines
                font.weight: Font.Medium
            }
            Aside { text: lyric.lines[lyric.index - 1]?.text ?? ""; opacity: 0.45 } // scale: the design's line before
            Flow {
                id: sung
                objectName: "deckSung"
                width: lyric.width
                readonly property string text: lyric.text
                Repeater {
                    model: Deck.tokens(lyric.line, lyric.lines[lyric.index + 1] ?? null, -1)
                    Item {
                        id: word
                        required property var modelData
                        readonly property bool done: root.position >= word.modelData.time
                        property real lit: done ? 1 : 0
                        Tween on lit { scope: word; NumberAnimation { duration: 180; easing.type: Motion.linear } } // scale: the design's .18s fill
                        width: probe.advanceWidth; height: probe.height * 1.08 // scale: line-height 1.08
                        Text {
                            id: probe
                            readonly property real advanceWidth: contentWidth
                            anchors.verticalCenter: parent.verticalCenter
                            visible: lyric.ja
                            text: word.modelData.text
                            textFormat: Text.PlainText
                            font.family: lyric.ja ? FluidTokens.deckMincho : FluidTokens.deckSans
                            font.pixelSize: lyric.ja ? 68 : 76 // scale: Mincho 68 px, Latin 76 px
                            font.weight: lyric.ja ? 800 : 760 // scale: the design's sung weights
                            font.variableAxes: lyric.ja ? ({}) : { "wght": 760 } // scale: the design's Latin weight
                            font.letterSpacing: lyric.ja ? 2.72 : -2.66 // scale: 0.04em and −0.035em
                            color: Qt.alpha(root.ink.white, 0.3 + 0.7 * word.lit) // scale: Japanese fills from 0.3
                        }
                        // Latin: each word is a 1.4 px outline that fills solid as it is sung.
                        Shape {
                            visible: !lyric.ja
                            anchors.fill: probe
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeColor: Qt.alpha(root.ink.white, 0.75) // scale: the design's outline
                                strokeWidth: 1.4 // scale: the design's outline
                                fillColor: Qt.alpha(root.ink.white, word.lit)
                                PathText { text: word.modelData.text; font: probe.font }
                            }
                        }
                    }
                }
            }
            Aside { text: lyric.lines[lyric.index + 1]?.text ?? ""; opacity: 0.6 } // scale: the design's line after
        }

        // The deck: a shadow rising from the bottom, a rule, and a 12-column grid.
        Rectangle {
            visible: root.music
            y: 860; width: parent.width; height: 220 // scale: the design's foot
            gradient: Gradient {
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 1; color: Qt.alpha(root.ink.shade, 0.55) } // scale: the design's foot
            }
        }
        Rectangle { visible: root.music; x: 64; y: 936; width: 1792; height: 1; color: Qt.alpha(root.ink.white, 0.22) } // scale: the design's rule
        Item {
            id: grid
            visible: root.music
            x: 64; y: 952; width: 1792; height: 104 // scale: the design's deck
            readonly property real column: (width - 11 * 24) / 12 // scale: 12 columns, 24 px gutters
            function at(n) { return (column + 24) * n } // scale: gutter
            function span(n) { return column * n + 24 * (n - 1) } // scale: gutter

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
                width: grid.span(4)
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
                        Image {
                            objectName: "deckSleeve"
                            width: 96; height: 96 // scale: the design's sleeve
                            source: root.cover
                            sourceSize: Qt.size(192, 192) // scale: twice the sleeve
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            Rectangle { width: parent.width; height: 1; color: Qt.alpha(root.ink.white, 0.25) } // scale: the sleeve's top light
                            Rectangle {
                                x: 8; width: 17; height: parent.height // scale: the obi, 17 px, 8 px in
                                color: root.ink.obi
                                clip: true
                                Rectangle { anchors.left: parent.right; width: 1; height: parent.height; color: Qt.alpha(root.ink.shade, 0.35) } // scale: the obi's edge
                                Tate {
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
                    width: grid.span(4) - 148 // scale: after the sleeve and its gap
                    spacing: 4 // scale: the design's title gap
                    Text {
                        width: parent.width
                        text: root.track?.title ?? ""
                        textFormat: Text.PlainText; elide: Text.ElideRight
                        color: root.ink.white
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
                x: grid.at(4); y: (grid.height - 50) / 2 + 6; width: grid.span(4); height: 44 // scale: centred, 6 px top padding, 44 tall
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
                x: grid.at(8) + (grid.span(2) - width) / 2; anchors.verticalCenter: parent.verticalCenter // scale: centred in its columns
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
                        objectName: "deckKey-" + modelData.id
                        width: 72 // scale: the design's key
                        latched: latch && root.playing
                        lamp: latch ? "centre" : ""
                        enabled: root.track?.[modelData.cap] !== false
                        text: latch && root.playing ? qsTr("Pause") : modelData.name
                        Accessible.checkable: latch
                        Accessible.checked: latch && root.playing
                        onClicked: { root.lock.media(modelData.id); root.fieldRequested() }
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
                x: grid.at(10); width: grid.span(2)
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8 // scale: the design's counter gap
                Row {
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
                        visible: root.length > 0
                    }
                }
                Small {
                    anchors.right: parent.right
                    visible: root.lock.batteryFraction >= 0
                    text: qsTr("Battery %1%").arg(Math.round(root.lock.batteryFraction * 100)) // scale: a percentage
                }
            }
        }

        LockWake {
            lock: root.lock
            release: root.pull?.release ?? 0
            support: root.pull?.support ?? 0
            line: wake
            awake: root.awake
            music: root.music
            failed: root.failed
            armed: root.armed
            userName: root.userName
            gpu: root.gpu
            onFieldRequested: root.fieldRequested()
            onSubmitRequested: root.submitRequested()
            onPowerRequested: action => root.powerRequested(action)
        }
    }
}
