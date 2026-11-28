pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.view.ui

Scope {
    id: fixture
    readonly property var frames: JSON.parse(Quickshell.env("NOTES_FRAMES"))
    readonly property var palettes: JSON.parse(Quickshell.env("NOTES_PALETTES"))
    property int index: 0
    readonly property var sample: frames[index]
    Component.onCompleted: {
        Design.form=Quickshell.env("NOTES_FORM")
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
                anchors.centerIn:parent; width:fixture.sample.compact ? 338 : 556; height:fixture.sample.compact ? 178 : 292
                active: !fixture.sample.occupied
                sourceComponent: NotesFace {
                    turn:fixture.sample.p
                    entries:fixture.sample.missing ? [] : fixture.sample.longCopy ? [
                        {title:"A longer note about the next print edition", body:"The first proof should stay on the table beside the folded samples. Recheck the margins on the second impression before choosing a binding. Keep the swatches with the proofs."}
                    ] : [
                        {title:"Studio list", body:"Cut the paper to size.\nBring the blue sketchbook."},
                        {title:"Binding notes", body:"Fold along the grain.\nKeep one sheet for the cover."}
                    ]
                }
            }
        }
    }
    Timer {
        id: capture
        running:true; interval:fixture.index===0?250:55
        onTriggered:desktop.grabToImage(img=>{
            if ((widget.item===null) !== Boolean(fixture.sample.occupied) ||
                !img.saveToFile(Quickshell.env("NOTES_OUTPUT")+"/"+fixture.index+".png")) { Qt.exit(1);return }
            if (fixture.index+1===fixture.frames.length) Qt.quit()
            else {fixture.index++;capture.restart()}
        })
    }
}
