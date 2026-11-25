import QtQuick
import QtQuick.Controls
import qs.view.cues

ComboBox {
    id: root
    implicitHeight: 38
    implicitWidth: 120
    // The catalogue's forced state (Design.stateOf); empty in use.
    property string previewState: ""
    font.family: Design.mono
    font.features: ({ "tnum": 1 })
    font.pixelSize: Design.control
    font.italic: false
    font.styleName: "Regular"
    Accessible.name: displayText
    onActivated: Feedback.play("ui.switch")
    contentItem: FText {
        text: root.displayText
        verticalAlignment: Text.AlignVCenter
        leftPadding: 10
        rightPadding: 25
        color: wipe.ink
    }
    background: Item {
        FFrame {
            anchors.fill: parent
            fillColor: Design.surface
            lineColor: Design.focused(root) ? Design.focusColor : Design.line
        }
        Wipe {
            id: wipe
            anchors.fill: parent
            scope: root
            // The state rule's reach; an open list keeps it wiped.
            progress: Math.max(root.popup.visible ? 1 : 0, Design.reachOf(root))
            ruled: root.popup.visible
        }
    }
    indicator: FText {
        x: root.width - 20
        anchors.verticalCenter: parent.verticalCenter
        text: "⌄"
        font.pixelSize: Design.readout
        color: wipe.inverted ? wipe.ink : Design.muted
    }
    // The chosen row is inverted, with the pointer at its left.
    delegate: ItemDelegate {
        id: row
        width: root.width
        required property var modelData
        required property int index
        text: String(modelData)
        font: root.font
        contentItem: FText {
            text: row.text
            verticalAlignment: Text.AlignVCenter
            leftPadding: 18
            color: row.highlighted ? (Design.onInk ?? Design.background) : Design.ink
        }
        highlighted: root.highlightedIndex === index
        background: Rectangle {
            color: row.highlighted ? Design.ink : Design.surface
            radius: Design.radiusSmall
            Pointer {
                visible: row.highlighted
                x: 5
                anchors.verticalCenter: parent.verticalCenter
                width: 7
                height: 10
                color: Design.onInk ?? Design.background
            }
        }
    }
    popup: Popup {
        y: root.height
        width: root.width
        padding: 1
        // The list opens as the shared appear part does: up from 6 px on the navigate beat, and leaves quicker
        // on the opposite curve (it popped). Reduced motion: the scaled durations are 0.
        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Motion.navigate; easing.type: Motion.roles.navigate.easing }
            NumberAnimation { property: "y"; from: root.height - Motion.roles.navigate.travel; to: root.height; duration: Motion.navigate; easing.type: Motion.roles.navigate.easing }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Motion.feedback; easing.type: Motion.cutOut }
        }
        background: Rectangle {
            color: Design.surface
            border.color: Design.line
            radius: Design.radiusControl
        }
        contentItem: ListView {
            implicitHeight: Math.min(180, contentHeight)
            model: root.popup.visible ? root.delegateModel : null
            clip: true
            currentIndex: root.highlightedIndex
            ScrollIndicator.vertical: ScrollIndicator {}
        }
    }
}
