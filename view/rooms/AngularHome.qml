pragma ComponentBehavior: Bound
import qs.core.client
import qs.view.contract
import qs.view.faces
import qs.view.cues
import qs.view.fluid
import qs.view.lock
import qs.view.shell
import qs.view.strata
import qs.view.ui
import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import "DayFold.js" as Fold
import "Lead.js" as Lead
import "TaskEntry.js" as TaskEntry
import "../fluid/Seasons.js" as Seasons

// Angular Home as a two-page spread (Z256, the owner's pick "C · Spread", docs/design/editorial-pilot/home.html;
// the language is docs/EDITORIAL_LANGUAGE.md). Folded at the centre: the left page is the day's lead story set huge
// (Lead.js picks it: a finished or running timer, late tasks, the inbox, open tasks, else the hour); the right page is
// the index of the day (the clock over the day ruler, the week, the rooms' live facts in the edition's order, upkeep);
// the deck runs along the foot. Monochrome, one signal (the palette's accent, for an alarm only), nothing round.
// Shared state belongs to HomeSession; the object names are Home's contract with Fluid Home and the tests.
Item {
    id: root
    required property HomeSession session
    readonly property bool active: session.active && visible
    readonly property var ink: FluidTokens.deck
    // A spread needs room for two pages; narrower, the lead stands over the index.
    readonly property bool spread: width >= 1100 // scale: two pages of at least 530
    readonly property real gutter: 40 // scale: the crease's gutter
    readonly property real deckTop: height - deck.height
    readonly property real pageHeight: deckTop - 33 // scale: the rule and its 16 px air either side
    readonly property real pageWidth: spread ? (width - 2 * gutter) / 2 : width
    implicitHeight: 820 // scale: the panel's room at 1920 × 1080

    component Caption: Text {
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.family: FluidTokens.deckSans
        font.pixelSize: 14 // scale: the language's caption
        font.features: { "tnum": 1 } // scale: tabular figures
        color: Qt.alpha(root.ink.white, 0.6) // scale: the language's second ink
    }
    // A word that does something: printed type with a hairline under it on hover or focus.
    component Word: AbstractButton {
        id: word
        property string label
        property string detail
        implicitWidth: row.implicitWidth
        implicitHeight: 28 // scale: a caption row's hit
        focusPolicy: Qt.TabFocus
        hoverEnabled: true
        Accessible.name: label
        contentItem: Row {
            id: row
            spacing: 10 // scale: label to detail
            Text {
                id: wordLabel
                text: word.label
                textFormat: Text.PlainText
                font.family: FluidTokens.deckSans
                font.pixelSize: 16 // scale: the language's body
                font.weight: Font.DemiBold
                color: Qt.alpha(root.ink.white, word.enabled ? 1 : 0.45) // scale: context ink when off
            }
            Caption {
                anchors.baseline: wordLabel.baseline
                visible: text !== ""
                text: word.detail
                color: Qt.alpha(root.ink.white, 0.45) // scale: context ink
            }
        }
        background: Item {
            Rectangle {
                y: parent.height - 2; width: parent.width; height: 1 // scale: a hairline
                color: root.ink.white
                visible: word.hovered || word.visualFocus
            }
        }
    }
    // A face's words in sentence case ("3 LISTS,2 DONE" → "3 lists · 2 done").
    function words(face) {
        const s = [face?.note ?? "", String(face?.detail ?? "").split(",").join(" · ")].filter(w => w !== "").join(" · ");
        return s.charAt(0) + s.slice(1).toLowerCase();
    }

    // The lead: what the left page is about, read from the rooms' own faces.
    readonly property var lead: {
        Clock.minuteStr;
        const timer = timersFace.item, tasks = tasksFace.item;
        const first = root.session.host.notifications.items[0];
        const late = tasks?.open.find(t => TaskEntry.state(t.due, tasks.today) === "overdue") ?? null;
        const note = timer?.shown.note ?? "";
        return Lead.pick({
            timer: !timer ? {} : { state: timer.alarm ? "done" : timer.running ? "running" : note === "HELD" ? "held" : "idle",
                                   figure: timer.figure, note: note.charAt(0) + note.slice(1).toLowerCase() },
            tasks: !tasks?.available ? {} : { open: tasks.open.length, late: tasks.late, firstLate: late?.text ?? "", next: tasks.open[0]?.text ?? "" },
            inbox: { unread: root.session.host.notifications.unread, summary: first?.summary ?? "", app: first?.appName ?? "" },
            clock: { hour: Clock.hourStr, minute: Clock.minuteStr, day: Qt.formatDate(Clock.date, "dddd d MMMM") }
        });
    }

    // The rooms' live facts. Faces are the house's one source for them (docs/ORBIT.md §5); here only their words are
    // set, so the faces themselves stay hidden. They are live only while Home is shown.
    readonly property var cards: [
        { room: "tasks", name: qsTr("Tasks"), loader: tasksFace },
        { room: "timers", name: qsTr("Timers"), loader: timersFace },
        { room: "notifications", name: qsTr("Inbox"), loader: inboxFace },
        { room: "workspaces", name: qsTr("Desk"), loader: deskFace }
    ]
    // In Overdrive, the edition's front page sets their order.
    readonly property var set: session.overdrive && session.frontPage.length === cards.length
        ? session.frontPage.map(r => cards.find(c => c.room === r)) : cards
    Loader { id: tasksFace; active: !!root.session.core; visible: false; sourceComponent: TasksFace { core: root.session.core; live: root.active } }
    Loader { id: timersFace; active: !!root.session.core; visible: false; sourceComponent: TimersFace { core: root.session.core; live: root.active } }
    Loader { id: inboxFace; visible: false; sourceComponent: NotificationsFace { host: root.session.host; live: root.active } }
    Loader { id: deskFace; visible: false; sourceComponent: WorkspacesFace { host: root.session.host; live: root.active } }

    // The sheet folded by the day, laid over the whole of Home (Overdrive; it is Home's sibling so it can cover it).
    Stratum {
        parent: root.session.surface
        x: 0
        y: 0
        z: 10
        width: root.width
        height: root.height
        name: "home.fold"
        gpu: false
        scope: root
        wanted: root.active
        sourceComponent: DayFoldSheet {
            rise: root.session.sunrise
            set: root.session.sunset
            autonomous: false
            Component.onCompleted: {
                // The ruler's resting place: the page may still be sliding in out of the crease.
                const at = rightPage.x + contents.x + dayRuler.x;
                from = root.width > 0 ? at / root.width : 0;
                span = root.width > 0 ? dayRuler.width / root.width : 1;
                if (root.session.foldSnapshot) {
                    sheet = root.session.foldSnapshot;
                    opened = root.session.foldOpened;
                } else {
                    open();
                    root.session.foldSnapshot = sheet;
                    root.session.foldOpened = opened;
                    root.session.printing = Fold.printing(sheet);
                }
            }
        }
    }

    // The pages unfold out of the crease each time Home is shown; the crease draws from its middle.
    Appear { id: leftIn; shown: root.active; scope: root; name: "home.page"; fromX: 1; fromY: 0; distance: 40 } // scale: a page's travel
    Appear { id: rightIn; shown: root.active; scope: root; name: "home.page"; fromX: -1; fromY: 0; distance: 40 } // scale: a page's travel
    Rectangle {
        objectName: "home.crease"
        visible: root.spread
        x: root.width / 2; y: 0
        width: 1; height: root.pageHeight
        color: Qt.alpha(root.ink.white, 0.4) // scale: the mark ink
        transform: Scale { origin.y: root.pageHeight / 2; yScale: leftIn.value }
    }

    // ── The left page: the lead story ─────────────────────────────────────────────────────────────────────────────
    Item {
        id: leftPage
        x: 0; y: 0
        width: root.pageWidth
        height: root.spread ? root.pageHeight : root.pageHeight * 0.45 // scale: the lead's share when stacked
        opacity: leftIn.value
        transform: leftIn.shift
        // The sky, as the image the lead is set over (HomeSky: the astronomical clock, M10).
        HomeSky {
            id: homeSky
            anchors.fill: parent
            opacity: 0.6 // scale: under the type
            sky: root.session.sky
            active: root.active
            quietTo: 0
            quietFrom: width
        }
        Caption {
            id: kicker
            text: qsTr("Lead · %1").arg(root.lead.kicker)
            color: root.ink.white
        }
        Caption {
            anchors.top: kicker.bottom; anchors.topMargin: 4 // scale: caption leading
            text: (Config.options.profile.displayName || root.session.host.system.user)
                  + " · " + qsTr("up %1 h %2 m").arg(Math.floor(root.session.uptimeMinutes / 60)).arg(root.session.uptimeMinutes % 60)
        }
        // Edit the profile and lock the session: two joined keys, Mincho on the caps.
        DeckBezel {
            anchors.top: parent.top
            anchors.right: tate.left; anchors.rightMargin: 24 // scale: a gutter
            Repeater {
                model: [
                    { name: "home.profile", label: "編集", hint: qsTr("Edit profile") },
                    { name: "home.lock", label: "施錠", hint: qsTr("Lock session") }
                ]
                DeckKey {
                    id: smallKey
                    required property var modelData
                    objectName: modelData.name
                    implicitWidth: 56; implicitHeight: 40 // scale: a small key
                    text: modelData.hint
                    onClicked: modelData.name === "home.lock" ? root.session.lock() : root.session.editProfile()
                    Text {
                        text: smallKey.modelData.label
                        textFormat: Text.PlainText
                        color: Qt.alpha(root.ink.white, 0.8) // scale: the key's print
                        font.family: FluidTokens.deckMincho
                        font.pixelSize: 13; font.letterSpacing: 2 // scale: 13 px Mincho, 0.16em
                    }
                }
            }
        }
        // 本日 (today), set down the page's inner edge, its reading beside it.
        Row {
            id: tate
            anchors.top: parent.top
            anchors.right: parent.right
            layoutDirection: Qt.RightToLeft
            spacing: 12 // scale: column to reading
            DeckTate { text: "本日"; size: Math.round(Math.min(96, root.pageHeight * 0.13)); weight: Font.ExtraBold } // scale: the seal's size
            DeckTate { text: "ほんじつ"; size: 14; tint: Qt.alpha(root.ink.white, 0.6) } // scale: the reading
        }
        // The lead figure, as large as the page allows; a tap opens its room.
        AbstractButton {
            id: leadFigure
            objectName: "home.lead"
            x: -8; y: 64 // scale: the figure's optical inset; under the kicker
            width: tate.x - 24 - x // scale: clear of the column
            height: headline.y - y - 8 // scale: air over the headline
            // Digits run about 0.6 em wide and stand about 0.74 em tall in Inter.
            readonly property real size: Math.max(72, Math.min(height / 0.76, width / (Math.max(1, root.lead.figure.length) * 0.56))) // scale: the face's figure metrics
            enabled: root.lead.room !== ""
            focusPolicy: Qt.TabFocus
            Accessible.name: root.lead.headline
            onClicked: root.session.navigate(root.lead.room)
            background: null
            contentItem: Text {
                text: root.lead.figure
                textFormat: Text.PlainText
                verticalAlignment: Text.AlignBottom
                font.family: FluidTokens.deckSans
                font.pixelSize: leadFigure.size
                font.weight: Font.ExtraBold
                font.letterSpacing: -0.07 * leadFigure.size // scale: −0.07em, as the lock's hours
                font.features: { "tnum": 1 } // scale: tabular figures
                color: root.ink.white
            }
        }
        Text {
            id: headline
            y: parent.height - height - 16 // scale: over the signal bar
            width: Math.min(parent.width - 40, 720) // scale: a readable measure
            text: root.lead.headline
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.family: FluidTokens.deckSans
            font.pixelSize: root.spread ? 40 : 26 // scale: the title size; the readout when stacked
            font.weight: Font.Bold
            font.letterSpacing: root.spread ? -1.2 : -0.8 // scale: −0.03em of 40 and 26
            lineHeight: 1.05 // scale: headline leading
            color: root.ink.white
        }
        Rectangle {
            objectName: "home.leadSignal"
            y: parent.height - 3 // scale: the signal bar
            width: 64; height: 3 // scale: the signal bar
            visible: root.lead.alarm
            color: Design.accent
        }
    }

    // ── The right page: the index of the day ──────────────────────────────────────────────────────────────────────
    Item {
        id: rightPage
        x: root.spread ? root.width / 2 + root.gutter : 0
        y: root.spread ? 0 : leftPage.height + 24 // scale: a gutter when stacked
        width: root.pageWidth
        height: root.pageHeight - y
        opacity: rightIn.value
        transform: rightIn.shift

        // The masthead: "Today"; in Overdrive the edition and its printing (DayFold), in sentence case.
        Caption {
            id: indexTitle
            readonly property string edition: root.session.overdrive && root.session.edition !== ""
                ? root.session.edition + (root.session.printing !== "" ? " · " + root.session.printing : "") : ""
            text: edition === "" ? qsTr("Today") : edition.charAt(0) + edition.slice(1).toLowerCase()
            color: root.ink.white
        }
        // Today's micro-season, as on the lock.
        Row {
            readonly property var season: Seasons.at(Clock.date.getMonth() + 1, Clock.date.getDate())
            anchors.right: parent.right
            anchors.baseline: indexTitle.baseline
            spacing: 10 // scale: kanji to reading
            Text {
                id: seasonKanji
                text: parent.season.kanji
                textFormat: Text.PlainText
                font.family: FluidTokens.deckMincho
                font.pixelSize: 22; font.weight: Font.ExtraBold // scale: the season's caption kanji
                color: root.ink.white
            }
            Caption { anchors.baseline: seasonKanji.baseline; text: parent.season.reading }
        }

        Column {
            id: contents
            anchors.top: indexTitle.bottom; anchors.topMargin: 16 // scale: under the title
            width: parent.width

            // 01: the clock and the day, over the day's ruler.
            Item {
                width: contents.width
                height: 76 // scale: an index row
                Caption { y: 14; text: "01" } // scale: the number's drop
                RollingDigits {
                    id: clockFace
                    objectName: "home.clock"
                    x: 48; y: 4 // scale: the figure column; optical top
                    text: Clock.hourStr + ":" + Clock.minuteStr
                    font.family: FluidTokens.deckSans
                    font.features: ({ "tnum": 1 })
                    font.pixelSize: 52 // scale: the index's figure
                    font.weight: Font.Bold
                    font.letterSpacing: -2 // scale: −0.04em
                    // Idle: the clock breathes, once every two seconds (MONTAGE.md §4.5), in ink only.
                    color: Qt.alpha(root.ink.white, 1 - 0.25 * (0.5 - 0.5 * Math.cos(2 * Math.PI * breath.phase))) // scale: a quarter's breath
                    IdleLoop { id: breath; scope: clockFace; name: "home.clock"; period: 2400 }
                }
                Column {
                    x: Math.max(260, clockFace.x + clockFace.width + 32) // scale: the words column
                    y: 8 // scale: the words' drop
                    width: contents.width - x
                    spacing: 2 // scale: caption leading
                    Text {
                        width: parent.width
                        text: Qt.formatDate(Clock.date, "dddd d MMMM")
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.family: FluidTokens.deckSans
                        font.pixelSize: 22; font.weight: Font.DemiBold // scale: the index's name
                        color: root.ink.white
                    }
                    // The sky's next word: sunrise or sunset, and the moon's light.
                    Caption {
                        readonly property var next: (root.session.sky?.next ?? []).find(e => e.kind === "sun.rise" || e.kind === "sun.set")
                        width: parent.width
                        visible: !!root.session.sky
                        color: Qt.alpha(root.ink.white, 0.45) // scale: context ink
                        text: (next ? (next.kind === "sun.rise" ? qsTr("Sunrise ") : qsTr("Sunset ")) + Qt.formatTime(new Date(next.at), "HH:mm") + " · " : "")
                              + qsTr("moon %1%").arg(Math.round(100 * (root.session.sky?.moon?.illumination ?? 0))) // scale: a percentage
                    }
                }
            }
            // The day's ruler (DayRuler: daylight's share, the sidereal margin, the moment in three frames).
            DayRuler {
                id: dayRuler
                width: contents.width
                sky: root.session.sky
                journey: root.session.core?.journeyData ?? null
                lapse: homeSky.lapse
                active: root.active
            }
            Item { width: 1; height: 12 } // scale: air under the ruler
            FWeek {
                objectName: "home.week"
                width: contents.width
                journey: root.session.core?.journeyData ?? null
                week: root.session.calendarWeek
                selectedDate: root.session.calendarSelection
                onWeekChanged: root.session.calendarWeek = week
                onSelectedDateChanged: root.session.calendarSelection = selectedDate
            }
            Item { width: 1; height: 8 } // scale: air over the rows

            // 02–05: the rooms' live facts, ruled; a tap opens the room.
            Repeater {
                model: root.set
                AbstractButton {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property var face: modelData.loader.item
                    objectName: "home.row." + modelData.room
                    width: contents.width
                    // Rows share what's left; in an edition the front page's lead row stands half again as tall.
                    readonly property bool lead: root.session.overdrive && index === 0 && root.session.frontPage.length === root.cards.length
                    height: Math.max(56, Math.min(84, (rightPage.height - contents.y - 420) / 4.5)) * (lead ? 1.5 : 1) // scale: four rows and a half
                    
                    visible: !!face
                    focusPolicy: Qt.TabFocus
                    hoverEnabled: true
                    Accessible.name: modelData.name + " " + (face?.figure ?? "") + " " + root.words(face)
                    onClicked: root.session.navigate(modelData.room)
                    background: Item {
                        Rectangle {
                            y: parent.height - 1; width: parent.width; height: 1 // scale: a hairline
                            color: Qt.alpha(root.ink.white, row.hovered || row.visualFocus ? 0.6 : 0.15) // scale: hairline, lit on hover
                        }
                    }
                    contentItem: Item {
                        Caption { y: 14; text: String(row.index + 2).padStart(2, "0") } // scale: the number's drop
                        Text {
                            x: 48; y: 2 // scale: the figure column
                            width: 196 // scale: the figure column
                            text: row.face?.figure ?? ""
                            textFormat: Text.PlainText
                            fontSizeMode: Text.HorizontalFit
                            minimumPixelSize: 24 // scale: a readout's floor
                            font.family: FluidTokens.deckSans
                            font.pixelSize: Math.min(row.lead ? 76 : 52, row.height * 0.66) // scale: the index's figure; the title size for the lead
                            font.weight: row.face?.figureWeight === Font.Light ? Font.Light : Font.Bold
                            font.letterSpacing: -1.5 // scale: −0.03em at the figure size
                            color: root.ink.white
                        }
                        Text {
                            id: rowName
                            x: 260; y: 8 // scale: the words column
                            text: row.modelData.name
                            textFormat: Text.PlainText
                            font.family: FluidTokens.deckSans
                            font.pixelSize: 22; font.weight: Font.DemiBold // scale: the index's name
                            color: root.ink.white
                        }
                        Row {
                            x: 260; anchors.top: rowName.bottom; anchors.topMargin: 2 // scale: caption leading
                            spacing: 8 // scale: mark to words
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 8; height: 8 // scale: the signal mark
                                visible: row.face?.alarm ?? false
                                color: Design.accent
                            }
                            Caption {
                                width: row.width - 280 // scale: the words column
                                color: Qt.alpha(root.ink.white, 0.45) // scale: context ink
                                text: root.words(row.face)
                            }
                        }
                    }
                }
            }
        }

        // Upkeep and the desk: words on one rule at the page's foot.
        Item {
            id: upkeep
            readonly property var updates: root.session.host.hostActions.updates
            anchors.bottom: parent.bottom
            width: parent.width
            height: 118 // scale: two caption-and-word rows
            Rectangle { width: parent.width; height: 1; color: Qt.alpha(root.ink.white, 0.15) } // scale: a hairline
            Caption { y: 10; text: qsTr("Upkeep") + (upkeep.updates.available && upkeep.updates.count > 0 ? " — " + qsTr("the host has news") : "") } // scale: caption drop
            Row {
                y: 30; spacing: 20 // scale: the row's drop; word spacing
                Word {
                    objectName: "home.checkUpdates"
                    label: upkeep.updates.checking ? qsTr("Checking…") : qsTr("Check updates")
                    detail: upkeep.updates.checking ? "" : upkeep.updates.available ? qsTr("%1 waiting").arg(upkeep.updates.count) : qsTr("unavailable")
                    enabled: !upkeep.updates.checking
                    onClicked: root.session.checkUpdates()
                }
                Word { objectName: "home.updates"; label: qsTr("Host updates…"); onClicked: root.session.openHost("updates") }
                Word { objectName: "home.updateFart"; label: qsTr("Update ZÆTHERION"); detail: "git"; onClicked: root.session.updateFart() }
            }
            Caption { y: 64; text: qsTr("Desk") } // scale: the second row's drop
            Row {
                y: 84; spacing: 20 // scale: the second row's drop; word spacing
                Word { objectName: "home.wallpapers"; label: qsTr("Wallpaper"); onClicked: root.session.openHost("wallpapers") }
                Word { objectName: "home.themes"; label: qsTr("Presets"); onClicked: root.session.openHost("themes") }
                Word { objectName: "home.settings"; label: qsTr("Settings"); onClicked: root.session.openHost("settings") }
                Word { objectName: "home.media"; label: qsTr("Media room ›"); onClicked: root.session.navigate("media") }
            }
        }
    }

    // ── The deck along the foot ───────────────────────────────────────────────────────────────────────────────────
    Rectangle { y: root.deckTop - 16; width: root.width; height: 1; color: Qt.alpha(root.ink.white, 0.22) } // scale: the deck's rule
    MusicDeck {
        id: deck
        y: root.height - height
        width: root.width
        height: implicitHeight
        track: root.session.player
        position: root.session.host.media.position
        keyNames: ({ previous: "home.previous", toggle: "home.play", next: "home.next" })
        onMedia: action => action === "previous" ? root.session.previous() : action === "next" ? root.session.next() : root.session.togglePlaying()
    }
}
