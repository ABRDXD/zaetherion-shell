import QtQuick
import qs.view.ui

// A sectional print in Angular and a circular horizon instrument in Fluid.
// Artwork is drawn only in response to an input or palette change.
Canvas {
    id: art
    required property bool fluid
    required property real position
    required property bool available
    readonly property color base: Design.islandFill
    readonly property color ink: Design.ink
    readonly property color accent: Design.accent
    readonly property color sunlight: Design.warm
    onPositionChanged: requestPaint()
    onAvailableChanged: requestPaint()
    onFluidChanged: requestPaint()
    onBaseChanged: requestPaint()
    onInkChanged: requestPaint()
    onAccentChanged: requestPaint()
    onSunlightChanged: requestPaint()

    onPaint: {
        const c = getContext("2d")
        c.reset()
        const w = width, h = height
        const p = position
        function mix(color, amount) { return Qt.tint(base, Qt.alpha(color, amount)) }
        function line(x1, y1, x2, y2, color, weight) {
            c.beginPath(); c.moveTo(x1,y1); c.lineTo(x2,y2)
            c.strokeStyle = color; c.lineWidth = weight; c.stroke()
        }
        function circle(x, y, radius, color, fill) {
            c.beginPath(); c.arc(x,y,radius,0,Math.PI*2)
            if (fill) { c.fillStyle = color; c.fill() }
            else { c.strokeStyle = color; c.lineWidth = 1; c.stroke() }
        }
        function ridge(x, layer) {
            const t = x / w
            if (fluid)
                return h * (0.59 + layer*0.069 + 0.036*Math.sin(t*6.8+layer*0.8)
                            + 0.017*Math.cos(t*15-layer*0.6))
            const anchors = [0.61,0.57,0.54,0.62,0.58,0.61,0.48,0.53,0.40,0.49,0.47,0.55,0.51]
            const at = Math.max(0,Math.min(11.999,t*12+layer*0.32*Math.sin(t*8)))
            const i = Math.floor(at)
            return h*(anchors[i]+(anchors[i+1]-anchors[i])*(at-i)+layer*0.087)
        }
        const cx = w/2, cy = h/2
        const radius = Math.min(w,h)*0.426
        c.save()
        c.beginPath()
        if (fluid) c.arc(cx,cy,radius,0,Math.PI*2)
        else { c.moveTo(30,0); c.lineTo(w,0); c.lineTo(w,h); c.lineTo(0,h); c.closePath() }
        c.clip()
        const wash = c.createLinearGradient(0,0,0,h)
        wash.addColorStop(0, mix(accent,0.08))
        wash.addColorStop(0.62, mix(available?sunlight:ink,available?0.14+p*0.28:0.08))
        wash.addColorStop(1,base)
        c.fillStyle = wash; c.fillRect(0,0,w,h)
        if (!fluid) {
            for (let i=0;i<11;i++) line(i*w/9,0,i*w/9-32,h,mix(ink,0.10),0.7)
            for (let j=1;j<6;j++) line(0,h*j/6,w,h*j/6,mix(ink,0.10),0.7)
        }
        for (let i=0;i<36;i++) {
            const x = (i*137+37)%w, y=(i*i*11+29)%(h*0.55)
            circle(x,y,i%7===0?1.25:0.65, Qt.alpha(ink,0.43-0.32*p),true)
        }
        if (available) {
            const x = fluid ? cx + (p-0.5)*radius*0.78 : w*(0.42+p*0.24)
            const r = fluid ? radius*0.35 : h*0.23
            const y = ridge(x,0)+r+(0.5-p)*h*(p<0.5?0.38:0.70)
            const halo = c.createRadialGradient(x,y,r*0.5,x,y,r*2.55)
            halo.addColorStop(0,Qt.alpha(sunlight,0.32))
            halo.addColorStop(1,Qt.alpha(sunlight,0))
            c.fillStyle=halo; c.fillRect(0,0,w,h)
            for (let j=4;j>=1;j--)
                circle(x,y,r+j*(fluid?5:7),Qt.alpha(sunlight,0.17+(4-j)*0.043),false)
            const disc = c.createLinearGradient(x,y-r,x,y+r)
            disc.addColorStop(0,Qt.tint(sunlight,Qt.alpha(ink,0.64)))
            disc.addColorStop(0.72,sunlight)
            disc.addColorStop(1,mix(sunlight,0.82))
            circle(x,y,r,disc,true)
            // Fine horizontal engraving stays registered to the solar disc.
            for (let j=0.12;j<0.98;j+=0.155) {
                const half = r*Math.sqrt(1-j*j)
                line(x-half,y+j*r,x+half,y+j*r,Qt.alpha(base,j*0.47),0.9)
            }
        }
        for (let layer=0;layer<3;layer++) {
            c.beginPath(); c.moveTo(0,h)
            for(let x=0;x<=w;x+=2) c.lineTo(x,ridge(x,layer))
            c.lineTo(w,h); c.closePath()
            c.fillStyle = mix(accent,[0.33,0.19,0.075][layer]); c.fill()
            c.beginPath()
            for(let x=0;x<=w;x+=2) {
                if (x===0) c.moveTo(x,ridge(x,layer)); else c.lineTo(x,ridge(x,layer))
            }
            c.strokeStyle = mix(layer===0 ? sunlight : accent,0.50-layer*0.10); c.lineWidth=1; c.stroke()
        }
        for(let j=1;j<=6;j++) {
            c.beginPath()
            for(let x=0;x<=w;x+=3) {
                const y=ridge(x,2)+4*j+j*j*0.5
                if(x===0)c.moveTo(x,y); else c.lineTo(x,y)
            }
            c.strokeStyle=mix(accent,0.19);c.lineWidth=0.75;c.stroke()
        }
        c.restore()
        if (fluid) {
            circle(cx,cy,radius,mix(accent,0.61),false)
            const orbit = radius + 6
            for(let i=0;i<84;i++) {
                const theta = 2*Math.PI*i/84
                const a = orbit + (i%7===0 ? 5 : 2)
                line(cx+orbit*Math.cos(theta),cy+orbit*Math.sin(theta),
                     cx+a*Math.cos(theta),cy+a*Math.sin(theta),mix(ink,i%7===0?0.55:0.24),1)
            }
            if(available) {
                const theta = (0.96+0.77*p)*Math.PI
                circle(cx+orbit*Math.cos(theta),cy+orbit*Math.sin(theta),3.7,accent,true)
            }
        }
    }
}
