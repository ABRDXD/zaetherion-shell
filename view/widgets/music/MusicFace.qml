pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.fluid
import qs.view.cues

// The desktop music widget's face (Astra, approved by form 28 Nov; Z245), drawn on a 684 × 285 slot. Angular:
// the cover disc with its radial spectrum, the lyric through the clipped accent band. Fluid: artwork and a curved
// lyric column. Time, lines and the cue position come from DesktopMusic; nothing here moves by itself.
Item {
    id: face
    implicitWidth: 684
    implicitHeight: 285
    required property string title
    required property string artist
    required property var lines
    required property real cuePosition
    required property real elapsed
    required property real duration
    required property var spectrum
    required property bool playing
    required property bool available
    required property bool hasCover
    required property url artUrl
    readonly property bool fluid: Design.fluid
    readonly property real progress: available && duration > 0 ? Math.min(1, Math.max(0,elapsed/duration)) : 0
    readonly property real turn: available && lines.length > 0 ? Math.sin((cuePosition-Math.floor(cuePosition))*Math.PI) : 0
    readonly property string status: !available ? "No track" : playing ? "Now playing" : "Paused"
    readonly property color base: Design.islandFill
    readonly property color edge: Qt.tint(base,Qt.alpha(Design.accent,0.55)) // scale: Astra's approved music face (28 Nov)
    readonly property int lyricSize: Design.readout
    function stamp(value: real): string {
        const t=Math.max(0,Math.floor(value))
        return Math.floor(t/60)+":"+(t%60).toString().padStart(2,"0")
    }
    component Legend: Text {
        textFormat: Text.PlainText; color: Design.muted
        font.family: face.fluid ? FluidTokens.sans : Design.mono
        font.pixelSize: Design.caption; font.letterSpacing: face.fluid ? 0 : 1.2
        font.capitalization: face.fluid ? Font.MixedCase : Font.AllUppercase
    }
    component Type: Text {
        textFormat: Text.PlainText; color: Design.ink; elide: Text.ElideRight
        font.family: face.fluid ? FluidTokens.sans : Design.sans
        font.pixelSize: Design.body
    }
    // The spectrum comes up from its baseline when playing starts and goes back down to it on pause (Z247).
    component Spectrum: Arrive {
        id: strip
        shown: face.available && face.playing
        fromY: 1
        distance: height
        fluid: face.fluid
        name: "music.spectrum"
        scope: face
        Repeater {
            model: 58
            Rectangle {
                required property int index
                readonly property real level: face.spectrum[Math.floor(face.spectrum.length*index/58)] ?? 0
                x: index*strip.width/58
                width: Math.max(1,strip.width/58-2)
                height: Math.max(2,level*strip.height)
                y: face.fluid ? (strip.height-height)/2 : strip.height-height
                radius: face.fluid ? width/2 : 0
                color: Design.accent
                opacity: 0.53+0.47*level // scale: Astra's approved music face (28 Nov)
            }
        }
    }
    Canvas {
        anchors.fill: parent
        readonly property var paints: [face.fluid,Design.accent,face.base,face.edge,width,height]
        onPaintsChanged: requestPaint()
        onPaint: {
            const c=getContext("2d"); c.reset()
            c.beginPath()
            if(face.fluid) c.roundedRect(1,1,width-2,height-2,27,27)
            else {
                c.moveTo(19,1);c.lineTo(width-1,1);c.lineTo(width-1,height-48)
                c.lineTo(width-18,height-1);c.lineTo(1,height-1);c.lineTo(1,45);c.closePath()
            }
            c.fillStyle=face.base;c.fill(); c.strokeStyle=face.edge;c.lineWidth=1;c.stroke();c.clip()
            if(face.fluid) {
                const light=c.createRadialGradient(107,100,20,107,100,245)
                light.addColorStop(0,Qt.alpha(Design.accent,0.21));light.addColorStop(1,Qt.alpha(Design.accent,0)) // scale: Astra's approved music face (28 Nov)
                c.fillStyle=light; c.fillRect(0,0,width,height)
                // The lyric lines follow the shoulder of the artwork.
                for(const dx of [-101,-95,-87]){
                    c.beginPath(); c.ellipse(dx,-108,385,505)
                    c.strokeStyle=Qt.alpha(Design.accent,dx===-95?0.48:0.13);c.stroke()
                }
            } else {
                c.fillStyle=Qt.tint(face.base,Qt.alpha(Design.accent,0.13)) // scale: Astra's approved music face (28 Nov)
                c.beginPath();c.moveTo(0,0);c.lineTo(246,0);c.lineTo(190,height);c.lineTo(0,height);c.fill()
                c.strokeStyle=face.edge;c.beginPath();c.moveTo(247,0);c.lineTo(191,height);c.stroke()
            }
        }
    }
    Loader {
        anchors.fill: parent
        sourceComponent: face.fluid ? fluidBody : angularBody
    }
    Component {
        id: angularBody
        Item {
            Replace {
                x:12;y:30;width:194;height:width
                value: face.available ? face.artUrl : ""
                axis: "x"; fluid: false; name: "music.cover"; scope: face
                delegate: CoverDisc {
                    property var value
                    width: 194; height: width
                    offsetFrame: true; orbiting: false; spinning: false
                    bars: 72; progress: face.progress
                    reactive: face.available && face.playing; spectrum: face.spectrum
                    source: value ?? ""
                }
            }
            Legend {
                x:23; y:250; width:164; horizontalAlignment: Text.AlignHCenter
                text: face.available ? face.stamp(face.elapsed)+"  /  "+face.stamp(face.duration) : "—"
                color: Design.ink
            }
            Item {
                x:251;y:20;width:parent.width-x-24;height:33
                Plane { width: artistTag.width+30;height:28;slant:3;role:"ink" }
                Legend { id:artistTag;x:14;y:6;width:Math.min(implicitWidth,parent.width*0.6-30);elide:Text.ElideRight;text:face.available ? face.artist : "No player";color:Design.background;opacity:0 }
                Replace { x:14;y:0;width:artistTag.width;height:28;value:artistTag.text;axis:"x";fluid:false;name:"music.artist";order:2;scope:face
                    delegate: Legend { property var value; y:6;width:parent?.width ?? 0;elide:Text.ElideRight;text:value ?? "";color:Design.background } }
                Replace { anchors.right:parent.right;y:0;width:statusTag.implicitWidth;height:28;value:face.status;fluid:false;name:"music.status";scope:face
                    delegate: Legend { property var value; y:6;text:value ?? "" } }
                Legend { id:statusTag;visible:false;text:face.status }
            }
            Replace {
                x:244;y:52;width:parent.width-x-18;height:86
                value: face.available ? face.title.toUpperCase() : "No track"
                axis: "x"; fluid: false; name: "music.title"; order: 1; scope: face
                delegate: Type {
                    property var value
                    width: parent?.width ?? 0
                    text: value ?? ""
                    font.pixelSize:Design.display; font.weight:Font.Black; font.letterSpacing:-2
                }
            }
            FRule {x:243;y:141;width:parent.width-x-23}
            Item {
                id: lyricWindow
                x:202+11*face.turn; y:158; width:parent.width-x-7; height:96; clip:true
                Plane { width:parent.width; height:48; slant:3; role:"signal" }
                Repeater {
                    model:face.available && face.lines.length ? face.lines :
                          [face.available ? "Lyrics unavailable" : "—"]
                    Item {
                        id: row
                        required property int index
                        required property string modelData
                        readonly property real distance: index-(face.lines.length && face.available ? face.cuePosition : 0)
                        x:12+Math.min(1,Math.abs(distance))*14; y:48*distance
                        width:parent.width-30; height:48
                        visible: distance > -1 && distance < 2
                        // The moving letters take the ink of the band through one fixed aperture.
                        Type { anchors.verticalCenter:parent.verticalCenter; width:parent.width; text:row.modelData
                            font.pixelSize:face.lyricSize; color:Design.muted; font.weight:Font.DemiBold }
                        Item {
                            y:Math.max(0,-row.y); height:Math.max(0,Math.min(48,row.height-row.y)-y)
                            width:parent.width;clip:true
                            Type { y:(row.height-height)/2-parent.y;width:parent.width;text:row.modelData
                                font.pixelSize:face.lyricSize; color:Design.background; font.weight:Font.DemiBold }
                        }
                    }
                }
            }
            Spectrum { x:238;y:250;width:parent.width-x-33;height:23 }
        }
    }
    Component {
        id: fluidBody
        Item {
            Replace {
                x:28;y:27;width:156;height:width
                value: face.available && face.hasCover ? face.artUrl : ""
                axis: "x"; fluid: true; name: "music.cover"; scope: face
                delegate: Item {
                    property var value
                    Image {
                        id: art
                        anchors.fill: parent
                        source: parent.value ?? ""
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: String(parent.value ?? "") !== "" && status === Image.Ready
                    }
                    Type { anchors.fill: parent;verticalAlignment:Text.AlignVCenter;horizontalAlignment:Text.AlignHCenter
                        visible:!art.visible;text:"♪";font.pixelSize:Design.figure;color:Design.muted }
                }
            }
            Replace { x:28;y:192;width:207;height:38;value:face.available?face.title:"No track";axis:"x";fluid:true;name:"music.title";order:1;scope:face
                delegate: Type { property var value; width:parent?.width ?? 0;text:value ?? "";font.pixelSize:Design.readout;font.weight:Font.DemiBold } }
            Replace { x:29;y:232;width:198;height:22;value:face.available?face.artist:"";axis:"x";fluid:true;name:"music.artist";order:2;scope:face
                delegate: Legend { property var value; width:parent?.width ?? 0;elide:Text.ElideRight;text:value ?? "" } }
            Replace { x:306;y:30;width:120;height:22;value:face.status;fluid:true;name:"music.status";scope:face
                delegate: Legend { property var value; text:value ?? ""; color:Design.accent } }
            Legend { anchors.right:parent.right;anchors.rightMargin:24;y:30;text:face.available?face.stamp(face.elapsed)+" / "+face.stamp(face.duration):"—" } // scale: Astra's approved music face (28 Nov)
            Item {
                id: column
                x:307;y:64;width:parent.width-x-22;height:156;clip:true
                Repeater {
                    model:face.available && face.lines.length ? face.lines :
                          [face.available ? "Lyrics unavailable" : "—"]
                    Type {
                        required property int index; required property string modelData
                        readonly property real distance: index-(face.lines.length && face.available ? face.cuePosition : 0)
                        readonly property real near: Math.max(0,1-Math.abs(distance))
                        x:-9*Math.min(2,Math.abs(distance))+18; y:57+distance*46
                        width:parent.width-x; text:modelData; font.pixelSize:Design.body+near*(face.lyricSize-Design.body)
                        font.weight: near>0.55 ? Font.DemiBold : Font.Normal
                        color: Qt.tint(Design.muted,Qt.alpha(Design.accent,near))
                        opacity: Math.max(0,1-Math.abs(distance)*0.32) * Math.min(1,Math.max(0,(1.85-Math.abs(distance))*3))
                    }
                }
            }
            Rectangle { x:285-face.turn*1.8;y:139-face.turn*23;width:9;height:9;radius:5;color:Design.accent }
            Spectrum { x:305;y:223;width:parent.width-x-27;height:31 }
            Rectangle { x:26;y:265;width:parent.width-52;height:2;color:Design.line
                Rectangle { width:parent.width*face.progress;height:parent.height;color:Design.accent } }
        }
    }
}
