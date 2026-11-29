import QtQuick
import qs.view.ui

// A synthetic section through the eastern ridge, or an open water horizon.
Canvas {
    id: art
    required property bool fluid
    required property real position
    required property bool available
    readonly property color base: Design.islandFill
    readonly property color ink: Design.ink
    readonly property color accent: Design.accent
    readonly property color warm: Design.warm
    onPositionChanged: requestPaint()
    onAvailableChanged: requestPaint()
    onFluidChanged: requestPaint()
    onBaseChanged: requestPaint()
    onInkChanged: requestPaint()
    onAccentChanged: requestPaint()
    onWarmChanged: requestPaint()

    onPaint: {
        const c = getContext("2d")
        c.reset()
        const p = available ? position : 0
        const mix = (role,amount) => Qt.tint(base,Qt.alpha(role,amount))
        const pearl = Qt.tint(warm,Qt.alpha(ink,0.78))
        function polygon(points,fill,edge) {
            c.beginPath(); c.moveTo(points[0],points[1])
            for(let i=2;i<points.length;i+=2) c.lineTo(points[i],points[i+1])
            c.closePath()
            if(fill) { c.fillStyle=fill; c.fill() }
            if(edge) { c.strokeStyle=edge; c.lineWidth=1; c.stroke() }
        }
        function line(x,y,x2,y2,color,weight) {
            c.beginPath(); c.moveTo(x,y); c.lineTo(x2,y2)
            c.strokeStyle=color; c.lineWidth=weight; c.stroke()
        }
        function circle(x,y,r,color,solid) {
            c.beginPath(); c.arc(x,y,r,0,Math.PI*2)
            if(solid) { c.fillStyle=color; c.fill() }
            else { c.strokeStyle=color; c.lineWidth=0.8; c.stroke() }
        }
        function disc(x,y,r) {
            const glow=c.createRadialGradient(x,y,0,x,y,r*2.65)
            glow.addColorStop(0,Qt.alpha(pearl,0.88)); glow.addColorStop(0.38,Qt.alpha(warm,0.47))
            glow.addColorStop(1,Qt.alpha(accent,0))
            c.fillStyle=glow; c.fillRect(0,0,620,224)
            const color=c.createLinearGradient(x,y-r,x,y+r)
            color.addColorStop(0,pearl); color.addColorStop(0.7,warm); color.addColorStop(1,mix(accent,0.66))
            circle(x,y,r,color,true)
        }
        function stars(x0,x1,depth) {
            for(let i=0;i<78;i++) {
                const x=x0+((i*317+i*i*7)%(x1-x0)), y=(i*37+i*i*3)%depth
                const a=(0.52-0.28*p)*(0.4+0.6*(i%5)/4)
                if(i%17===0) {
                    line(x-2.5,y,x+2.5,y,Qt.alpha(ink,a),0.8)
                    line(x,y-2.5,x,y+2.5,Qt.alpha(ink,a),0.8)
                } else circle(x,y,i%5===0?0.95:0.6,Qt.alpha(ink,a),true)
            }
        }
        function terrain(x,depth) {
            // Piecewise planar crest. The near ridges diverge from the far ridge.
            const peaks=[99,111,101,114,93,104,75,92,110,94,87,98,76,60,84,103,97,112,91,99,103]
            const t=Math.max(0,Math.min(19.99,(x-177)/24+depth*0.13))
            const i=Math.floor(t), f=t-i
            return peaks[i]*(1-f)+peaks[i+1]*f+depth*(9.7+2.6*Math.sin(x/45+depth*0.32))
        }
        function angular() {
            polygon([17,1,619,1,619,204,599,223,0,223,0,19],base,null); c.clip()
            const grad=c.createLinearGradient(0,0,0,168)
            grad.addColorStop(0,mix(accent,0.07)); grad.addColorStop(0.72,mix(warm,0.38+p*0.22))
            grad.addColorStop(1,mix(accent,0.11))
            c.fillStyle=grad; c.fillRect(0,0,620,179)
            stars(210,618,98)
            const x=421+p*78, r=35, y=terrain(x,0)+r+(0.5-p)*104
            if(available) {
                // A broken sightline marks the coming position of the solar limb.
                for(let i=0;i<37;i++) {
                    const q=i/36, bx=421+q*78, by=terrain(bx,0)+(0.5-q)*104
                    circle(bx,by,1.1,Qt.alpha(ink,0.46),true)
                }
                disc(x,y,r)
                for(let j=1;j<=3;j++) circle(x,y,r+j*7,Qt.alpha(pearl,0.24-j*0.035),false)
            }
            for(let row=0;row<11;row++) {
                for(let col=0;col<20;col++) {
                    const xa=177+col*24, xb=xa+24
                    const y0=terrain(xa,row), y1=terrain(xb,row)
                    const y2=terrain(xa,row+1),y3=terrain(xb,row+1)
                    const slope=Math.max(0,Math.min(1,0.42+(y0-y1)/40))
                    const light=(0.22+0.78*p)*slope
                    const shade=Math.max(0.05,0.24-row*0.016)
                    polygon([xa,y0,xb,y1,xa,y2],mix(accent,shade+light*0.27),null)
                    polygon([xb,y1,xb,y3,xa,y2],mix(accent,shade+light*0.10),null)
                    line(xa,y0,xb,y1,Qt.alpha(row===0?pearl:ink,row===0?0.77:0.12),row===0?1.2:0.6)
                }
            }
            if(available) {
                // Project the upper limb through the relief. Below the ridge this
                // hollow sight is the only visible indication of its position.
                const limbY=y-r
                const sight=mix(ink,0.77)
                const side=p<0.5?6:4
                line(x-side-6,limbY,x-side,limbY,sight,1)
                line(x+side,limbY,x+side+6,limbY,sight,1)
                line(x,limbY-side-3,x,limbY-side+1,sight,0.8)
                const reach=Math.max(0,p-0.5)*172
                for(let bx=Math.floor(x-reach);bx<x+reach;bx+=2) {
                    const alpha=(1-Math.abs(x-bx)/Math.max(1,reach))*0.88
                    if(alpha>0) line(bx,terrain(bx,0),bx+2,terrain(bx+2,0),Qt.alpha(pearl,alpha),1.7)
                }
                const u=Math.max(0,1-Math.abs(p-0.54)/0.14)
                const at=terrain(x,0)
                const flare=c.createRadialGradient(x,at,0,x,at,64)
                flare.addColorStop(0,Qt.alpha(pearl,u*0.95)); flare.addColorStop(1,Qt.alpha(warm,0))
                c.save(); c.translate(x,at); c.scale(1,0.055)
                c.translate(-x,-at); c.fillStyle=flare; c.fillRect(x-65,at-65,130,130); c.restore()
            }
            polygon([0,0,287,0,233,177,0,177],base,null)
            polygon([281,0,286,0,232,177,227,177],mix(accent,0.51),null)
            line(297,0,243,177,Qt.alpha(ink,0.32),1)
            polygon([0,176,620,176,620,224,0,224],base,null)
            polygon([0,176,236,176,221,224,0,224],accent,null)
            line(236,176,620,176,Qt.alpha(accent,0.66),1)
            // An explicitly centred sunrise notch registers the moving present.
            if(available) {
                const left=269, span=319, current=left+p*span
                for(let i=0;i<=48;i++) {
                    const bx=left+i*span/48
                    line(bx,185,bx-1.4,185+(i%12===0?10:i%4===0?7:3),mix(ink,i/48<=p?0.78:0.32),1)
                }
                polygon([current-4,179,current+4,179,current,185],pearl,null)
            }
            polygon([17,1,619,1,619,204,599,223,0,223,0,19],null,mix(accent,0.46))
        }
        function shore(x) {
            return 128-25*Math.exp(-Math.pow((x-370)/62,2))-9*Math.sin((x-220)/80)+5*Math.sin(x/38)
        }
        function paintEstuary() {
            c.beginPath(); c.moveTo(31,1); c.lineTo(516,1)
            c.bezierCurveTo(579,1,619,34,619,94); c.lineTo(619,144)
            c.bezierCurveTo(619,190,588,223,541,223); c.lineTo(47,223)
            c.bezierCurveTo(17,223,1,207,1,180); c.lineTo(1,33)
            c.bezierCurveTo(1,12,13,1,31,1); c.closePath()
            c.fillStyle=base; c.fill(); c.strokeStyle=mix(accent,0.46); c.stroke(); c.clip()
            const sky=c.createLinearGradient(0,0,0,165)
            sky.addColorStop(0,mix(accent,0.12)); sky.addColorStop(0.72,mix(warm,0.38+p*0.18)); sky.addColorStop(1,mix(accent,0.15))
            c.fillStyle=sky; c.fillRect(0,0,620,225); stars(136,620,92)
            const x=457+47*p, r=39, y=shore(x)+r+(0.5-p)*118
            if(available) {
                // The upper arc marks the path over the water at first light.
                for(let i=0;i<4;i++) {
                    c.beginPath(); c.arc(x,y,r+13+i*10,3.25,6.04)
                    c.strokeStyle=Qt.alpha(pearl,0.35-i*0.065); c.lineWidth=i===0?1.4:0.75; c.stroke()
                }
                disc(x,y,r)
            }
            for(let band=0;band<4;band++) {
                c.beginPath(); c.moveTo(0,224)
                for(let bx=0;bx<=620;bx+=2) c.lineTo(bx,shore(bx)+band*(4+4*Math.sin(bx/83+band*0.3)))
                c.lineTo(620,224); c.closePath(); c.fillStyle=mix(accent,0.35-band*0.055); c.fill()
            }
            const water=c.createLinearGradient(0,139,0,224)
            water.addColorStop(0,mix(accent,0.22)); water.addColorStop(1,mix(accent,0.045))
            c.fillStyle=water; c.fillRect(0,143,620,82)
            for(let i=0;i<95;i++) {
                const bx=(i*173+38)%620, by=145+(i*41)%79
                line(bx,by,bx+5+i%26,by,Qt.alpha(ink,0.05+0.09*(i%6)/5),0.75)
            }
            if(available) {
                // The reflected column lengthens and fragments only after first contact.
                const open=Math.min(1,Math.max(0,(p-0.5)*2))
                for(let i=0;i<41;i++) {
                    const t=i/41, by=143+t*70, envelope=(1-t)*open
                    const bx=x+Math.sin(i*1.7+p*4)*(5+11*t)
                    const len=envelope*(9+24*Math.abs(Math.sin(i*2.3+0.2)))
                    if(len>0.6) line(bx-len,by,bx+len,by,Qt.alpha(pearl,(1-t*0.76)*open*0.9),i<5?1.5:1)
                }
            }
            // A sweeping near bank carries the type into the illustration.
            for(let k=3;k>=0;k--) {
                c.beginPath();c.moveTo(0,0); c.lineTo(175+k*9,0)
                c.bezierCurveTo(273+k*8,9,243+k*8,96,314+k*7,147)
                c.bezierCurveTo(354+k*11,182,403+k*10,201,443+k*13,224)
                c.lineTo(0,224); c.closePath(); c.fillStyle=k===0?base:mix(accent,0.07+k*0.062)
                c.fill(); c.strokeStyle=mix(accent,0.23+k*0.06); c.lineWidth=0.7; c.stroke()
            }
        }
        c.save()
        if(fluid) paintEstuary(); else angular()
        c.restore()
    }
}
