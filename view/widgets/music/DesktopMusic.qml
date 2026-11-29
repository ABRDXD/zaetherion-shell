import QtQuick
import qs.view.contract
import qs.view.cues
import qs.view.rooms
import qs.view.ui

// The desktop music widget (Z245): Astra's MusicFace fed from the host's player and lyrics. Present while a player
// is (DesktopStage loads it then). Leases: position while shown, the spectrum only while playing with motion on,
// lyrics while shown. A new line sweeps in on the face's cue (Angular 400 ms, Fluid 520 ms); a jump, a second line
// during a sweep, or reduced motion lands directly. Paused: the lyric and the time hold and the spectrum rests.
Item {
    id: root
    required property MediaDomain media
    required property LyricsDomain lyrics
    property bool shown: true
    readonly property var player: media.active
    readonly property bool playing: player?.playing === true
    readonly property bool lyricsReady: lyrics.status === "ok" && lyrics.lines.length > 0
        && lyrics.trackKey === lyrics.currentKey
    readonly property var lineTexts: lyricsReady ? lyrics.lines.map(line => line.text || "♪") : []
    property real now: Date.now()
    readonly property real elapsed: playing ? media.position + (now - media.positionStamp) / 1000 : media.position
    readonly property int line: timeline.index
    property int shownLine: -1
    readonly property real cuePosition: shownLine - 1 + sweep.value
    readonly property alias face: face

    implicitWidth: face.implicitWidth
    implicitHeight: face.implicitHeight

    HostLease { domain: root.media; feature: "position"; active: root.shown }
    HostLease { domain: root.media; feature: "spectrum"; active: root.shown && root.playing && !Motion.reduced }
    HostLease { domain: root.lyrics; feature: "lyrics"; active: root.shown }
    LyricsTimeline {
        id: timeline
        active: root.shown && root.lyricsReady
        lines: root.lyrics.lines
        position: root.media.position
        positionStamp: root.media.positionStamp
        playing: root.playing
    }
    Cue {
        id: sweep
        name: "desktop.music.lyric"
        on: true
        scope: root
        enter: Design.fluid ? 520 : 400 // scale: Astra's approved lyric sweep, one per form
    }
    Component.onCompleted: shownLine = line
    onLineChanged: {
        const step = line === shownLine + 1 && !sweep.running;
        shownLine = line;
        if (step)
            sweep.replay();
        else
            sweep.settle();
    }
    // The clock under the cover: once a second while playing and shown.
    Timer {
        interval: 1000
        repeat: true
        running: root.shown && root.playing
        onTriggered: root.now = Date.now()
    }

    MusicFace {
        id: face
        anchors.fill: parent
        available: root.player !== null
        title: root.player?.title ?? ""
        artist: root.player?.artist ?? ""
        artUrl: root.player?.artUrl ?? ""
        hasCover: (root.player?.artUrl ?? "") !== ""
        playing: root.playing
        duration: root.player?.length ?? 0
        elapsed: root.elapsed
        lines: root.lineTexts
        cuePosition: root.lyricsReady ? root.cuePosition : 0
        spectrum: root.media.spectrum
    }
}
