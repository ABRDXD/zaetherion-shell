pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.fluid

Item {
    id: schedule
    required property real held
    readonly property bool fluid: Design.fluid
    readonly property var times: ["02:30", "05:00", "07:30", "10:00"]
    readonly property var actions: ["Dim display", "Lock", "Screen off", "Suspend"]
    readonly property int number: Design.figure + Design.baseline * 2
    readonly property real pitch: width / 4
    function retract(index: int): real {
        const t = Math.max(0, Math.min(1, held * 1.72 - index * 0.24))
        return t * t * (3 - 2 * t)
    }
    function orbit(x: real): real {
        const d = (x - width * 0.53) / (width * 0.46)
        return 76 + 76 * d*d + 42*held + 12*Math.sin(Math.PI*held)*Math.sin(5*x/width)
    }
    Canvas {
        id: geometry
        anchors.fill: parent
        readonly property var paintInputs: [Design.fluid, Design.background, Design.surface, Design.line,
            Design.ink, Design.selected, Design.accent, schedule.held, width, height]
        onPaintInputsChanged: requestPaint()
        onPaint: {
            const c = getContext("2d")
            c.reset()
            const w = width, h = height, p = schedule.pitch, t = schedule.held
            const accent = Design.accent
            const base = Design.background
            function stroke(x1,y1,x2,y2,col) {
                c.strokeStyle = col; c.beginPath(); c.moveTo(x1,y1); c.lineTo(x2,y2); c.stroke()
            }
            function plate(x,y,w,h,color) {
                const cut = -Design.shear*h
                c.fillStyle = color; c.beginPath(); c.moveTo(x+cut,y); c.lineTo(x+w,y)
                c.lineTo(x+w-cut,y+h); c.lineTo(x,y+h); c.closePath(); c.fill()
            }
            if (!schedule.fluid) {
                // One 78-degree die per deadline. The teeth mesh in the hold position.
                for (let i=0;i<4;i++) {
                    const r=schedule.retract(i), x=i*p, y=18+i*18+(3-i)*18*r
                    const ink=i===0 ? Design.selected : Qt.tint(base,Qt.alpha(accent,0.14+i*0.045))
                    plate(x,y,p,131,ink)
                    plate(x+17,y+135,p-34,4,Qt.alpha(accent,0.92-i*0.14))
                    for(let j=0;j<15;j++) {
                        const k=x+24+j*(p-55)/14
                        stroke(k,y+112,k+1,y+(j%5===0?120:116),i===0?base:Design.line)
                    }
                }
                const lineY=238
                stroke(0,lineY,w,lineY,Design.line)
                for(let i=0;i<4;i++){
                    const x=(i+0.5)*p, r=schedule.retract(i)
                    stroke(x,lineY,x,lineY-8-10*r,accent)
                }
                plate(0,lineY-3,w*(1-t),4,accent)
                if(t>0) {
                    const latch=w*(1-t)
                    plate(latch-2,lineY-12,16,20,Design.selected)
                }
            } else {
                // The four stops sit on the same limb. A held timer draws the
                // light back along it and settles the contour below the stops.
                const glow = c.createLinearGradient(0,56,0,h)
                glow.addColorStop(0,Qt.tint(base,Qt.alpha(accent,0.30)))
                glow.addColorStop(1,base)
                function arc(offset, end) {
                    c.moveTo(0,schedule.orbit(0)+offset)
                    for(let x=3;x<end;x+=3) c.lineTo(x,schedule.orbit(x)+offset)
                    c.lineTo(end,schedule.orbit(end)+offset)
                }
                c.beginPath(); arc(0,w); c.lineTo(w,h); c.lineTo(0,h); c.closePath(); c.fillStyle=glow; c.fill()
                for (const off of [0,8,21,41]) {
                    c.beginPath(); arc(off,w); c.lineWidth=1
                    c.strokeStyle=Qt.alpha(accent,off===0?0.72:0.21); c.stroke()
                }
                const front=w*(1-t)
                c.beginPath(); arc(0,front); c.lineWidth=2; c.strokeStyle=accent; c.stroke()
                for(let i=0;i<4;i++) {
                    const x=(i+0.5)*p, y=schedule.orbit(x)
                    c.fillStyle=base; c.beginPath(); c.arc(x,y,i===0?9:5,0,Math.PI*2); c.fill()
                    c.strokeStyle=accent; c.lineWidth=1.5; c.stroke()
                    if(x<=front){ c.fillStyle=accent; c.beginPath(); c.arc(x,y,i===0?5:2.3,0,Math.PI*2); c.fill() }
                }
            }
        }
    }
    Repeater {
        model: 4
        Item {
            required property int index
            readonly property real toothY: 18+index*18+(3-index)*18*schedule.retract(index)
            x: index*schedule.pitch
            width: schedule.pitch; height: parent.height
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                y: schedule.fluid ? schedule.orbit(parent.x+width/2)-64 : parent.toothY+12
                text: schedule.times[parent.index]
                color: schedule.fluid ? Design.ink : parent.index===0 ? Design.background : Design.ink
                font.family: schedule.fluid ? FluidTokens.sans : Design.sans
                font.pixelSize: schedule.number
                font.weight: schedule.fluid ? Font.Light : Font.Black
                font.italic: !schedule.fluid
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                y: schedule.fluid ? schedule.orbit(parent.x+width/2)+15 : parent.toothY+75
                text: schedule.actions[parent.index]
                color: !schedule.fluid && parent.index===0 ? Design.background : Design.ink
                font.family: schedule.fluid ? FluidTokens.sans : Design.sans
                font.pixelSize: Design.body; font.weight: Font.DemiBold
            }
        }
    }
}
