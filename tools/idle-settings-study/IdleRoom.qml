pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import qs.view.ui
import qs.view.rooms
import qs.view.shell
import qs.view.fluid

Item {
    id: room
    required property string reason
    required property bool stayAwake
    required property real elapsed
    required property real sample
    required property bool reduced
    signal toggleRequested()
    readonly property bool fluid: Design.fluid
    readonly property bool paused: stayAwake || reason === "media" || reason === "app"
    property real liveHold: paused ? 1 : 0
    Behavior on liveHold {
        enabled: !room.reduced && room.sample < 0
        NumberAnimation { duration: room.fluid ? 510 : 400; easing.type: Easing.InOutCubic }
    }
    readonly property real hold: sample >= 0 ? sample : liveHold
    readonly property string status: stayAwake ? "Held by Stay awake" : reason === "media" ? "Held by media playback" :
                                   reason === "app" ? "Held by application" : "Counting down"
    readonly property var steps: [["Dim display","02:30"],["Lock","05:00"],["Screen off","07:30"],["Suspend","10:00"]]
    readonly property int seconds: Math.max(0, Math.ceil(150-elapsed))
    readonly property string timeText: Math.floor(seconds/60).toString().padStart(2,"0")+":"+(seconds%60).toString().padStart(2,"0")
    component Type: Text {
        color: Design.ink
        font.family: room.fluid ? FluidTokens.sans : Design.sans
        font.pixelSize: Design.body
        textFormat: Text.PlainText
    }
    component Legend: Text {
        color: Design.muted; font.family: room.fluid ? FluidTokens.sans : Design.mono
        font.pixelSize: room.fluid ? Design.body : Design.caption
        font.capitalization: room.fluid ? Font.MixedCase : Font.AllUppercase
        font.letterSpacing: room.fluid ? 0 : 1.1
    }
    Type {
        text: room.fluid ? "Idle" : "IDLE"; font.pixelSize: Design.headline
        font.weight: room.fluid ? Font.DemiBold : Font.Black
    }
    Legend { anchors.right: parent.right; y: 19; text: "Lock before sleep" }
    SettingsRule { y: 57; width: parent.width; height: room.fluid ? 1 : 5 }
    Item {
        id: field
        y: 76; width: parent.width; height: 320; clip: true
        Loader {
            anchors.fill: parent
            sourceComponent: room.fluid ? sky : contours
        }
        Component { id: sky; IdleSky { hold: room.hold; elapsed: room.elapsed } }
        Component {
            id: contours
            Item {
                Rectangle { anchors.fill: parent; color: Design.surface }
                TemporalContours {
                    anchors.fill: parent
                    sources: [{x: 0.39,y:0.64,seconds:room.seconds,deadline:true,running:!room.paused},
                              {x:0.86,y:0.20,seconds:room.seconds+150,deadline:true,running:!room.paused}]
                    remainingFraction: Math.max(0.01,room.seconds/150)
                    opacity: 0.8-room.hold*0.24
                }
            }
        }
        Item {
            x: room.fluid ? 24 : 20; y: room.fluid ? 21 : 41
            width: room.fluid ? parent.width*0.44 : parent.width*0.48; height: 202
            Plane {
                anchors.fill: parent; visible: !room.fluid
                role: "paper"; slant: 2; backing: true
            }
            Plane {
                visible: !room.fluid
                y: 5; width: parent.width-24; height: 33; slant: 2; role: "signal"
            }
            Legend { x: room.fluid ? 0 : 12; y: room.fluid ? 5 : 12
                text: room.fluid ? "Until display dims" : "Dim display   /   remaining"
                color: room.fluid ? Design.muted : Design.background }
            Type {
                x: room.fluid ? 0 : 8; y: room.fluid ? 18 : 30
                text: room.timeText
                font.pixelSize: Design.display+Design.figure
                font.weight: room.fluid ? Font.Light : Font.Black
                font.italic: !room.fluid; font.features: ({"tnum":1})
                font.letterSpacing: -3
            }
            Item {
                visible: !room.fluid
                x: 13; y: 188; width: parent.width - 66; height: 8
                Repeater {
                    model: 31
                    Rectangle {
                        required property int index
                        x: index*(parent.width-2)/30
                        height: index%5===0 ? 8 : 4; width: 1
                        color: index*5<=room.elapsed ? Design.accent : Design.line
                    }
                }
                Rectangle {
                    x: Math.min(1, room.elapsed/150)*(parent.width-2)
                    width: room.paused ? 5 : 2; height: parent.height
                    color: Design.ink
                }
            }
            Legend { x: room.fluid ? 0 : 13; y: 156; color: Design.accent; text: room.status }
        }
        Repeater {
            model: room.steps
            Item {
                id: stage
                required property int index
                required property var modelData
                readonly property real fraction: (index+0.5)/4
                readonly property real wave: Math.max(0, Math.min(1,room.hold*1.72-index*.24))
                x: room.fluid ? parent.width*fraction-width/2 : parent.width*0.565 + (3-index)*7*(1-wave)
                y: room.fluid ? field.height*(0.665+(fraction-.58)*(fraction-.58)*.43)+7*room.hold : 18+index*71
                width: room.fluid ? parent.width*.244 : parent.width*.38
                height: room.fluid ? 77 : 55
                Plane { id: blade; visible: !room.fluid; anchors.fill: parent; slant: 3
                    role: stage.index===0 ? "signal" : "paper"; backing: true }
                Rectangle { visible: !room.fluid; y: parent.height; x: 2; width: parent.width-16; height: 1; color: Design.accent }
                Rectangle { visible: room.fluid; anchors.horizontalCenter: parent.horizontalCenter; y:-5
                    width: index===0?12:8; height: width; radius: width/2; border.color: Design.accent
                    color: stage.index===0 && !room.paused ? Design.accent : Design.background }
                Type { x: room.fluid ? 0 : 20; y: room.fluid ? 9 : 13
                    width: room.fluid ? parent.width : parent.width*.55
                    text: stage.modelData[0]; font.pixelSize: room.fluid ? Design.body : Design.readout
                    horizontalAlignment: room.fluid ? Text.AlignHCenter : Text.AlignLeft
                    color: room.fluid ? Design.ink : blade.textColor }
                Type { anchors.right: parent.right; anchors.rightMargin: room.fluid ? 0 : 20
                    width: room.fluid ? parent.width : implicitWidth; y: room.fluid ? 32 : 14
                    text: stage.modelData[1]; font.weight: Font.DemiBold; font.pixelSize: Design.readout
                    horizontalAlignment: room.fluid ? Text.AlignHCenter : Text.AlignRight
                    color: room.fluid ? Design.accent : blade.textColor }
            }
        }
    }
    SettingsRule { y: 406; width: parent.width; height: room.fluid ? 1 : 4 }
    Legend { y: 419; text: "Idle inhibitors" }
    Row {
        y: 448; width: parent.width
        Repeater {
            model: [["Media playback",room.reason==="media"?"Playing":"Inactive"],
                    ["Applications",room.reason==="app"?"Hold active":"No holds"]]
            Column {
                required property var modelData
                width: room.width*0.34; spacing: 4
                Legend { text: parent.modelData[0] }
                Type { text: parent.modelData[1]; font.pixelSize: Design.readout
                    color: (text==="Playing" || text==="Hold active") ? Design.accent : Design.ink }
            }
        }
        Column {
            spacing: 6
            Legend { text: "Stay awake" }
            AbstractButton {
                id: toggle
                width: 92; height: 32; onClicked: room.toggleRequested()
                Accessible.name: "Stay awake"; Accessible.role: Accessible.CheckBox; Accessible.checked: room.stayAwake
                background: Rectangle { color: room.stayAwake ? Design.accent : Design.hover; radius: room.fluid ? 16 : 0
                    border.color: toggle.visualFocus ? Design.ink : Design.line }
                contentItem: Type { text: room.stayAwake ? "On" : "Off"; horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter; color: room.stayAwake ? Design.background : Design.ink }
            }
        }
    }
}
