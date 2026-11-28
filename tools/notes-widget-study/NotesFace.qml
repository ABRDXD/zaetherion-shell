pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui

Item {
    id: face
    required property var entries
    required property real turn
    readonly property bool fluid:Design.fluid
    readonly property real t:entries.length>1 ? Math.max(0,Math.min(1,turn)) : 0
    readonly property real progress:t*t*(3-2*t)
    Item {
        id: book
        width:488; height:252; anchors.centerIn:parent
        scale:Math.min(face.width/width,face.height/height)
        Repeater {
            model:2
            Rectangle {
                required property int index
                x:face.fluid?5+index*2:12-index*5; y:face.fluid?12-index*5:13-index*6
                width:book.width-16; height:book.height-16
                radius:face.fluid?32:1
                rotation:face.fluid?(index===0?1.3:-0.6):0
                color:Qt.tint(Design.islandFill, Qt.alpha(Design.accent,0.23+0.18*index))
                border.color:Qt.alpha(Design.accent,0.65)
            }
        }
        Item {
            id: aperture
            width:book.width-13; height:book.height-16; clip:true
            readonly property real edge:width*(1-face.progress)
            NotePage {
                width:aperture.width; height:aperture.height
                x:face.fluid?0:(1-face.progress)*26
                y:face.fluid?0:(1-face.progress)*aperture.height
                fluid:face.fluid
                entry:face.entries[1]??null; ordinal:2; count:face.entries.length
            }
            Item {
                id: outgoing
                width:face.fluid?aperture.edge:aperture.width
                height:aperture.height; clip:true
                x:face.fluid?0:-26*face.progress
                y:face.fluid?0:-aperture.height*face.progress
                NotePage {
                    width:aperture.width; height:aperture.height
                    fluid:face.fluid; entry:face.entries[0]??null
                    ordinal:1; count:face.entries.length
                }
            }
            Canvas {
                id: fold
                anchors.fill:parent
                visible:face.fluid && face.t>0 && face.t<1
                property real progress:face.progress
                property color accent:Design.accent
                property color ink:Design.ink
                property color base:Design.islandFill
                onProgressChanged:requestPaint()
                onAccentChanged:requestPaint()
                onInkChanged:requestPaint()
                onBaseChanged:requestPaint()
                onPaint: {
                    const c=getContext("2d");c.reset()
                    const x=aperture.edge, lift=Math.sin(progress*Math.PI)
                    const curl=Math.min(57*lift,x), bow=16*lift, h=height
                    if (curl<0.1) return
                    const shadow=c.createLinearGradient(x,0,x+bow+1,0)
                    shadow.addColorStop(0,Qt.alpha(base,0.48*lift));shadow.addColorStop(1,Qt.alpha(base,0))
                    c.fillStyle=shadow;c.fillRect(x,7,bow,h-18)
                    c.beginPath();c.moveTo(x-curl,2)
                    c.bezierCurveTo(x-curl*0.48,h*0.30,x-curl*1.18,h*0.70,x-curl*0.70,h-3)
                    c.quadraticCurveTo(x-3,h-5,x,h-14)
                    c.lineTo(x,9);c.quadraticCurveTo(x-4,2,x-curl,2);c.closePath()
                    const roll=c.createLinearGradient(x-curl,0,x,0)
                    roll.addColorStop(0,Qt.tint(ink,Qt.alpha(accent,0.22)))
                    roll.addColorStop(0.29,ink);roll.addColorStop(0.75,Qt.tint(ink,Qt.alpha(accent,0.52)))
                    roll.addColorStop(1,Qt.tint(base,Qt.alpha(accent,0.46)))
                    c.fillStyle=roll;c.fill()
                }
            }
        }
    }
}
