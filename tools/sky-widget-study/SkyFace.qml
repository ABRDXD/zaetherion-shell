pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.fluid

Item {
    id: face
    required property real position
    required property int sunriseMinute
    required property bool available
    readonly property bool fluid: Design.fluid
    readonly property int offsetMinutes: Math.round((position-0.5)*12)
    readonly property color edge: Qt.tint(Design.islandFill,Qt.alpha(Design.accent,0.42))
    function stamp(minutes: int): string {
        return Math.floor(minutes/60).toString().padStart(2,"0")+":"+(minutes%60).toString().padStart(2,"0")
    }
    readonly property string relative: !available ? "Timing unavailable"
        : offsetMinutes===0 ? "Sun at the horizon"
        : Math.abs(offsetMinutes)+" min "+(offsetMinutes<0?"to sunrise":"after sunrise")
    component Letter: Text {
        color: Design.ink; textFormat: Text.PlainText
        font.family: face.fluid ? FluidTokens.sans : Design.sans
    }
    component IndexText: Letter {
        color: Design.muted; font.pixelSize: 12
        font.family: Design.mono; font.letterSpacing: 1.2
    }
    Item {
        id: plate
        width: 620; height: 224; anchors.centerIn: parent
        scale: Math.min(face.width/width,face.height/height)
        Rectangle {
            anchors.fill: parent; visible: face.fluid
            color: Design.islandFill; border.color: face.edge; radius: 26
        }
        Canvas {
            id: cut
            visible: !face.fluid; anchors.fill: parent
            property color base: Design.islandFill
            property color edge: face.edge
            onBaseChanged: requestPaint()
            onEdgeChanged: requestPaint()
            onPaint: {
                const c=getContext("2d"); c.reset()
                c.beginPath(); c.moveTo(15,0.5); c.lineTo(width-0.5,0.5); c.lineTo(width-0.5,height-17)
                c.lineTo(width-16,height-0.5); c.lineTo(0.5,height-0.5); c.lineTo(0.5,17); c.closePath()
                c.fillStyle=base; c.fill(); c.strokeStyle=edge; c.stroke()
            }
        }
        Horizon {
            fluid: face.fluid; available: face.available; position: face.position
            x: face.fluid ? 6 : 248; y: face.fluid ? 6 : 1
            width: face.fluid ? 230 : 371; height: face.fluid ? 212 : 174
        }
        Item {
            visible: !face.fluid; anchors.fill: parent
            Rectangle { x:22; y:23; width:25; height:3; color:Design.accent }
            IndexText { x:56; y:16; text:"SKY   /   EAST" }
            Letter { x:20; y:42; text:"SUNRISE"; font.pixelSize:27; font.bold:true; font.letterSpacing:2 }
            Letter {
                x:17; y:61; text:face.available?face.stamp(face.sunriseMinute):"—"
                font.pixelSize:79; font.bold:true; font.letterSpacing:-3
            }
            Letter { x:22; y:153; text:face.relative; color:Design.muted; font.pixelSize:17 }
            Rectangle { x:22; y:185; width:576; height:1; color:face.edge }
            IndexText { x:22; y:196; text:face.available?"NOW  "+face.stamp(face.sunriseMinute+face.offsetMinutes):"SKY UNAVAILABLE"; color:Design.ink }
            Item {
                x:263; y:194; width:334; height:18; visible:face.available
                Repeater {
                    model:37
                    Rectangle {
                        required property int index
                        x:index*(334-2)/36; width:index%6===0?2:1; height:index%6===0?12:5
                        color:index/36<=face.position?Design.accent:Design.line
                    }
                }
                Rectangle { x:face.position*332-2; y:-4; width:5; height:20; color:Design.warm }
            }
        }
        Item {
            visible:face.fluid; x:249; y:19; width:343; height:190
            IndexText { x:1; y:1; text:"SKY  /  EASTERN HORIZON"; color:Design.accent }
            Letter {
                y:26; text:!face.available?"Sky unavailable":face.offsetMinutes<0?"First light":face.offsetMinutes===0?"Sunrise":"Morning light"
                font.pixelSize:41; font.weight:Font.DemiBold; font.letterSpacing:-1.4
            }
            Letter { y:82; text:face.relative; color:Design.muted; font.pixelSize:18 }
            Rectangle { x:1; y:119; width:336; height:1; color:face.edge }
            IndexText { x:1; y:134; text:"SUNRISE" }
            IndexText { x:199; y:134; text:"NOW" }
            Letter { y:149; text:face.available?face.stamp(face.sunriseMinute):"—"; font.pixelSize:31; font.weight:Font.Medium }
            Letter { x:198; y:149; text:face.available?face.stamp(face.sunriseMinute+face.offsetMinutes):"—"; font.pixelSize:31; color:Design.muted }
        }
    }
}
