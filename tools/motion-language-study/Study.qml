pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.view.cues
import qs.view.shell
import qs.view.ui
import qs.view.widgets
import qs.view.widgets.music

// The motion language's comparison (Z247, docs/MOTION_LANGUAGE.md): five real surfaces on one desk, one scripted
// minute of use, recorded frame by frame. A notification arrives in the island; the track changes (island and music
// widget); the desk clock's minute turns; three keystrokes refine the launcher's results; the music pauses.
// ML_DIRECTION ("" today, cut, turn, carry), ML_FORM, ML_PALETTE (colours), ML_REDUCED, ML_SLOW (time stretch),
// ML_FPS, ML_OUT (frames dir), ML_COVERS (two image paths). render.py drives it on a hidden desktop.
ShellRoot {
    id: root
    readonly property real slow: Number(Quickshell.env("ML_SLOW") || 1)
    readonly property int fps: Number(Quickshell.env("ML_FPS") || 25)
    readonly property var covers: JSON.parse(Quickshell.env("ML_COVERS") || "[\"\",\"\"]")
    property int frame: 0
    property int track: 0
    property bool playing: true
    property date now: new Date(2026, 11, 1, 17, 59, 0)
    property string typed: ""
    readonly property var tracks: [
        { title: "Low Moon", artist: "Vesper Field" },
        { title: "Glass Harbour", artist: "Nine Tides" }]
    readonly property var apps: [
        { kind: "app", id: "firefox", name: "Firefox", description: "Web browser" },
        { kind: "app", id: "files", name: "Files", description: "File manager" },
        { kind: "app", id: "filezilla", name: "FileZilla", description: "FTP client" },
        { kind: "app", id: "fish", name: "Fish", description: "Shell" },
        { kind: "app", id: "fig", name: "Figma", description: "Design" },
        { kind: "app", id: "kitty", name: "Kitty", description: "Terminal" },
        { kind: "app", id: "krita", name: "Krita", description: "Painting" }]
    readonly property var results: typed === "" ? apps : apps.filter(a => a.name.toLowerCase().startsWith(typed))

    FixtureAdapter { id: fixture }
    Component.onCompleted: {
        Design.form = Quickshell.env("ML_FORM") || "angular";
        const palette = Quickshell.env("ML_PALETTE");
        if (palette) Design.selection = JSON.parse(palette); else Design.source = fixture.palette;
        Motion.language = Quickshell.env("ML_DIRECTION") || "";
        Motion.reduced = Quickshell.env("ML_REDUCED") === "1";
        Motion.timeScale = root.slow;
        const traits = (Quickshell.env("ML_TRAITS") || "").split(",");
        Motion.follow = traits.includes("follow");
        Motion.edge = traits.includes("edge");
        Motion.weight = traits.includes("weight");
        Motion.impact = traits.includes("impact");
        Motion.wind = traits.includes("wind");
        Motion.squash = traits.includes("squash");
        Motion.depth = traits.includes("depth");
        Motion.snap = traits.includes("snap");
        Motion.sound = traits.includes("sound");
        Motion.edgeColor = Design.accent;
        root.play();
    }
    function play(): void {
        fixture.media.active = Object.assign({}, fixture.media.active, root.tracks[root.track],
                                             { artUrl: root.covers[root.track], playing: root.playing });
    }
    // The script, in seconds of real (unstretched) time.
    readonly property var script: [
        [0.5, () => fixture.notifications.items = [{ id: "n1", appName: "CALENDAR", summary: "Physics olympiad mock",
            body: "Starts in 15 minutes · Room 204", urgency: "normal", actions: [{ id: "open", label: "Open" }] }]],
        [2.0, () => fixture.notifications.items = []],
        [2.6, () => { root.track = 1; root.play(); }],
        [3.5, () => root.now = new Date(2026, 11, 1, 18, 0, 0)],
        [4.2, () => root.typed = "f"],
        [4.6, () => root.typed = "fi"],
        [5.0, () => root.typed = "fil"],
        [5.8, () => { root.playing = false; root.play(); }],
        [6.9, () => Qt.quit()]]
    property int next: 0
    // Sounds the shell would play, on the clip's clock (render.py hands them to the page).
    Connections {
        target: Motion
        function onSounded(kind, strength) { if (kind === "tick" || strength >= 3) console.log("ML_SOUND", root.frame / root.fps, kind, strength); }
    }

    FloatingWindow {
        implicitWidth: 1600
        implicitHeight: 900
        visible: true
        color: Design.background
        Item {
            id: desk
            anchors.fill: parent
            Sky { anchors.fill: parent; fluid: Design.fluid }
            IslandSurface {
                host: fixture
                pointerInside: false
                anchors.horizontalCenter: parent.horizontalCenter
                y: 10
            }
            Felt { id: clockFelt; item: clockHolder; fluid: Design.fluid; name: "desk.clock" }
            Felt { id: musicFelt; item: musicHolder; fluid: Design.fluid; name: "desk.music" }
            Felt { id: launcherFelt; item: launcherHolder; fluid: Design.fluid; name: "desk.launcher" }
            Item {
                id: clockHolder
                x: 40; y: 170; width: 640; height: 171; transform: clockFelt.shift
                DesktopClock {
                    width: 780; height: 209
                    scale: 0.82; transformOrigin: Item.TopLeft
                    now: root.now; face: ({ hours: 24 }); fluid: Design.fluid
                }
            }
            Item {
                id: musicHolder
                x: 40; y: 390; width: 560; height: 230; transform: musicFelt.shift
                MusicFace {
                    scale: 0.82; transformOrigin: Item.TopLeft
                    title: root.tracks[root.track].title; artist: root.tracks[root.track].artist
                    lines: ["Past the harbour lights", "Low moon on the water", "Leave a light on the shore"]
                    cuePosition: 1; elapsed: 72; duration: 198
                    spectrum: Array.from({ length: 72 }, (_, i) => 0.25 + 0.6 * Math.abs(Math.sin(i * 0.37)))
                    playing: root.playing; available: true; hasCover: true; artUrl: root.covers[root.track]
                }
            }
            Item {
                id: launcherHolder
                x: 800; y: 180; width: 760; height: 560; transform: launcherFelt.shift
                Rectangle {
                    anchors.fill: parent
                    radius: Design.fluid ? 28 : 0
                    color: Design.islandFill
                    FText {
                        x: 32; y: 24
                        technical: true
                        text: "> " + root.typed + "▍"
                        font.pixelSize: Design.readout
                    }
                    LauncherOrbit {
                        y: 70
                        width: 760; height: 470
                        results: root.results
                        turn: 0
                    }
                }
            }
        }
    }
    // One frame every 1/fps s of real time, which is `slow` times longer on the stretched clock.
    Timer {
        interval: 1000 / root.fps * root.slow
        repeat: true
        running: true
        onTriggered: {
            const t = root.frame / root.fps;
            while (root.next < root.script.length && root.script[root.next][0] <= t)
                root.script[root.next++][1]();
            const n = root.frame++;
            desk.grabToImage(r => r.saveToFile(Quickshell.env("ML_OUT") + "/" + String(n).padStart(4, "0") + ".png"));
        }
    }
}
