import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.view.shell
import qs.view.ui

// Audit G4: in the Angular Cut, a notice's arrival and departure move width and height on one plan, so the outline
// lands in one piece (they landed 64–80 ms apart). Frames are logged while each move runs. Synthetic items only.
ShellRoot {
    id: root
    property var frames: []
    property bool recording: false
    function check(ok: bool, name: string): void {
        console.log((ok ? "ISLAND_PASS " : "ISLAND_FAIL ") + name);
    }
    // When each axis last changed, relative to the move's start (ms).
    function landings(): var {
        let w = 0, h = 0;
        for (let i = 1; i < frames.length; i++) {
            if (frames[i].w !== frames[i - 1].w) w = frames[i].t - frames[0].t;
            if (frames[i].h !== frames[i - 1].h) h = frames[i].t - frames[0].t;
        }
        return { w, h };
    }
    function record(): void { frames = [{ t: Date.now(), w: island.width, h: island.height }]; recording = true; }

    FixtureAdapter { id: fixture }
    Component.onCompleted: Design.source = fixture.palette
    Component.onDestruction: Design.source = null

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
        interval: 700
        repeat: true
        running: true
        onTriggered: {
            switch (root.step++) {
            case 0:
                root.check(island.cutGeometry && island.width === 800 && island.height === 56, "angular cut at rest");
                root.record();
                fixture.notifications.items = [{ id: "a", time: 1, appName: "DEMO APP", summary: "Synthetic a",
                    body: "Synthetic line", urgency: "critical" }];
                break;
            case 1: {
                root.recording = false;
                const land = root.landings();
                console.log("arrival lands", JSON.stringify(land));
                root.check(island.height > 36 && land.w > 0 && Math.abs(land.w - land.h) <= 20, "arrival lands in one piece");
                root.record();
                fixture.notifications.items = [];
                break;
            }
            case 2: {
                root.recording = false;
                const land = root.landings();
                console.log("departure lands", JSON.stringify(land));
                root.check(island.height === 56 && land.w > 0 && Math.abs(land.w - land.h) <= 20, "departure lands in one piece");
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
