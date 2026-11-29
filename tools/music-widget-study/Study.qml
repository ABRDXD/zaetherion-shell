pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.view.ui

Scope {
    id: fixture
    readonly property var frames: JSON.parse(Quickshell.env("MUSIC_FRAMES"))
    readonly property var palettes: JSON.parse(Quickshell.env("MUSIC_PALETTES"))
    property int index: 0
    readonly property var sample: frames[index]
    function bins(t: real): var {
        let values=[]
        for(let i=0;i<72;i++) {
            const band=0.58+0.42*Math.cos(i*0.043)
            values.push(Math.min(1,(0.22+0.74*Math.abs(Math.sin(i*0.209+t*4.8)*Math.cos(i*0.119-t*3.1)))*band))
        }
        return values
    }
    Component.onCompleted: {
        Design.form=Quickshell.env("MUSIC_FORM")
        Design.selection=palettes[sample.palette]
    }
    onSampleChanged: if (sample && palettes) Design.selection=palettes[sample.palette]
    FloatingWindow {
        implicitWidth:824; implicitHeight:398; visible:true
        Item {
            id: desktop
            anchors.fill:parent
            Sky { anchors.fill:parent; fluid:Design.fluid }
            Loader {
                id: widget
                anchors.centerIn:parent; width:684; height:285
                active: !fixture.sample.occupied
                sourceComponent: MusicFace {
                    title:"Low Moon"; artist:"Vesper Field"
                    lines:fixture.sample.noLyrics ? [] : ["Past the harbour lights","Low moon on the water","Leave a light on the shore","Till the blue comes through"]
                    elapsed:72+fixture.sample.t; duration:198
                    cuePosition:fixture.sample.cue
                    spectrum:fixture.bins(fixture.sample.t)
                    playing:!fixture.sample.paused; available:!fixture.sample.noTrack; hasCover:!fixture.sample.noArt
                }
            }
        }
    }
    Timer {
        id: capture
        running:true; interval:fixture.index===0?250:55
        onTriggered:desktop.grabToImage(img=>{
            if ((widget.item===null) !== Boolean(fixture.sample.occupied) ||
                !img.saveToFile(Quickshell.env("MUSIC_OUTPUT")+"/"+fixture.index+".png")) { Qt.exit(1);return }
            if (fixture.index+1===fixture.frames.length) Qt.quit()
            else {fixture.index++;capture.restart()}
        })
    }
}
