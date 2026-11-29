import QtQuick
import Quickshell
import qs.view.contract
import qs.view.cues
import qs.view.ui
import qs.view.widgets

// The desktop music widget (Z245) on the desktop stage: present with a player, its leases, its lyric sweep.
Scope {
    id: test
    property bool failed: false
    function check(ok, what) {
        if (!ok) failed = true
        console.log(ok ? "CUE_PASS" : "CUE_FAIL", what)
    }
    MediaDomain { id: media; available: true; active: null; spectrum: [0.5, 0.8, 0.2] }
    LyricsDomain {
        id: lyrics
        available: true
        status: "ok"; trackKey: "t"; currentKey: "t"
        lines: [{ time: 0, text: "one" }, { time: 10, text: "two" }, { time: 20, text: "three" }, { time: 30, text: "four" }]
    }
    FloatingWindow {
        visible: true
        implicitWidth: 1920
        implicitHeight: 1080
        DesktopStage { id: stage; anchors.fill: parent; monitor: "eDP-1"; media: media; lyrics: lyrics }
    }
    property int stamps: 0
    // A new sample each call, even within one millisecond.
    function at(seconds) {
        media.position = seconds
        media.positionStamp = Date.now() + (++stamps)
    }
    Timer {
        running: true; interval: 300
        onTriggered: {
            test.check(stage.music === null && !media.holds("position"), "no.player.no.widget")
            media.active = ({ title: "Instagram", artist: "", artUrl: "", length: 1, playing: false })
            test.check(!stage.isTrack(media.active), "a.short.clip.is.not.music")
            test.check(!stage.isTrack(({ title: "", length: 200, playing: true })), "no.title.is.not.music")
            test.check(stage.isTrack(({ title: "Radio", length: 0, playing: true })), "a.stream.is.music")
            at(1)
            media.active = ({ title: "Low Moon", artist: "Vesper Field", artUrl: "", length: 198, playing: true })
            later.start()
        }
    }
    Timer {
        id: later
        interval: 300
        onTriggered: {
            const music = stage.music
            test.check(music !== null && music.face.available && music.face.title === "Low Moon", "a.player.shows.it")
            test.check(media.holds("position") && media.holds("spectrum") && lyrics.holds("lyrics"), "leases.while.playing")
            test.check(Math.abs(stage.musicRect.width / stage.musicRect.height - 684 / 285) < 0.01
                       && stage.musicRect.y > stage.clockRect.y + stage.clockRect.height, "under.the.clock.at.its.ratio")
            test.check(music.shownLine === 0 && music.cuePosition === 0, "first.line.lands")
            at(10.5)
            test.check(music.shownLine === 1 && music.cuePosition < 1 && music.cuePosition >= 0, "next.line.sweeps")
            at(31)
            test.check(music.shownLine === 3 && music.cuePosition === 3, "a.jump.lands.directly")
            media.active = ({ title: "Low Moon", artist: "Vesper Field", artUrl: "", length: 198, playing: false })
            test.check(!media.holds("spectrum") && media.holds("position") && !music.face.playing, "paused.rests.the.spectrum")
            Motion.reduced = true
            at(5)
            at(10.5)
            test.check(music.cuePosition === 1, "reduced.motion.lands.directly")
            Motion.reduced = false
            media.active = null
            gone.start()
        }
    }
    Timer {
        id: gone
        interval: 200
        onTriggered: {
            test.check(stage.music === null && !media.holds("position") && !lyrics.holds("lyrics"), "player.gone.releases.all")
            console.log("CUE_DONE")
            Qt.quit()
        }
    }
}
