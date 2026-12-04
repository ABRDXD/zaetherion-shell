// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   N O T I F I C A T I O N S   C A R D
// │   what the bell opens · the kept history, one line each
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: NotificationsDomain, newest first; a row opens only a live notification (bar/modules/NotificationsModule.qml, its detail).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.view.contract
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

// A bell (crossed out in Do Not Disturb) with what is kept; the history one line each, then Do Not Disturb and Clear.
ModuleCard {
    id: card
    required property NotificationsDomain notifications
    // A row was opened: the island gets out of the way of the window that comes up.
    signal opened()
    // The domain keeps newest last; the card shows newest first.
    readonly property var history: notifications.items.slice().reverse()
    readonly property int kept: history.length
    // Rows shown before the list scrolls; Island.pageHeight counts the same.
    readonly property int shown: Math.min(Detail.cardListRows, kept)
    title: qsTr("Notifications")
    subtitle: [kept === 0 ? qsTr("Nothing new") : qsTr("%1 kept").arg(kept)]
        .concat(notifications.dnd ? [qsTr("Do Not Disturb")] : []).join(" · ")
    mark: RingIndicator {
        anchors.fill: parent
        thickness: 3 // scale: upstream card ring
        progress: 0
        trackColor: FluidTokens.indicatorDim
        Mark { text: card.notifications.dnd ? "󰂛" : "󰂚"; font.pixelSize: 20; color: card.notifications.dnd ? FluidTokens.widgetMuted : FluidTokens.indicator } // scale: upstream bell
    }
    // Rows of the card's height, so the list is a whole number of rows tall and scrolls past six. It reaches past the
    // card's edges by the hover's overhang, so its text lines up with the rows below.
    ListView {
        objectName: "notificationsCardList"
        Layout.fillWidth: true
        Layout.leftMargin: -8; Layout.rightMargin: -8 // scale: upstream hover overhang
        Layout.preferredHeight: card.shown * Detail.cardRow + Math.max(0, card.shown - 1) * Detail.cardRowGap
        visible: card.kept > 0
        clip: true
        spacing: Detail.cardRowGap
        boundsBehavior: Flickable.StopAtBounds
        model: card.history
        delegate: Item {
            id: entry
            required property var modelData
            readonly property bool critical: modelData.urgency === "critical"
            readonly property bool opens: !!modelData.live
            width: ListView.view.width
            height: Detail.cardRow
            HoverHandler { id: hover; cursorShape: entry.opens ? Qt.PointingHandCursor : Qt.ArrowCursor }
            // A click is the notification's default action while it is live; the island closes after it.
            TapHandler {
                enabled: entry.opens
                onTapped: { card.notifications.invoke(String(entry.modelData.id), "default", ""); card.opened() }
            }
            Rectangle {
                anchors.fill: parent
                radius: 8 // scale: Theme.radiusSmall
                color: Design.hover
                opacity: hover.hovered ? 1 : 0
                Tween on opacity { NumberAnimation { duration: Motion.impastoFast } }
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8; anchors.rightMargin: 8 // scale: upstream overhang
                spacing: 8 // scale: upstream row gap
                ClippingRectangle {
                    Layout.preferredWidth: 16; Layout.preferredHeight: 16 // scale: upstream row picture
                    radius: width * 0.28 // scale: Theme.pictureCorner
                    color: image.visible ? "transparent" : entry.critical ? Design.danger : Design.hover
                    Image {
                        id: image
                        anchors.fill: parent
                        source: entry.modelData.image || entry.modelData.icon || ""
                        visible: String(source) !== "" && status === Image.Ready
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize: Qt.size(32, 32) // scale: twice the picture
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !image.visible
                        text: entry.critical ? "󰀪" : "󰂚"
                        font.family: FluidTokens.iconFamily; font.pixelSize: 10 // scale: Theme.fontSizeLabel
                        color: entry.critical ? Design.inkOn(Design.danger) : FluidTokens.mark
                    }
                }
                Text {
                    Layout.maximumWidth: 150 // scale: upstream summary width
                    text: entry.modelData.summary ?? ""
                    elide: Text.ElideRight
                    font.family: FluidTokens.sans; font.pixelSize: 11; font.weight: Font.DemiBold // scale: Theme.fontSizeSmall
                    color: FluidTokens.widgetText
                }
                Text {
                    Layout.fillWidth: true
                    text: entry.modelData.body ?? ""
                    textFormat: Text.StyledText
                    elide: Text.ElideRight; maximumLineCount: 1
                    font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
                    color: FluidTokens.widgetMuted
                }
                // The application, or the way to drop the entry while the pointer is on it.
                Text {
                    Layout.maximumWidth: 80 // scale: upstream app width
                    visible: !hover.hovered
                    text: entry.modelData.appName ?? ""
                    elide: Text.ElideRight
                    font.family: FluidTokens.sans; font.pixelSize: 10 // scale: Theme.fontSizeLabel
                    color: FluidTokens.widgetMuted
                }
                Text {
                    visible: hover.hovered
                    text: "󰅖"
                    font.family: FluidTokens.iconFamily; font.pixelSize: 11 // scale: Theme.fontSizeSmall
                    color: drop.containsMouse ? FluidTokens.mark : FluidTokens.widgetMuted
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Remove")
                    MouseArea {
                        id: drop
                        anchors.fill: parent; anchors.margins: -5 // scale: upstream hit slop
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.notifications.dismiss(String(entry.modelData.id))
                    }
                }
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: Detail.cardRow
        spacing: 8 // scale: upstream button gap
        Item { Layout.fillWidth: true }
        PillButton {
            objectName: "notificationsDnd"
            implicitHeight: Detail.cardRow
            text: qsTr("Do Not Disturb")
            active: card.notifications.dnd
            onClicked: card.notifications.setDnd(!card.notifications.dnd)
        }
        PillButton {
            objectName: "notificationsClear"
            implicitHeight: Detail.cardRow
            text: qsTr("Clear")
            enabled: card.kept > 0
            onClicked: Detail.dismissAll(card.notifications)
        }
    }
}
