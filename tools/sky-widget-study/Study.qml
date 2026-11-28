pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.view.ui

Scope {
    id: fixture
    readonly property var frames: JSON.parse(Quickshell.env("SKY_FRAMES"))
    readonly property var palettes: JSON.parse(Quickshell.env("SKY_PALETTES"))
    property int index: 0
    readonly property var sample: frames[index]
    Component.onCompleted: {
        Design.form=Quickshell.env("SKY_FORM")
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
                anchors.centerIn:parent; width:fixture.sample.compact ? 438 : 690; height:fixture.sample.compact ? 150 : 250
                active: !fixture.sample.occupied
                sourceComponent: SkyFace {
                    position:fixture.sample.p; sunriseMinute:418
                    available:!fixture.sample.missing
                }
            }
        }
    }
    Timer {
        id: capture
        running:true; interval:fixture.index===0?250:55
        onTriggered:desktop.grabToImage(img=>{
            if ((widget.item===null) !== Boolean(fixture.sample.occupied) ||
                !img.saveToFile(Quickshell.env("SKY_OUTPUT")+"/"+fixture.index+".png")) { Qt.exit(1);return }
            if (fixture.index+1===fixture.frames.length) Qt.quit()
            else {fixture.index++;capture.restart()}
        })
    }
}
