// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   N O T I F I C A T I O N   L I S T
// │   the history block · newest first, clear, remove
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: NotificationsDomain items; Clear and remove dismiss through the host (bar/island/controls/NotificationList.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.view.contract
import qs.view.ui
import qs.view.fluid

Card {
    id: root
    required property NotificationsDomain notifications
    // The domain keeps newest last; the block shows newest first.
    readonly property var history: notifications.items.slice().reverse()
    function clear() { for (const item of root.notifications.items) root.notifications.dismiss(String(item.id)); }
    ColumnLayout {
        anchors.fill: parent
        spacing: 10 // scale: upstream NotificationList rhythm
        RowLayout {
            Layout.fillWidth: true
            spacing: 8 // scale: upstream heading gap
            Text {
                text: qsTr("Notifications")
                font.family: FluidTokens.sans; font.pixelSize: 14; font.weight: Font.DemiBold // scale: upstream fontSizeMedium
                color: FluidTokens.widgetText
            }
            Rectangle {
                visible: root.history.length > 0
                implicitWidth: Math.max(18, count.implicitWidth + 10); implicitHeight: 17 // scale: upstream count pill
                radius: height / 2
                color: Design.line
                Text {
                    id: count
                    objectName: "notificationCount"
                    anchors.centerIn: parent
                    text: root.history.length
                    font.family: FluidTokens.sans; font.pixelSize: 10; font.weight: Font.DemiBold // scale: upstream fontSizeLabel
                    color: FluidTokens.widgetMuted
                }
            }
            Item { Layout.fillWidth: true }
            Text {
                objectName: "notificationClear"
                visible: root.history.length > 0
                text: qsTr("Clear")
                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
                color: clearMouse.containsMouse ? Design.readable(Design.accent, Design.hover) : FluidTokens.widgetMuted
                Accessible.role: Accessible.Button
                Accessible.name: text
                MouseArea {
                    id: clearMouse
                    anchors.fill: parent; anchors.margins: -6 // scale: upstream hit slop
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.clear()
                }
            }
        }
        Text {
            Layout.fillWidth: true; Layout.fillHeight: true
            visible: root.history.length === 0
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: qsTr("Nothing new")
            font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
            color: FluidTokens.widgetMuted
        }
        ListView {
            Layout.fillWidth: true; Layout.fillHeight: true
            visible: root.history.length > 0
            clip: true
            spacing: 6 // scale: upstream row gap
            boundsBehavior: Flickable.StopAtBounds
            model: root.history
            delegate: Rectangle {
                id: entry
                required property var modelData
                readonly property bool critical: modelData.urgency === "critical"
                width: ListView.view.width
                height: 54 // scale: upstream row height
                radius: 8 // scale: upstream radiusSmall
                color: entryMouse.containsMouse ? Design.line : "transparent"
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 9; anchors.rightMargin: 6 // scale: upstream row insets
                    spacing: 9 // scale: upstream row gap
                    ClippingRectangle {
                        Layout.preferredWidth: 30; Layout.preferredHeight: 30 // scale: upstream row picture
                        Layout.alignment: Qt.AlignVCenter
                        radius: width * 0.28 // scale: upstream pictureCorner
                        color: entry.critical ? Design.danger : Design.line
                        Image {
                            id: image
                            anchors.fill: parent
                            source: entry.modelData.image ?? ""
                            visible: status === Image.Ready
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: !image.visible
                            text: entry.critical ? "󰀪" : "󰂚"
                            font.family: FluidTokens.iconFamily; font.pixelSize: FluidTokens.widgetBody
                            color: entry.critical ? Design.inkOn(Design.danger) : Design.readable(Design.accent, Design.line)
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 1
                        Text {
                            Layout.fillWidth: true
                            text: entry.modelData.summary ?? ""
                            elide: Text.ElideRight
                            font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption; font.weight: Font.DemiBold
                            color: FluidTokens.widgetText
                        }
                        Text {
                            Layout.fillWidth: true
                            visible: text !== ""
                            text: entry.modelData.body ?? ""
                            textFormat: Text.StyledText
                            elide: Text.ElideRight; maximumLineCount: 1
                            font.family: FluidTokens.sans; font.pixelSize: 10 // scale: upstream fontSizeLabel
                            color: FluidTokens.widgetMuted
                        }
                        Text {
                            Layout.fillWidth: true
                            text: entry.modelData.appName ?? ""
                            elide: Text.ElideRight
                            font.family: FluidTokens.sans; font.pixelSize: 9 // scale: upstream app line
                            color: FluidTokens.widgetMuted
                            opacity: 0.7 // scale: upstream app line dim
                        }
                    }
                    TransportKey {
                        Layout.alignment: Qt.AlignVCenter
                        visible: entryMouse.containsMouse || activeFocus
                        label: qsTr("Remove")
                        text: "󰅖"
                        onClicked: root.notifications.dismiss(String(entry.modelData.id))
                    }
                }
                MouseArea {
                    id: entryMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                }
            }
        }
    }
}
