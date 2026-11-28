pragma ComponentBehavior: Bound
import QtQuick
import qs.view.cues

// The host replaces note with an immutable {id, title, body, ordinal, count}
// snapshot, or null for the empty state. Selection and storage belong to the host.
Item {
    id: face
    required property var note
    property bool reducedMotion: Motion.reduced
    readonly property bool moving: sweep.running
    Accessible.role: Accessible.StaticText
    Accessible.name: note ? [note.title, note.body].filter(Boolean).join(". ") : qsTr("No notes")
    implicitWidth: picture.implicitWidth
    implicitHeight: picture.implicitHeight

    function settle() {
        sweep.settle();
        picture.previousNote = null;
    }

    function present() {
        const old = picture.currentNote;
        const next = note ?? null;
        picture.currentNote = next;
        if (old && next && old.id === next.id)
            return;
        const shouldMove = old && next && !moving && !reducedMotion && Motion.live(face);
        settle();
        if (shouldMove) {
            picture.previousNote = old;
            sweep.replay();
        }
    }

    onNoteChanged: if (picture)
        present()
    Component.onCompleted: present()
    onVisibleChanged: if (!visible && moving)
        settle()
    onReducedMotionChanged: if (reducedMotion && moving)
        settle()

    AngularNoteTransition {
        id: picture
        anchors.fill: parent
        progress: sweep.value
    }
    Cue {
        id: sweep
        scope: face
        name: "notes.margin"
        on: true
        enter: Motion.scaled(460) // scale: approved duration from the top tick through release.
        easing: Motion.linear
        onSettled: picture.previousNote = null
    }
}
