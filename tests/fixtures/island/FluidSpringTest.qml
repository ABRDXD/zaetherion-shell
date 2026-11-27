import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.view.shell
import qs.view.ui
import qs.view.cues

// Audit G4 / P3.2: in Fluid the island springs (Motion's flow role), so a move that starts or turns back begins
// from the speed it has, not at a curve's top speed: the first frame of a departure isn't its fastest (the curve's
// was, a snap). Frames are logged while each move runs. Synthetic items only.
ShellRoot {
    id: root
    property var frames: []
    property bool recording: false
    function check(ok: bool, name: string): void {
        console.log((ok ? "ISLAND_PASS " : "ISLAND_FAIL ") + name);
    }
    // The width's speed on the move's first moving frame, against its top speed (px/ms).
    function speeds(): var {
        const v = [];
        for (let i = 1; i < frames.length; i++)
            if (frames[i].w !== frames[i - 1].w) v.push(Math.abs(frames[i].w - frames[i - 1].w) / Math.max(1, frames[i].t - frames[i - 1].t));
        // `rises`: the move speeds up after its first moving frame. A snap starts at its top speed and only slows,
        // and an average over a later interval of a slowing move is never higher than an earlier one, so a snap
        // can't rise however the frames fall. A ratio to the top speed (first < 0.6 × top) flaked under load: a late
        // first frame averages more of the ease-in (27 Nov, 0.62 in one full-suite run of three).
        return { first: v[0] ?? 0, top: Math.max(0, ...v), rises: v.length > 1 && v[0] < Math.max(...v.slice(1, 4)) };
    }
    function record(): void { frames = [{ t: Date.now(), w: island.width, h: island.height }]; recording = true; }

    FixtureAdapter { id: fixture }
    // Slowed 4× (the spring honours the time scale), so each move spans many frames and its first frame is clear.
    Component.onCompleted: { Design.source = fixture.palette; Design.form = "fluid"; Motion.timeScale = 4; }
    Component.onDestruction: { Motion.timeScale = 1; Design.source = null; }

    FloatingWindow {
        implicitWidth: 920
        implicitHeight: 300
        Item {
            id: scene
            anchors.fill: parent
            IslandSurface {
                id: island
                host: fixture
                motionLevel: "all"
                pointerInside: false
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
    FrameAnimation {
        running: root.recording
        onTriggered: root.frames.push({ t: Date.now(), w: island.width, h: island.height })
    }

    property int step: 0
    Timer {
        interval: 2400
        repeat: true
        running: true
        onTriggered: {
            switch (root.step++) {
            case 0:
                root.check(!island.cutGeometry && Design.fluid, "fluid at rest");
                root.record();
                fixture.notifications.items = [{ id: "a", time: 1, appName: "DEMO APP", summary: "Synthetic a",
                    body: "Synthetic line", urgency: "critical" }];
                break;
            case 1: {
                root.recording = false;
                const v = root.speeds();
                console.log("arrival speeds", JSON.stringify(v));
                root.check(island.height > 36 && v.top > 0 && v.rises, "arrival eases in from rest");
                root.record();
                fixture.notifications.items = [];
                break;
            }
            case 2: {
                root.recording = false;
                const v = root.speeds();
                console.log("departure speeds", JSON.stringify(v));
                root.check(Math.abs(island.height - 36) < 1 && v.top > 0 && v.rises, "departure eases in from rest");
                running = false;
                scene.grabToImage(result => {
                    root.check(result.saveToFile(Quickshell.env("ISLAND_FRAME_SHOT")), "offscreen capture");
                    Qt.quit();
                });
                break;
            }
            }
        }
    }
}
