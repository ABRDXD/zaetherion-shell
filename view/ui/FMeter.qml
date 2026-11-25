import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: root
    property string label: ""
    property string symbol: ""
    property real value: 0
    property bool muted: false
    signal moved(real value)
    signal iconClicked
    spacing: 8
    // D9: disabled fades the whole meter, as SettingsAction and the chips do (the icon alone dimmed before).
    opacity: enabled ? 1 : 0.45
    RowLayout {
        Layout.fillWidth: true
        FButton {
            symbol: root.symbol
            hint: root.label
            implicitHeight: 28
            implicitWidth: 30
            selected: root.muted
            opacity: 1   // the meter's own fade covers it; FButton's would compound
            onClicked: root.iconClicked()
        }
        FText {
            text: root.label
            Layout.fillWidth: true
            font.pixelSize: Design.body
            color: root.muted ? Design.faint : Design.muted
        }
        // The level rolls when it changes from elsewhere (Z232: percentages roll), and follows at once while
        // the slider is dragged. Set as FText's technical voice sets it.
        RollingDigits {
            objectName: "meterLevel"
            text: Math.round(slider.value) + "%"
            instant: slider.pressed
            font.family: Design.mono
            font.pixelSize: Design.caption
            font.letterSpacing: 0.7
            font.capitalization: Font.AllUppercase
            font.features: ({ "tnum": 1 })
            color: root.muted ? Design.faint : Design.ink
        }
    }
    Slider {
        id: slider
        Layout.fillWidth: true
        implicitHeight: 24
        leftPadding: 0
        rightPadding: 0
        Accessible.name: root.label
        from: 0
        to: 100
        value: root.value
        onMoved: root.moved(value)
        background: Rectangle {
            x: slider.leftPadding
            y: slider.topPadding + slider.availableHeight / 2 - 3
            width: slider.availableWidth
            height: 6
            radius: 1
            color: Design.line
            Rectangle {
                width: parent.width * slider.visualPosition
                height: 6
                radius: 1
                color: root.muted ? Design.faint : Design.ink
            }
        }
        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + (slider.availableHeight - height) / 2
            width: 18
            height: 18
            radius: 1
            // D9: muted, the handle goes quiet with the fill, so the meter reads as silenced at a glance.
            color: root.muted ? Design.faint : Design.ink
        }
    }
}
