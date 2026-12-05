// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   M O D U L E   C A R D
// │   a module's detail · heading on a mark, then rows
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: FluidTokens roles, Detail.js card metrics (components/ModuleCard.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.fluid
import "Detail.js" as Detail

// Every module's detail is one of these, so they share their margins, their heading and the height of their rows,
// and a card's height is Detail.cardHeight of what it holds. The mark is whatever the module draws itself as, in a
// Detail.mark box; the rows go in as children. The island's page slot is its margins: cardInset + cardPadding.
ColumnLayout {
    id: root
    property alias mark: markSlot.data
    property string title: ""
    property string subtitle: ""
    // A figure on the right of the heading, for the one number the card is about.
    property string figure: ""
    property color figureColor: FluidTokens.widgetText
    default property alias rows: body.data
    spacing: Detail.cardGap
    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: Detail.mark
        spacing: 12 // scale: upstream heading gap
        Item { id: markSlot; Layout.preferredWidth: Detail.mark; Layout.preferredHeight: Detail.mark }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2 // scale: upstream heading lines
            Text {
                objectName: "cardTitle"
                Layout.fillWidth: true
                text: root.title
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 14; font.weight: Font.DemiBold // scale: Theme.fontSizeMedium
                color: FluidTokens.widgetText
            }
            Text {
                objectName: "cardSubtitle"
                Layout.fillWidth: true
                visible: text !== ""
                text: root.subtitle
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
                color: FluidTokens.widgetMuted
            }
        }
        Text {
            objectName: "cardFigure"
            visible: root.figure !== ""
            text: root.figure
            font.family: FluidTokens.sans; font.pixelSize: Detail.cardFigure; font.weight: Font.DemiBold
            color: root.figureColor
        }
    }
    ColumnLayout {
        id: body
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: children.length > 0
        spacing: Detail.cardRowGap
    }
}
