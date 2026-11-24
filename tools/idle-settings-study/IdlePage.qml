pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.fluid

Item {
    id: page
    required property string reason
    required property bool stayAwake
    property real sample: -1
    signal toggleRequested()
    readonly property bool inhibited: stayAwake || reason==="media" || reason==="app"
    property real hold: inhibited ? 1 : 0
    required property bool reduced
    Behavior on hold {
        enabled: !page.reduced && page.sample < 0
        NumberAnimation { duration: Design.fluid ? 510 : 400; easing.type: Easing.InOutCubic }
    }
    component Copy: Text {
        color: Design.ink
        font.family: Design.fluid ? FluidTokens.sans : Design.sans
        font.pixelSize: Design.body
    }
    Copy {
        y: 8; text: "Idle"; font.pixelSize: Design.headline; font.weight: Font.DemiBold
    }
    Copy {
        y: 78; text: "After inactivity"; font.pixelSize: Design.readout; color: Design.muted
    }
    Schedule {
        y: 118; width: parent.width; height: 250
        held: page.sample >= 0 ? page.sample : page.hold
    }
    Rectangle { y: 378; width: parent.width; height: 1; color: Design.line }
    Copy {
        y: 397; text: page.stayAwake ? "Paused by Stay awake" : page.reason==="media" ? "Paused by media playback"
                       : page.reason==="app" ? "Paused by an application" : "Idle timer active"
        font.pixelSize: Design.readout; font.weight: Font.DemiBold
        color: page.inhibited ? Design.accent : Design.ink
    }
    Copy {
        y: 437; color: Design.muted
        text: page.stayAwake ? "Turn off Stay awake to release this hold." : page.reason==="media" ? "The timer resumes when playback stops."
            : page.reason==="app" ? "The timer resumes when the application releases its hold." : "The screen locks before sleep."
    }
    Rectangle { y: 485; width: parent.width; height: 1; color: Design.line }
    Copy { y: 509; text: "Stay awake"; font.weight: Font.DemiBold }
    Rectangle {
        anchors.right: parent.right; y: 498; width: 84; height: 40
        radius: Design.fluid ? 20 : 0; border.color: page.stayAwake ? Design.accent : Design.line
        color: page.stayAwake ? Design.accent : "transparent"
        Copy { anchors.centerIn: parent; text: page.stayAwake ? "On" : "Off"; color: page.stayAwake ? Design.background : Design.ink }
        MouseArea { anchors.fill: parent; onClicked: page.toggleRequested() }
    }
}
