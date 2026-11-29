pragma ComponentBehavior: Bound
import QtQuick
import QtQuick as Quick
import QtQuick.Controls
import qs.view.ui
import qs.view.cues
import qs.view.rooms
import qs.view.shell
import qs.view.fluid

Item {
    id: room
    required property bool mediaPlaying
    required property bool applicationInhibited
    required property bool stayAwake
    required property bool reducedMotion
    // Seconds of inactivity and the host's next action index. Negative means unavailable.
    required property real elapsedSeconds
    required property int nextStage
    signal stayAwakeRequested(bool enabled)
    // Z38's stages in seconds of inactivity, [dim, lock, screen off, suspend], from the host; 0 is a stage that is off.
    property var schedule: [150, 300, 450, 600]

    implicitWidth: fluid ? 756 : 802
    implicitHeight: inhibitors.y + inhibitors.implicitHeight + 12
    readonly property bool compact: width < 660
    readonly property bool fluid: Design.fluid
    readonly property bool paused: stayAwake || mediaPlaying || applicationInhibited
    // The hold and its release (Astra's, approved 24 Nov): 400 ms Angular, 510 ms Fluid; reduced motion settles.
    property real holdProgress: holdCue.value  // a fixture may set it (tools/idle-settings-study)
    Cue {
        id: holdCue
        name: "idle.hold"
        on: room.paused
        scope: room
        enter: room.reducedMotion ? 0 : room.fluid ? 510 : 400 // scale: Astra's approved hold, one per form
        easing: Easing.InOutCubic // scale: Astra's approved hold curve
    }
    readonly property string status: stayAwake ? "Held by Stay awake" : mediaPlaying ? "Held by media playback" : applicationInhibited ? "Held by application" : hasReading ? "Counting down" : "Awaiting idle time"
    readonly property var steps: [
        {
            label: "Dim display",
            caption: "Until display dims",
            deadline: room.schedule[0] ?? 0
        },
        {
            label: "Lock",
            caption: "Until lock",
            deadline: room.schedule[1] ?? 0
        },
        {
            label: "Screen off",
            caption: "Until screen turns off",
            deadline: room.schedule[2] ?? 0
        },
        {
            label: "Suspend",
            caption: "Until suspend",
            deadline: room.schedule[3] ?? 0
        }
    ]
    readonly property bool hasStage: nextStage >= 0 && nextStage < steps.length
    readonly property bool hasReading: hasStage && elapsedSeconds >= 0 && Number.isFinite(elapsedSeconds)
    readonly property int intervalStart: hasStage ? Math.max(0, ...steps.slice(0, nextStage).map(step => step.deadline)) : 0
    readonly property int deadline: hasStage ? steps[nextStage].deadline : 0
    readonly property real intervalSeconds: hasReading ? Math.max(0, Math.min(deadline - intervalStart, elapsedSeconds - intervalStart)) : 0
    readonly property int seconds: hasReading ? Math.max(0, Math.ceil(deadline - elapsedSeconds)) : 0
    readonly property string timeText: hasReading ? stamp(seconds) : "—"
    function stamp(seconds: int): string {
        return Math.floor(seconds / 60).toString().padStart(2, "0") + ":" + (seconds % 60).toString().padStart(2, "0");
    }
    component Type: Text {
        color: Design.ink
        font.family: room.fluid ? FluidTokens.sans : Design.sans
        font.pixelSize: Design.body
        textFormat: Text.PlainText
    }
    component Legend: Text {
        color: Design.muted
        font.family: room.fluid ? FluidTokens.sans : Design.mono
        font.pixelSize: room.fluid ? Design.body : Design.caption
        font.capitalization: room.fluid ? Font.MixedCase : Font.AllUppercase
        font.letterSpacing: room.fluid ? 0 : 1.1
    }
    Type {
        text: room.fluid ? "Idle" : "IDLE"
        font.pixelSize: Design.headline
        font.weight: room.fluid ? Font.DemiBold : Font.Black
    }
    Legend {
        anchors.right: parent.right
        y: 19
        text: "Lock before sleep"
    }
    SettingsRule {
        y: 57
        width: parent.width
        height: room.fluid ? 1 : 5
    }
    Item {
        id: field
        y: 76
        width: parent.width
        height: room.compact ? (room.fluid ? 355 : 470) : 320
        clip: true
        Loader {
            anchors.fill: parent
            sourceComponent: room.fluid ? sky : contours
        }
        Component {
            id: sky
            IdleSky {
                hold: room.holdProgress
                elapsed: room.intervalSeconds
            }
        }
        Component {
            id: contours
            Item {
                Rectangle {
                    anchors.fill: parent
                    color: Design.surface
                }
                TemporalContours {
                    anchors.fill: parent
                    sources: room.hasReading ? [
                        {
                            x: 0.39,
                            y: 0.64,
                            seconds: room.seconds,
                            deadline: true,
                            running: !room.paused
                        },
                        {
                            x: 0.86,
                            y: 0.20,
                            seconds: room.seconds + 150,
                            deadline: true,
                            running: !room.paused
                        }
                    ].slice(0, room.steps.length - room.nextStage) : []
                    remainingFraction: Math.max(0.01, room.seconds / 150)
                    opacity: 0.8 - room.holdProgress * 0.24
                }
            }
        }
        Item {
            x: room.fluid ? 24 : 20
            y: room.fluid ? 21 : room.compact ? 12 : 41
            width: room.fluid ? parent.width * 0.44 : room.compact ? parent.width - 40 : parent.width * 0.48
            height: 202
            Plane {
                anchors.fill: parent
                visible: !room.fluid
                role: "paper"
                slant: 2
                backing: true
            }
            Plane {
                visible: !room.fluid
                y: 5
                width: parent.width - 24
                height: 33
                slant: 2
                role: "signal"
            }
            Legend {
                x: room.fluid ? 0 : 12
                y: room.fluid ? 5 : 12
                text: !room.hasStage ? "Idle sequence" : room.fluid ? room.steps[room.nextStage].caption : room.steps[room.nextStage].label + "   /   remaining"
                color: room.fluid ? Design.muted : Design.background
            }
            Type {
                x: room.fluid ? 0 : 8
                y: room.fluid ? 18 : 30
                text: room.timeText
                font.pixelSize: room.compact && room.fluid ? Design.display : Design.display + Design.figure
                font.weight: room.fluid ? Font.Light : Font.Black
                font.italic: !room.fluid
                font.features: ({
                        "tnum": 1
                    })
                font.letterSpacing: -3
            }
            Item {
                visible: !room.fluid
                x: 13
                y: 188
                width: parent.width - 66
                height: 8
                Repeater {
                    model: 31
                    Rectangle {
                        required property int index
                        x: index * (parent.width - 2) / 30
                        height: index % 5 === 0 ? 8 : 4
                        width: 1
                        color: index * 5 <= room.intervalSeconds ? Design.accent : Design.line
                    }
                }
                Rectangle {
                    x: Math.min(1, room.intervalSeconds / 150) * (parent.width - 2)
                    width: room.paused ? 5 : 2
                    height: parent.height
                    color: Design.ink
                }
            }
            Legend {
                x: room.fluid ? 0 : 13
                y: 156
                color: Design.accent
                text: room.status
            }
        }
        Repeater {
            model: room.steps
            Item {
                id: stage
                required property int index
                required property var modelData
                readonly property bool current: index === room.nextStage
                readonly property real fraction: (index + 0.5) / 4
                readonly property real wave: Math.max(0, Math.min(1, room.holdProgress * 1.72 - index * .24))
                x: room.fluid ? parent.width * fraction - width / 2 : (room.compact ? 18 : parent.width * 0.565) + (3 - index) * 7 * (1 - wave)
                y: room.fluid ? field.height * (0.665 + (fraction - .58) * (fraction - .58) * .43) + 7 * room.holdProgress : room.compact ? 216 + index * 60 : 18 + index * 71
                width: room.fluid ? parent.width * .244 : room.compact ? parent.width - 58 : parent.width * .38
                height: room.fluid ? 77 : 55
                Plane {
                    id: blade
                    visible: !room.fluid
                    anchors.fill: parent
                    slant: 3
                    role: stage.current ? "signal" : "paper"
                    backing: true
                }
                Rectangle {
                    visible: !room.fluid
                    y: parent.height
                    x: 2
                    width: parent.width - 16
                    height: 1
                    color: Design.accent
                }
                Rectangle {
                    visible: room.fluid
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: -5
                    width: stage.current ? 12 : 8
                    height: width
                    radius: width / 2
                    border.color: Design.accent
                    color: stage.current && !room.paused ? Design.accent : Design.background
                }
                Type {
                    x: room.fluid ? 0 : 20
                    y: room.fluid ? 9 : 13
                    width: room.fluid ? parent.width : parent.width * .55
                    text: stage.modelData.label
                    font.pixelSize: room.fluid ? (room.width < 390 ? Design.caption : Design.body) : Design.readout // scale: the page's narrow width (390 px), not a size
                    horizontalAlignment: room.fluid ? Text.AlignHCenter : Text.AlignLeft
                    color: room.fluid ? Design.ink : blade.textColor
                }
                Type {
                    anchors.right: parent.right
                    anchors.rightMargin: room.fluid ? 0 : 20
                    width: room.fluid ? parent.width : implicitWidth
                    y: room.fluid ? 32 : 14
                    text: stage.modelData.deadline > 0 ? room.stamp(stage.modelData.deadline) : "OFF"
                    font.weight: Font.DemiBold
                    font.pixelSize: Design.readout
                    horizontalAlignment: room.fluid ? Text.AlignHCenter : Text.AlignRight
                    color: room.fluid ? Design.accent : blade.textColor
                }
            }
        }
    }
    SettingsRule {
        y: field.y + field.height + 10
        width: parent.width
        height: room.fluid ? 1 : 4
    }
    Legend {
        y: field.y + field.height + 23
        text: "Idle inhibitors"
    }
    Quick.Grid {
        id: inhibitors
        y: field.y + field.height + 52
        width: parent.width
        columns: room.width < 390 ? 2 : 3
        rowSpacing: 12
        Repeater {
            model: [["Media playback", room.mediaPlaying ? "Playing" : "Inactive"], ["Applications", room.applicationInhibited ? "Hold active" : "No holds"]]
            Column {
                required property var modelData
                width: room.width * (inhibitors.columns === 2 ? 0.50 : 0.34)
                spacing: 4
                Legend {
                    text: parent.modelData[0]
                }
                Type {
                    text: parent.modelData[1]
                    font.pixelSize: Design.readout
                    color: (text === "Playing" || text === "Hold active") ? Design.accent : Design.ink
                }
            }
        }
        Column {
            spacing: 6
            Legend {
                text: "Stay awake"
            }
            AbstractButton {
                id: toggle
                objectName: "idleStayAwake"
                width: 92
                height: 32
                onClicked: room.stayAwakeRequested(!room.stayAwake)
                Accessible.name: "Stay awake"
                Accessible.role: Accessible.CheckBox
                Accessible.checked: room.stayAwake
                background: Rectangle {
                    color: room.stayAwake ? Design.accent : Design.hover
                    radius: room.fluid ? 16 : 0
                    border.color: toggle.visualFocus ? Design.ink : Design.line
                }
                contentItem: Type {
                    text: room.stayAwake ? "On" : "Off"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: room.stayAwake ? Design.background : Design.ink
                }
            }
        }
    }
}
