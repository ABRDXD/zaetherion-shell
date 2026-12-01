// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   A P P E A R A N C E   C A R D                                          │
// │   the wallpaper and palette · opens appearance                           │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: the host's wallpaper (or the core's applied one), the palette's name from the
// core and its colours from Design; a click asks for ZÆTHERION's wallpaper settings (bar/island/controls/AppearanceCard.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.view.ui
import qs.view.cues
import qs.view.fluid

ClippingRectangle {
    id: root
    property string wallpaper: ""
    property string paletteName: ""
    signal requested()
    contentUnderBorder: true
    radius: 12 // scale: upstream radiusMedium
    color: Design.hover
    border.color: mouse.containsMouse ? Design.accent : Design.line
    border.width: 1
    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Appearance")
    Image {
        id: picture
        anchors.fill: parent
        source: root.wallpaper === "" ? "" : root.wallpaper.includes("://") ? root.wallpaper : "file://" + root.wallpaper
        visible: status === Image.Ready
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(560, 320) // scale: upstream decode size
        scale: mouse.containsMouse ? 1.04 : 1 // scale: upstream hover zoom
        Tween on scale { scope: root; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
    }
    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 52 // scale: upstream scrim height
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.45; color: Qt.alpha(Design.islandFill, 0.55) } // scale: upstream Theme.scrim
            GradientStop { position: 1.0; color: Design.islandFill }
        }
    }
    RowLayout {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 } // scale: upstream inset
        spacing: 10 // scale: upstream gap
        // ColorSwatch: the palette's main colours as small dots.
        Row {
            Layout.alignment: Qt.AlignVCenter
            spacing: -3 // scale: upstream ColorSwatch overlap
            Repeater {
                model: [Design.accent, Design.ink, Design.hover, Design.background]
                Rectangle {
                    required property color modelData
                    width: 11; height: 11; radius: 5.5 // scale: upstream swatchSize
                    color: modelData
                    border.color: Design.islandFill; border.width: 1
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: qsTr("Appearance")
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption; font.weight: Font.DemiBold
                color: FluidTokens.widgetText
            }
            Text {
                objectName: "appearancePalette"
                Layout.fillWidth: true
                visible: text !== ""
                text: root.paletteName
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 10 // scale: upstream fontSizeLabel
                color: FluidTokens.widgetText
                opacity: 0.7 // scale: upstream subtitle dim
            }
        }
        Text {
            Layout.alignment: Qt.AlignVCenter
            text: "󰅂"
            font.family: FluidTokens.iconFamily; font.pixelSize: 14 // scale: upstream chevron
            color: mouse.containsMouse ? Design.readable(Design.accent, Design.islandFill) : FluidTokens.widgetText
            opacity: mouse.containsMouse ? 1 : 0.7 // scale: upstream chevron dim
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.requested()
    }
}
