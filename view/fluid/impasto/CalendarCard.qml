// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C A L E N D A R   C A R D                                              │
// │   the month · today, stepping, the day's agenda                          │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: the month page only; days carry no marks and open no day page until an agenda
// and tasks contract exists (bar/island/controls/CalendarCard.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.ui
import qs.view.fluid

Card {
    id: root
    property date today: new Date()
    property int offsetMonths: 0
    readonly property var weekdays: qsTr("M T W T F S S").split(" ")
    readonly property date shown: new Date(today.getFullYear(), today.getMonth() + offsetMonths, 1)
    readonly property int year: shown.getFullYear()
    readonly property int month: shown.getMonth()
    readonly property int daysInMonth: new Date(year, month + 1, 0).getDate()
    readonly property int daysInPrevious: new Date(year, month, 0).getDate()
    // Monday first.
    readonly property int leadingBlanks: (new Date(year, month, 1).getDay() + 6) % 7
    readonly property bool showingThisMonth: offsetMonths === 0
    // Upstream's 24 × 22 steps; kept at the shell's minimum hit size.
    component Step: TransportKey { font.pixelSize: 12 } // scale: upstream step glyph
    ColumnLayout {
        anchors.fill: parent
        spacing: 9 // scale: upstream CalendarCard rhythm
        RowLayout {
            Layout.fillWidth: true
            spacing: 6 // scale: upstream heading gap
            Text {
                objectName: "calendarMonth"
                text: Qt.formatDate(root.shown, "MMMM")
                font.family: FluidTokens.sans; font.pixelSize: 14; font.weight: Font.DemiBold // scale: upstream fontSizeMedium
                color: FluidTokens.widgetText
            }
            Text {
                text: root.year
                font.family: FluidTokens.sans; font.pixelSize: 14 // scale: upstream fontSizeMedium
                color: FluidTokens.widgetMuted
            }
            Item { Layout.fillWidth: true }
            Text {
                visible: root.showingThisMonth
                text: Qt.formatDate(root.today, "dddd")
                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
                color: Design.readable(Design.accent, Design.hover)
            }
            Step { objectName: "calendarToday"; visible: !root.showingThisMonth; implicitWidth: 52; label: qsTr("Today"); text: qsTr("Today"); font.family: FluidTokens.sans; font.pixelSize: 10; onClicked: root.offsetMonths = 0 } // scale: upstream PillButton
            Step { objectName: "calendarBack"; label: qsTr("Previous month"); text: "󰅁"; onClicked: root.offsetMonths -= 1 }
            Step { objectName: "calendarNext"; label: qsTr("Next month"); text: "󰅂"; onClicked: root.offsetMonths += 1 }
        }
        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 7
            rowSpacing: 2; columnSpacing: 2 // scale: upstream day grid gaps
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => root.offsetMonths += event.angleDelta.y < 0 ? 1 : -1
            }
            Repeater {
                model: root.weekdays
                Text {
                    required property string modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 16 // scale: upstream weekday row
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    font.family: FluidTokens.sans; font.pixelSize: 10; font.weight: Font.DemiBold // scale: upstream fontSizeLabel
                    color: FluidTokens.widgetMuted
                }
            }
            Repeater {
                model: 42
                Item {
                    id: cell
                    required property int index
                    readonly property int offset: index - root.leadingBlanks
                    readonly property bool inMonth: offset >= 0 && offset < root.daysInMonth
                    readonly property int day: offset < 0 ? root.daysInPrevious + offset + 1
                        : offset >= root.daysInMonth ? offset - root.daysInMonth + 1 : offset + 1
                    readonly property bool isToday: inMonth && root.showingThisMonth && day === root.today.getDate()
                    objectName: isToday ? "calendarTodayCell" : ""
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height, 34); height: width // scale: upstream day disc
                        radius: width / 2
                        color: cell.isToday ? Design.accent : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: cell.day
                            font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
                            font.weight: cell.isToday ? Font.DemiBold : Font.Normal
                            color: cell.isToday ? Design.onAccent : cell.inMonth ? FluidTokens.widgetText : FluidTokens.widgetMuted
                            opacity: cell.inMonth ? 1 : 0.35 // scale: upstream outside-month dim
                        }
                    }
                }
            }
        }
    }
}
