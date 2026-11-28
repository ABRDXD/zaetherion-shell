pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.fluid

Item {
    id: page
    required property var entry
    required property int ordinal
    required property int count
    required property bool fluid
    // Angular's folded tab takes the hit and transfers it to the ruled margin.
    property real strike: 0
    readonly property real tabThrow: strike < 0.32 ? -28*Math.sin(strike/0.32*Math.PI/2)
        : strike < 0.56 ? -28+33*(strike-0.32)/0.24
        : strike < 0.80 ? 5*(1-(strike-0.56)/0.24) : 0
    readonly property real impression: strike < 0.32 || strike >= 0.74 ? 0
        : Math.pow(1-(strike-0.32)/0.42,2)
    readonly property color base: Design.islandFill
    readonly property color accent: Design.accent
    readonly property color ink: Design.ink
    readonly property color paper: Qt.tint(Design.ink,Qt.alpha(Design.accent,0.15))
    readonly property color writing: fluid ? base : ink
    readonly property bool filled: entry !== null

    Canvas {
        id: substrate
        anchors.fill:parent
        property var colors:[page.ink,page.base,page.accent,page.paper]
        property real strike: page.strike
        onStrikeChanged:requestPaint()
        onColorsChanged:requestPaint()
        onPaint: {
            const c=getContext("2d")
            c.reset()
            const w=width,h=height
            function tint(color,a) { return Qt.tint(page.base,Qt.alpha(color,a)) }
            function poly(vertices,color) {
                c.beginPath(); c.moveTo(vertices[0],vertices[1])
                for(let i=2;i<vertices.length;i+=2) c.lineTo(vertices[i],vertices[i+1])
                c.closePath(); c.fillStyle=color; c.fill()
            }
            function rule(x,y,x2,y2,color,weight) {
                c.beginPath(); c.moveTo(x,y); c.lineTo(x2,y2)
                c.strokeStyle=color; c.lineWidth=weight; c.stroke()
            }
            if (!page.fluid) {
                poly([0,14,15,0,w-31,0,w,30,w,h-19,w-18,h,0,h],page.base)
                c.clip()
                // Folded index occupies its own column, clear of the writing.
                poly([w-106,0,w,0,w,h,w-153,h],tint(page.accent,0.20))
                poly([w-84,0,w,0,w,88,w-109,153],tint(page.accent,0.33))
                poly([w-84,0,w-31,0,w,30,w,54,w-91,107],tint(page.accent,0.55))
                for(let i=0;i<12;i++)
                    rule(w-101+i*9,0,w-148+i*9,h,Qt.alpha(page.accent,0.19),0.8)
                const dx=page.tabThrow, dy=-dx*0.18
                poly([w-115+dx,83+dy,w,62,w,139,w-132+dx,160+dy],page.accent)
                poly([w-132+dx,160+dy,w-115,166,w-115,157],tint(page.accent,0.45))
                for(let i=0;i<4;i++)
                    rule(32,137+i*28,w-133-i*5,137+i*28,Qt.alpha(page.ink,0.14),0.7)
                rule(18,39,18,h-22,Qt.alpha(page.accent,0.42),0.8)
                for(let j=0;j<5;j++)
                    rule(14,52+j*32,21,52+j*32,page.accent,1)
                rule(14,1,w-32,1,Qt.alpha(page.accent,0.69),1)
                // Registration travels down the existing ruling, one line behind the next.
                for(let i=0;i<3;i++) {
                    const phase=(page.strike-0.18-i*0.065)/0.50
                    if(phase<=0 || phase>=1) continue
                    const right=w-139-i*5, tip=right-(right-18)*phase
                    const tail=Math.min(right,tip+52*(1-phase))
                    const y=137+i*28
                    rule(tip,y,tail,y,Qt.alpha(page.accent,1-phase*0.6),1.7)
                }
                if(page.impression>0)
                    poly([13,49,23+12*page.impression,49,21+12*page.impression,55,13,55],page.accent)
            } else {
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
    }
    component Label: Text {
        textFormat:Text.PlainText; font.family:Design.mono; font.pixelSize:13
        font.letterSpacing:1.1; color:page.writing
    }
    Label { x:page.fluid?46:34; y:page.fluid?21:18; text:"NOTES"; color:page.fluid?page.base:page.accent }
    Text {
        x:page.fluid?44:30+4*page.impression; y:page.fluid?46:42; width:page.fluid?342:313
        text:page.filled?page.entry.title:"No notes"
        textFormat:Text.PlainText; color:page.writing
        font.family:page.fluid?"DejaVu Serif":Design.sans
        font.pixelSize:page.fluid?38:44; font.weight:page.fluid?Font.Normal:Font.Bold
        font.letterSpacing:page.fluid?-1.8:-0.9
        maximumLineCount:1; elide:Text.ElideRight
    }
    Text {
        x:page.fluid?46:33; y:page.fluid?109:107; width:page.fluid?322:294
        text:page.filled?page.entry.body:""
        textFormat:Text.PlainText; color:page.writing
        font.family:page.fluid?FluidTokens.sans:Design.sans; font.pixelSize:21
        lineHeightMode:Text.FixedHeight; lineHeight:page.fluid?26:28
        wrapMode:Text.Wrap; maximumLineCount:4; elide:Text.ElideRight
    }
    Text {
        visible:!page.fluid && page.filled
        x:page.width-112+page.tabThrow; y:72-page.tabThrow*0.18; width:105; text:page.ordinal.toString().padStart(2,"0")
        horizontalAlignment:Text.AlignHCenter; color:page.base
        font.family:Design.sans; font.weight:Font.Black; font.pixelSize:62
        font.letterSpacing:-2
    }
    Label {
        visible:page.filled; x:page.fluid?page.width-144:page.width-102; y:page.fluid?page.height-26:page.height-45
        text:page.fluid?page.ordinal+"  /  "+page.count:"OF  "+page.count.toString().padStart(2,"0")
        color:page.fluid?page.base:page.ink
    }
}
