import qs.view.cues
import qs.view.strata
import qs.view.ui
import qs.view.fluid
import qs.view.lock
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "WeekLedger.js" as Ledger

// One week of the calendar (Home). Seven days on a rule, Monday first (Z256, the editorial spread): the selected day
// is a paper slip, today carries a 2 px rule; ‹ › move by a week and the days are carried in (calendar.swap).
ColumnLayout {
    id: root
    property date selectedDate: Clock.date
    // The journey ({days: {date: {room: visits}}}): in Overdrive each past day is inked by its use (WeekLedger, §42).
    property var journey: null
    // The Monday of the week shown.
    property date week: monday(Clock.date)
    readonly property bool thisWeek: sameDay(week, monday(Clock.date))
    readonly property int weekNumber: isoWeek(new Date(week.getFullYear(), week.getMonth(), week.getDate() + 3))

    function monday(d) {
        return new Date(d.getFullYear(), d.getMonth(), d.getDate() - (d.getDay() + 6) % 7);
    }
    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }
    // ISO 8601 week number of a Thursday.
    function isoWeek(thursday) {
        const first = new Date(thursday.getFullYear(), 0, 4);
        return 1 + Math.round(((thursday - first) / 86400000 - 3 + (first.getDay() + 6) % 7) / 7);
    }
    // The week changes on the click; the new tiles then fade and shift in (docs/CUES.md Q2).
    function shiftWeek(delta) {
        root.week = new Date(root.week.getFullYear(), root.week.getMonth(), root.week.getDate() + 7 * delta);
        root.way = delta < 0 ? -1 : 1;
        swap.replay();
    }
    function today() {
        root.way = monday(Clock.date) < root.week ? -1 : 1;
        root.week = monday(Clock.date);
        root.selectedDate = Clock.date;
        swap.replay();
    }

    spacing: 8
    // Z247: the new week is carried in from the side it lies on (later weeks from the right).
    property int way: 1
    Appear { id: swap; shown: true; name: "calendar.swap"; scope: root; fromX: root.way; fromY: 0; distance: 40 } // scale: a week's push, open for Astra
    readonly property var ink: FluidTokens.deck
    component Caption: Text {
        textFormat: Text.PlainText
        font.family: FluidTokens.deckSans
        font.pixelSize: 14 // scale: the language's caption
        font.features: { "tnum": 1 } // scale: tabular figures
        color: Qt.alpha(root.ink.white, 0.6) // scale: the language's second ink
    }
    component StepKey: DeckKey {
        id: step
        implicitWidth: 36; implicitHeight: 30 // scale: a small key
        property string glyph
        Text {
            text: step.glyph
            textFormat: Text.PlainText
            color: Qt.alpha(root.ink.white, step.enabled ? 0.85 : 0.35) // scale: the key's print
            font.family: FluidTokens.deckSans
            font.pixelSize: 14 // scale: the key's print
        }
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: 2 // scale: joined keys
        Caption {
            Layout.fillWidth: true
            text: qsTr("Week %1 · %2").arg(String(root.weekNumber).padStart(2, "0")).arg(Qt.formatDate(root.week, "MMMM yyyy"))
        }
        StepKey { visible: !root.thisWeek; implicitWidth: 64; glyph: qsTr("Today"); text: qsTr("This week"); onClicked: root.today() } // scale: a word key
        StepKey { glyph: "‹"; text: qsTr("Previous week"); onClicked: root.shiftWeek(-1) }
        StepKey { glyph: "›"; text: qsTr("Next week"); onClicked: root.shiftWeek(1) }
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: 2 // scale: the days stand on one rule
        uniformCellSizes: true
        opacity: swap.value
        transform: swap.shift
        Repeater {
            model: 7
            AbstractButton {
                id: day
                required property int index
                readonly property date date: new Date(root.week.getFullYear(), root.week.getMonth(), root.week.getDate() + index)
                readonly property bool selected: root.sameDay(date, root.selectedDate)
                readonly property bool isToday: root.sameDay(date, Clock.date)
                readonly property bool weekend: index > 4
                Layout.fillWidth: true
                implicitHeight: 60 // scale: a key's height
                hoverEnabled: true
                Accessible.name: Qt.formatDate(date, "dddd d MMMM")
                onClicked: {
                    Feedback.play("ui.click");
                    root.selectedDate = date;
                }
                // A paper slip for the selected day; a hairline under a hovered one. Nothing leans, nothing is round.
                background: Item {
                    id: tile
                    readonly property color textColor: root.ink.obiInk
                    Rectangle {
                        anchors.fill: parent
                        color: day.selected ? root.ink.obi : "transparent"
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width; height: 1 // scale: a hairline
                        visible: !day.selected && (day.hovered || day.down)
                        color: Qt.alpha(root.ink.white, 0.4) // scale: the mark ink
                    }
                    // Overdrive: the day as a ledger, inked from the bottom by how much FART was used that day, with the
                    // number of the room it was spent in most (docs/OVERDRIVE.md §42).
                    Stratum {
                        id: ledger
                        readonly property string key: Qt.formatDate(day.date, "yyyy-MM-dd")
                        readonly property real share: Ledger.share(root.journey?.days, key)
                        anchors.fill: parent
                        name: "week.ledger." + day.index
                        gpu: false
                        scope: day
                        wanted: share > 0
                        sourceComponent: Item {
                            opacity: Motion.drive
                            Rectangle {
                                x: 4
                                y: parent.height - 3 - height
                                width: parent.width - 8
                                height: Math.max(2, (parent.height - 6) * ledger.share)
                                color: Qt.alpha(day.selected ? tile.textColor : root.ink.white, 0.24) // scale: the ledger's ink
                            }
                            FText {
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                y: 4
                                text: Ledger.dominant(root.journey?.days, ledger.key)
                                technical: true
                                font.pixelSize: Design.caption
                                color: day.selected ? tile.textColor : Qt.alpha(root.ink.white, 0.6) // scale: second ink
                            }
                        }
                    }
                }
                contentItem: Item {
                    Caption {
                        x: 10; y: 6 // scale: the slip's inset
                        text: Qt.formatDate(day.date, "ddd")
                        font.pixelSize: 13 // scale: the day's caption
                        color: day.selected ? tile.textColor : Qt.alpha(root.ink.white, day.weekend ? 0.45 : 0.6) // scale: context / second ink
                    }
                    Text {
                        x: 9; y: 22 // scale: the slip's inset
                        text: day.date.getDate()
                        textFormat: Text.PlainText
                        font.family: FluidTokens.deckSans
                        font.pixelSize: 26 // scale: the readout size
                        font.weight: day.selected || day.isToday ? Font.ExtraBold : Font.Light
                        font.letterSpacing: -0.8 // scale: −0.03em
                        color: day.selected ? tile.textColor : root.ink.white
                    }
                    // Today, when another day is selected.
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 10 // scale: the slip's inset
                        anchors.bottom: parent.bottom
                        width: 24; height: 2 // scale: today's rule
                        visible: day.isToday && !day.selected
                        color: root.ink.white
                    }
                }
            }
        }
    }
}
