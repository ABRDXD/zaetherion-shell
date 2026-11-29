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
        color: Design.muted; font.pixelSize: 12 // scale: study fixture, frozen with its reference renders
        font.family: Design.mono; font.letterSpacing: 1.2
    }
    Item {
        id: plate
        width: 620; height: 224; anchors.centerIn: parent
        scale: Math.min(face.width/width,face.height/height)
        Horizon {
            anchors.fill: parent
            fluid:face.fluid; available:face.available; position:face.position
        }
        Item {
            visible: !face.fluid; anchors.fill:parent
            IndexText { x:19; y:14; text:"SKY   /   EAST"; color:Design.accent }
            Rectangle { x:20; y:42; width:26; height:3; color:Design.accent }
            Letter { x:52; y:29; text:"SUNRISE"; font.pixelSize:25; font.bold:true; font.letterSpacing:1.5 } // scale: study fixture, frozen with its reference renders
            Letter {
                x:14; y:50; text:face.available?face.stamp(face.sunriseMinute):"—"
                font.pixelSize:84; font.bold:true; font.letterSpacing:-4 // scale: study fixture, frozen with its reference renders
            }
            IndexText {
                x:21; y:148; color:Design.ink
                text:face.available?"NOW  "+face.stamp(face.sunriseMinute+face.offsetMinutes):"NO SKY DATA"
            }
            Letter {
                x:18; y:186; text:face.relative
                color: Design.islandFill
                font.pixelSize:20; font.weight:Font.Bold // scale: study fixture, frozen with its reference renders
            }
            Repeater {
                model:face.available?3:0
                IndexText {
                    required property int index
                    x:247+index*160; width:48; y:198; horizontalAlignment:Text.AlignHCenter
                    font.pixelSize:12; font.letterSpacing:0.4 // scale: study fixture, frozen with its reference renders
                    color:index===1?Design.accent:Design.muted
                    text:face.stamp(face.sunriseMinute+6*(index-1))
                }
            }
        }
        Item {
            visible:face.fluid; anchors.fill:parent
            IndexText { x:26; y:14; text:"EASTERN SKY"; color:Design.accent }
            Item {
                id: heading
                x:22; y:36; width:228; height:54; clip:true
                readonly property real travel:face.available?Math.max(0,Math.min(1,(face.position-0.485)/0.115)):0
                Letter {
                    y:-heading.travel*58-4; text:face.available?"First":"Sky"
                    font.pixelSize:50; font.weight:Font.DemiBold; font.letterSpacing:-2.2 // scale: study fixture, frozen with its reference renders
                }
                Letter {
                    y:(1-heading.travel)*58-4; text:"Morning"
                    font.pixelSize:50; font.weight:Font.DemiBold; font.letterSpacing:-2.2 // scale: study fixture, frozen with its reference renders
                }
            }
            Letter {
                x:23; y:79; text:face.available?"light":"unavailable"
                font.pixelSize:face.available?49:34; font.weight:Font.Light; font.letterSpacing:-1.7 // scale: study fixture, frozen with its reference renders
            }
            Letter { x:27; y:140; text:face.relative; color:Design.muted; font.pixelSize:16 } // scale: study fixture, frozen with its reference renders
            Rectangle { x:27; y:171; width:235; height:1; color:face.edge }
            IndexText { x:27; y:181; text:"SUNRISE"; font.pixelSize:11 } // scale: study fixture, frozen with its reference renders
            Letter { x:27; y:193; text:face.available?face.stamp(face.sunriseMinute):"—"; font.pixelSize:22 } // scale: study fixture, frozen with its reference renders
            IndexText { x:174; y:181; text:"NOW"; font.pixelSize:11 } // scale: study fixture, frozen with its reference renders
            Letter { x:174; y:193; text:face.available?face.stamp(face.sunriseMinute+face.offsetMinutes):"—"; font.pixelSize:22 } // scale: study fixture, frozen with its reference renders
        }
    }
}
