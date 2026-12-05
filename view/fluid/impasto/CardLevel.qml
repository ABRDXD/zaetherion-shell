// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C A R D   L E V E L
// │   a level that can be set on a card · a volume
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: FluidTokens roles, Tween (components/CardLevel.qml).

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

// A level that can be set — a volume — drawn as a limit is (CardLimit), with a knob: the two read as one family on a
// card. The name is a glyph or an application's picture and a word; a click on it is `markClicked`, which mutes.
RowLayout {
    id: root
    property string glyph: ""
    property string picture: ""
    property string name: ""
    property int value: 0
    // The top of the scale.
    property int to: 100
    property bool dimmed: false
    property bool available: true
    signal moved(int value)
    signal markClicked()
    Layout.fillWidth: true
    Layout.preferredHeight: Detail.cardRow
    spacing: 10 // scale: upstream row gap
    Item {
        Layout.preferredWidth: Detail.cardLabel
        Layout.fillHeight: true
        opacity: root.dimmed ? 0.5 : 1 // scale: upstream muted dim
        Row {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            spacing: 7 // scale: upstream mark gap
            Image {
                id: picture
                width: 16; height: 16 // scale: upstream picture
                anchors.verticalCenter: parent.verticalCenter
                visible: root.picture !== "" && status === Image.Ready
                source: root.picture
                sourceSize: Qt.size(32, 32) // scale: twice the picture
                asynchronous: true
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: !picture.visible && root.glyph !== ""
                text: root.glyph
                font.family: FluidTokens.iconFamily; font.pixelSize: 13 // scale: Theme.fontSizeRegular
                color: FluidTokens.widgetText
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - x
                text: root.name
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
                color: FluidTokens.widgetText
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Mute %1").arg(root.name)
            onClicked: root.markClicked()
        }
    }
    Slider {
        id: slider
        objectName: "cardLevelSlider"
        Layout.fillWidth: true
        Layout.fillHeight: true
        enabled: root.available
        from: 0; to: root.to; stepSize: 1
        value: root.value
        Accessible.name: root.name
        onMoved: root.moved(Math.round(slider.value))
        background: Item {
            Rectangle {
                y: (slider.height - height) / 2
                width: slider.width; height: 6; radius: 3 // scale: upstream track
                color: Design.hover
                Rectangle {
                    width: slider.handle.x + slider.handle.width / 2
                    height: parent.height; radius: parent.radius
                    color: root.dimmed ? FluidTokens.widgetMuted : FluidTokens.mark
                }
            }
        }
        handle: Rectangle {
            x: slider.visualPosition * (slider.width - width)
            y: (slider.height - height) / 2
            width: 12; height: 12; radius: 6 // scale: upstream knob
            color: FluidTokens.widgetText
            scale: slider.pressed || slider.hovered ? 1.15 : 1 // scale: upstream knob grows
            Tween on scale { NumberAnimation { duration: Motion.impastoFast } }
        }
        WheelHandler {
            onWheel: event => root.moved(Math.max(0, Math.min(root.to, root.value + (event.angleDelta.y > 0 ? 5 : -5)))) // scale: 5 % a notch
        }
    }
    Text {
        Layout.preferredWidth: 36 // scale: upstream figure width
        horizontalAlignment: Text.AlignRight
        text: root.dimmed ? qsTr("off") : root.value + "%"
        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: Theme.fontSizeSmall
        font.features: { "tnum": 1 } // scale: tabular figures, as Theme.fontMono
        color: root.dimmed ? FluidTokens.widgetMuted : FluidTokens.widgetText
    }
}
