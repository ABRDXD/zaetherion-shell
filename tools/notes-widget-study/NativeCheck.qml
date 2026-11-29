pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.view.cues
import qs.view.widgets.notes

Scope {
    id: test
    property var note: null
    property int stage: 0
    property int checks: 0

    function select(n: int, body: string) {
        note = {id: "page-" + n, title: "Page " + n, body: body, ordinal: n, count: 4}
    }
    function check(ok: bool, label: string) {
        if (!ok) throw new Error(label)
        checks++
    }
    FloatingWindow {
        visible: true
        implicitWidth: 338; implicitHeight: 178
        Loader {
            id: loader
            anchors.fill:parent
            sourceComponent: AngularNotes { note:test.note }
        }
    }
    Timer {
        interval:30; running:true; repeat:true
        onTriggered: {
            try {
                const face=loader.item
                const picture=face?.children[0]
                switch(test.stage) {
                case 0:
                    test.check(picture.currentNote===null && !face.moving, "empty mount")
                    test.select(2,"second")
                    test.check(!face.moving && picture.currentNote.ordinal===2,"first population settles")
                    test.select(3,"third")
                    test.check(face.moving && picture.previousNote.ordinal===2,"selection starts margin cue")
                    test.check(Motion.activeNames.includes("notes.margin"),"shared cue counted")
                    break
                case 1:
                    if (picture.progress<=0 || picture.progress>=1) return
                    test.select(3,"edited")
                    test.check(face.moving && picture.currentNote.body==="edited","edit keeps the sweep")
                    break
                case 2:
                    if(face.moving) return
                    test.check(picture.progress===1 && picture.previousNote===null,"sweep finished and released")
                    test.check(!Motion.activeNames.includes("notes.margin"),"settled cue released")
                    test.select(1,"first")
                    test.select(4,"latest")
                    test.check(!face.moving && picture.currentNote.ordinal===4,"rapid switch settles latest")
                    test.select(1,"first")
                    Motion.reduced=true
                    test.check(!face.moving && picture.progress===1,"reduced motion mid-sweep")
                    test.select(2,"second")
                    test.check(!face.moving && picture.currentNote.ordinal===2,"reduced selection")
                    Motion.reduced=false
                    test.select(3,"third")
                    face.visible=false
                    test.check(!face.moving && picture.progress===1,"hidden settles")
                    face.visible=true
                    test.select(4,"fourth")
                    test.note=null
                    test.check(!face.moving && picture.currentNote===null,"clear while moving")
                    test.select(2,"second")
                    test.select(3,"third")
                    test.check(face.moving,"active before unload")
                    loader.active=false
                    break
                case 3:
                    test.check(loader.item===null && !Motion.activeNames.includes("notes.margin"),"unload releases cue")
                    loader.active=true
                    test.check(!loader.item.moving && loader.item.children[0].currentNote.ordinal===3,"rebuild at selected entry")
                    console.info("NOTES_PASS", test.checks)
                    Qt.quit()
                    break
                }
                test.stage++
            } catch (e) { console.error(e); Qt.exit(1) }
        }
    }
    Timer { running:true; interval:5000
        onTriggered:{console.error("Timed out at stage",test.stage,"checks",test.checks,"progress",loader.item?.children[0].progress); Qt.exit(1)} }
}
