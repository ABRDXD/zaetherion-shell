import QtQuick

// Original "Low Moon" sleeve: a two-ink seascape. The artwork belongs to
// the record; only the surrounding widget takes the shell palette.
Canvas {
    id: sleeve
    property bool disc: false
    onDiscChanged: requestPaint()
    onPaint: {
        const c = getContext("2d")
        c.reset(); c.scale(width/240, height/240)
        if (disc) {
            c.beginPath(); c.arc(120,120,120,0,2*Math.PI); c.clip()
        }
        let seed = 302
        function rnd() { seed = seed*16807%2147483647; return seed/2147483647 }
        function line(x,y,x2,y2) {
            c.beginPath(); c.moveTo(x,y); c.lineTo(x2,y2); c.stroke()
        }
        const night="#172f38", sea="#43656a", cream="#f0d4a1", copper="#dd996e"
        c.fillStyle=night; c.fillRect(0,0,240,240)
        c.lineWidth=0.55
        for (let i=0;i<1200;i++) {
            const x=rnd()*240,y=rnd()*120
            c.fillStyle="rgba(230,223,193,"+(rnd()*.45)+")"; c.fillRect(x,y,0.8,0.7)
        }
        c.fillStyle=cream; c.beginPath(); c.arc(148,94,51,0,Math.PI*2); c.fill()
        c.save(); c.clip()
        for(let i=0;i<65;i++){
            const x=rnd()*150+73,y=rnd()*105+45
            c.strokeStyle="rgba(89,70,55,0.19)"; line(x,y,x+3+rnd()*32,y-.6)
        }
        c.restore()
        // A dark headland interrupts the moon's edge at the waterline.
        c.fillStyle=sea; c.beginPath(); c.moveTo(0,139)
        c.lineTo(0,86); c.lineTo(22,90); c.lineTo(40,78); c.lineTo(59,93)
        c.lineTo(79,96); c.lineTo(88,106); c.lineTo(104,111); c.lineTo(120,125)
        c.lineTo(151,134); c.lineTo(240,135); c.lineTo(240,240); c.lineTo(0,240); c.fill()
        for(let row=0;row<64;row++) {
            const y=136+row*1.75, swell=Math.pow(row/64,1.4)
            c.strokeStyle=row%4===0?night:"rgba(14,39,47,0.54)"
            c.beginPath()
            for(let x=-1;x<=242;x+=3){
                const yy=y+Math.sin(x/(8+row*.16)+row*1.27)*(0.55+3*swell)
                if(x<0)c.moveTo(x,yy);else c.lineTo(x,yy)
            }
            c.stroke()
            const reflection=148+Math.sin(row*.65)*(4+row*.21)
            for(let j=0;j<4;j++){
                const x=reflection+(rnd()-.5)*(48+row*.82)
                c.strokeStyle=j%2?copper:cream
                line(x,y,x+2+rnd()*(6+row*.2),y+(rnd()-.5)*1.6)
            }
        }
        c.fillStyle=night; c.beginPath(); c.moveTo(75,178); c.lineTo(101,177)
        c.lineTo(95,181); c.lineTo(79,181); c.closePath(); c.fill()
        c.fillStyle=cream; c.beginPath(); c.moveTo(89,153); c.lineTo(89,176); c.lineTo(78,176); c.fill()
        c.strokeStyle=night; line(90,149,90,178)
    }
}
