// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   N O T I F I C A T I O N   L A Y E R                                    │
// │   an arriving notification · picture, text and actions                   │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: reads the NotificationsDomain item; actions go out through `act` / `dismiss`
// for the island's queue to route (the old IslandSurface keeps timing and the Inbox). No app badge yet.

pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.view.ui
import qs.view.cues
import qs.view.fluid

// The island while a notification is shown, in one row as an incoming call is on a phone: the sender's picture,
// the title with the app and the time at its far end, up to two lines of body, and up to two short buttons at the
// end, the first in the accent. More or longer buttons share the width in a row underneath. There is no close
// button: a click is the default action, and a right click always closes it.
Item {
    id: root
    property var notification: null
    property bool critical: false
    signal act(string action)
    signal dismiss()
    readonly property bool hovered: hover.hovered
    // NotificationService's island metrics.
    readonly property int row: 54 // scale: upstream toastRow
    readonly property int picture: 48 // scale: upstream toastPicture
    readonly property int stacked: 40 // scale: upstream stackedRow
    readonly property int textGap: 12 // scale: upstream textGap
    readonly property var buttons: (notification?.actions ?? []).filter(a => a.id !== "default" && (a.label ?? "") !== "")
    // Labels short enough, together, to sit beside the text (inlineLetters).
    readonly property bool inline: buttons.length <= 2 && buttons.reduce((sum, a) => sum + a.label.length, 0) <= 20
    readonly property int contentHeight: row + (inline ? 0 : stacked)
    readonly property string mark: {
        const icon = notification?.icon ?? "";
        return icon === "" ? "" : icon.startsWith("/") || icon.includes("://") ? icon : Quickshell.iconPath(icon, true);
    }
    HoverHandler { id: hover }

    Item {
        id: line
        width: parent.width
        height: root.row
        // Under the row's controls, so the buttons keep their own clicks.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: event => { if (event.button === Qt.LeftButton) root.act("default"); else root.dismiss(); }
        }
        // The picture: the sender's, else the app's icon, else the bell. A critical one is ringed in the warning hue.
        ClippingRectangle {
            id: face
            width: root.picture; height: width
            anchors.verticalCenter: parent.verticalCenter
            radius: width / 2
            color: Design.hover
            border.color: Design.danger
            border.width: root.critical ? 2 : 0
            contentUnderBorder: true
            Image {
                id: photo
                anchors.fill: parent
                source: root.notification?.image ?? ""
                visible: status === Image.Ready
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize: Qt.size(96, 96) // scale: upstream decode size
            }
            Image {
                id: icon
                anchors.centerIn: parent
                width: parent.width * 0.62; height: width
                source: photo.visible ? "" : root.mark
                visible: !photo.visible && status === Image.Ready
                asynchronous: true
                sourceSize: Qt.size(64, 64) // scale: upstream decode size
            }
            Text {
                anchors.centerIn: parent
                visible: !photo.visible && !icon.visible
                text: root.critical ? "󰀪" : "󰂚"
                font.family: FluidTokens.iconFamily
                font.pixelSize: 17 // scale: upstream fallback glyph
                color: root.critical ? Design.danger : Design.accent
            }
        }
        Column {
            anchors.left: face.right
            anchors.leftMargin: root.textGap
            anchors.right: actions.visible ? actions.left : parent.right
            anchors.rightMargin: actions.visible ? root.textGap : 4 // scale: upstream end inset without buttons
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2 // scale: upstream title-to-body gap
            Item {
                width: parent.width
                height: title.implicitHeight
                Text {
                    id: title
                    objectName: "noticeTitle"
                    width: parent.width - (meta.visible ? meta.implicitWidth + 10 : 0)
                    text: root.notification?.summary ?? ""
                    elide: Text.ElideRight
                    font.family: FluidTokens.sans
                    font.pixelSize: 14 // scale: upstream fontSizeMedium
                    font.weight: Font.DemiBold
                    color: FluidTokens.widgetText
                }
                // Which app, and that it is now. Not beside buttons, which already fill the end of the row.
                Text {
                    id: meta
                    anchors.right: parent.right
                    anchors.baseline: title.baseline
                    visible: !actions.visible
                    text: [root.notification?.appName ?? "", qsTr("now")].filter(part => part !== "").join("  ·  ")
                    font.family: FluidTokens.sans
                    font.pixelSize: FluidTokens.widgetCaption
                    color: FluidTokens.widgetMuted
                }
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: root.notification?.body ?? ""
                // Senders send Pango markup, so it is rendered rather than shown as tags.
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                elide: Text.ElideRight
                maximumLineCount: 2
                font.family: FluidTokens.sans
                font.pixelSize: FluidTokens.widgetBody
                color: FluidTokens.widgetMuted
            }
        }
        Row {
            id: actions
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: root.inline && root.buttons.length > 0
            spacing: 8 // scale: upstream buttonGap
            Repeater {
                model: actions.visible ? root.buttons : []
                Rectangle {
                    id: button
                    required property var modelData
                    required property int index
                    readonly property bool first: index === 0
                    objectName: "noticeButton" + index
                    width: label.implicitWidth + 26; height: 42 // scale: upstream buttonPad, buttonHeight
                    radius: height / 2
                    color: first ? (press.containsMouse ? Qt.lighter(Design.accent, 1.15) : Design.accent)
                                 : (press.containsMouse ? Design.line : Design.hover)
                    Tween on color { scope: button; ColorAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoTintEasing } }
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.label
                    Text {
                        id: label
                        anchors.centerIn: parent
                        text: button.modelData.label
                        font.family: FluidTokens.sans
                        font.pixelSize: 12 // scale: upstream fontSizeSmall + 1
                        font.weight: Font.Medium
                        color: button.first ? Design.onAccent : FluidTokens.widgetText
                    }
                    MouseArea {
                        id: press
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.act(button.modelData.id)
                    }
                }
            }
        }
    }
    // More buttons: under the row, sharing the width, split by hairlines.
    Item {
        y: line.height
        width: parent.width
        height: root.stacked
        visible: !root.inline
        Rectangle { width: parent.width; height: 1; y: 6; color: Design.line }
        Row {
            y: 7
            width: parent.width
            height: parent.height - 7
            Repeater {
                model: root.inline ? [] : root.buttons
                Item {
                    id: cell
                    required property var modelData
                    required property int index
                    width: parent.width / root.buttons.length
                    height: parent.height
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.label
                    Rectangle {
                        visible: cell.index > 0
                        width: 1; height: parent.height - 12
                        anchors.verticalCenter: parent.verticalCenter
                        color: Design.line
                    }
                    Text {
                        anchors.centerIn: parent
                        width: parent.width - 12
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: cell.modelData.label
                        font.family: FluidTokens.sans
                        font.pixelSize: 12 // scale: upstream fontSizeSmall + 1
                        font.weight: Font.Medium
                        color: cell.index === 0 ? Design.readable(Design.accent, Design.islandFill)
                             : cellMouse.containsMouse ? FluidTokens.widgetText : FluidTokens.widgetMuted
                    }
                    MouseArea {
                        id: cellMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.act(cell.modelData.id)
                    }
                }
            }
        }
    }
}
