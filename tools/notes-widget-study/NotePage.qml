pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.fluid

Item {
    id: page
    required property var entry
    required property int ordinal
    required property int count
    readonly property color base: Design.islandFill
    readonly property color accent: Design.accent
    readonly property color ink: Design.ink
    readonly property color paper: Qt.tint(Design.ink,Qt.alpha(Design.accent,0.15))
    readonly property color writing: base
    readonly property bool filled: entry !== null

    Canvas {
        id: substrate
        anchors.fill:parent
        property var colors:[page.ink,page.base,page.accent,page.paper]
        onColorsChanged:requestPaint()
        onPaint: {
            const c=getContext("2d")
            c.reset()
            const w=width,h=height
            function rule(x,y,x2,y2,color,weight) {
                c.beginPath(); c.moveTo(x,y); c.lineTo(x2,y2)
                c.strokeStyle=color; c.lineWidth=weight; c.stroke()
            }
            // A leaf with a long convex fore edge, sewn at the left.
            c.beginPath(); c.moveTo(26,2); c.bezierCurveTo(107,-1,272,6,w-83,1)
            c.bezierCurveTo(w-32,-1,w-2,17,w-1,55); c.bezierCurveTo(w+3,114,w-9,176,w-48,h-21)
            c.bezierCurveTo(w-76,h+3,w-152,h-1,68,h-1); c.bezierCurveTo(13,h-1,2,h-15,2,h-43)
            c.lineTo(2,28);c.quadraticCurveTo(2,6,26,2); c.closePath();c.fillStyle=page.paper;c.fill()
            c.clip()
            const spine=c.createLinearGradient(0,0,52,0)
            spine.addColorStop(0,Qt.alpha(page.base,0.38)); spine.addColorStop(0.32,Qt.alpha(page.base,0.10))
            spine.addColorStop(0.72,Qt.alpha(page.base,0)); spine.addColorStop(1,Qt.alpha(page.base,0))
            c.fillStyle=spine;c.fillRect(0,0,52,h)
            for(let i=0;i<4;i++)
                rule(46,138+i*26,w-74,138+i*26,Qt.alpha(page.base,0.13),0.65)
            for(let i=0;i<16;i++) {
                const inset=i*3.3
                c.beginPath(); c.moveTo(w-136+inset,-9)
                c.bezierCurveTo(w+12+inset,13,w-95+inset,87,w+20+inset,110)
                c.strokeStyle=Qt.alpha(page.base,0.19+i*0.012);c.lineWidth=i%4===0?1.5:0.7;c.stroke()
            }
            for(let i=0;i<3;i++) {
                const cy=47+i*71
                c.beginPath(); c.arc(16,cy,2.4,0,Math.PI*2); c.fillStyle=page.base; c.fill()
                rule(0,cy+5,16,cy,page.base,1.6)
            }
        }
    }
    component Label: Text {
        textFormat:Text.PlainText; font.family:Design.mono; font.pixelSize:13 // scale: study fixture, frozen with its reference renders
        font.letterSpacing:1.1; color:page.writing
    }
    Label { x:46; y:21; text:"NOTES"; color:page.base }
    Text {
        x:44; y:46; width:342
        text:page.filled?page.entry.title:"No notes"
        textFormat:Text.PlainText; color:page.writing
        font.family:"DejaVu Serif"
        font.pixelSize:38; font.weight:Font.Normal // scale: study fixture, frozen with its reference renders
        font.letterSpacing:-1.8
        maximumLineCount:1; elide:Text.ElideRight
    }
    Text {
        x:46; y:109; width:322
        text:page.filled?page.entry.body:""
        textFormat:Text.PlainText; color:page.writing
        font.family:FluidTokens.sans; font.pixelSize:21 // scale: study fixture, frozen with its reference renders
        lineHeightMode:Text.FixedHeight; lineHeight:26
        wrapMode:Text.Wrap; maximumLineCount:4; elide:Text.ElideRight
    }
    Label {
        visible:page.filled; x:page.width-144; y:page.height-26
        text:page.ordinal+"  /  "+page.count
        color:page.base
    }
}
