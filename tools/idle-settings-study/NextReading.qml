pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.fluid

// One visible interval of the idle sequence. The host supplies its clock.
Item {
    id: reading
    required property real elapsed
    required property int deadline
    required property string nextAction
    required property string holdReason
    readonly property bool held: holdReason.length > 0
    readonly property bool fluid: Design.fluid
    function timestamp(seconds: int): string {
        return Math.floor(seconds / 60).toString().padStart(2, "0") + ":" + (seconds % 60).toString().padStart(2, "0")
    }

    Text {
        id: counter
        width: 170
        anchors.verticalCenter: parent.verticalCenter
        text: reading.timestamp(Math.max(0, Math.ceil(reading.deadline - reading.elapsed)))
        color: Design.accent
        font.family: reading.fluid ? FluidTokens.sans : Design.sans
        font.weight: reading.fluid ? Font.Light : Font.Black
        font.italic: !reading.fluid
        font.pixelSize: Design.display
        font.features: ({ "tnum": 1 })
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: Design.headline
    }
    Column {
        x: counter.width + 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3
        Text {
            text: reading.nextAction
            font.family: reading.fluid ? FluidTokens.sans : Design.sans
            font.weight: Font.DemiBold; font.pixelSize: Design.readout
            color: Design.ink
        }
        Text {
            text: reading.held ? reading.holdReason : "Time remaining"
            font.family: reading.fluid ? FluidTokens.sans : Design.sans
            font.pixelSize: Design.body; color: Design.muted
        }
    }

    // A moving scale of elapsed seconds under a fixed index. The next deadline
    // approaches from the right and keeps its place when the host clock stops.
    Canvas {
        id: scale
        anchors.right: parent.right
        width: parent.width * 0.44
        height: 90
        anchors.verticalCenter: parent.verticalCenter
        readonly property var inputs: [reading.elapsed, reading.deadline, reading.held,
            reading.fluid, Design.accent, Design.line, Design.ink, Design.muted, width]
        onInputsChanged: requestPaint()
        onPaint: {
            const c = getContext("2d")
            c.reset()
            const origin = width * 0.43, stride = width / 22
            function baseline(x) {
                const d = (x-origin)/width
                return reading.fluid ? 36 + 54*d*d : 40
            }
            const first = Math.max(0,Math.floor(reading.elapsed-origin/stride))
            const last = Math.min(reading.deadline,Math.ceil(reading.elapsed+(width-origin)/stride))
            c.lineWidth = 1
            for (let t=first; t<=last; t++) {
                const x = origin + (t-reading.elapsed)*stride
                const y = baseline(x), major = t%5===0, end = t===reading.deadline
                c.strokeStyle = end ? Design.accent : major ? Design.ink : Design.muted
                c.beginPath(); c.moveTo(x,y); c.lineTo(x,y+(major ? 12 : 6)); c.stroke()
                if (end) {
                    c.fillStyle=Design.accent; c.beginPath()
                    c.moveTo(x,y); c.lineTo(x,y-16); c.lineTo(x+12,y-16); c.lineTo(x+8,y-8); c.lineTo(x,y-8); c.fill()
                }
                if (major && x>21 && x<width-21) {
                    c.fillStyle=end ? Design.accent : Design.muted
                    c.font=Design.caption+"px monospace"; c.textAlign="center"
                    c.fillText(reading.timestamp(t),x,y+30)
                }
            }
            const y = baseline(origin)
            c.fillStyle=Design.accent
            if (reading.held) {
                c.fillRect(origin-5,y-22,3,15); c.fillRect(origin+2,y-22,3,15)
            } else if (reading.fluid) {
                c.beginPath(); c.arc(origin,y-10,5,0,2*Math.PI); c.fill()
            } else {
                c.beginPath(); c.moveTo(origin-4,y-19); c.lineTo(origin+7,y-19)
                c.lineTo(origin,y-5); c.closePath(); c.fill()
            }
        }
    }
}
