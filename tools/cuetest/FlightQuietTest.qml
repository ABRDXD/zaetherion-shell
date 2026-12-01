import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.adapters.fixture
import qs.core.client
import qs.view.cues
import qs.view.shell

// A room switch flies the camera through the orbit, which is not interactive meanwhile: its zoom-to-enter chip must
// not be worked out for nobody to see (it ran over every room and system each frame of the dive; Z247 frame work).
// Offscreen, on the fixture: during a Home → Codex flight, sampled every frame, the orbit exists and dives past the
// enter threshold (camS ≥ 1.3, so the check isn't vacuous) while enterCandidate stays null; and the orbit rings, rebuilt
// every frame while the tilt swings, ask for the plain geometry renderer then and the curve renderer at rest.
Scope {
    id: root
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail ?? {})); }
    function after(ms, fn) {
        const timer = Qt.createQmlObject("import QtQuick; Timer {}", root);
        timer.interval = ms;
        timer.triggered.connect(() => { timer.destroy(); fn(); });
        timer.start();
    }
    CoreClient { id: core }
    FixtureAdapter { id: fixture }
    ShellContext { id: context; panelOpen: true; core: core }
    property real deepest: 0
    property int seen: 0
    property var leaked: null
    property var rendererSeen: ({})
    // The rings' Shape: the only child with a `swinging` flag.
    function rings(item) {
        for (const c of item?.children ?? []) {
            if (c.swinging !== undefined) return c;
            const deeper = rings(c);
            if (deeper) return deeper;
        }
        return null;
    }
    FloatingWindow {
        id: window
        implicitWidth: 1120; implicitHeight: 760; visible: true
        Shell { id: dashboard; anchors.fill: parent; host: fixture; shell: context; core: core }
        FrameAnimation {
            id: sampler
            running: false
            onTriggered: {
                const orbit = dashboard.orbit;
                if (!orbit) return;
                root.seen++;
                root.deepest = Math.max(root.deepest, orbit.camS);
                const r = root.rings(orbit);
                if (r) root.rendererSeen[(r.swinging ? "swing:" : "rest:") + r.preferredRendererType] = true;
                if (orbit.enterCandidate !== null && !orbit.interactive && root.leaked === null)
                    root.leaked = { camS: orbit.camS, id: orbit.enterCandidate.id };
            }
        }
    }
    Component.onCompleted: after(800, () => {
        sampler.running = true;
        dashboard.navigate("codex");
        after(2500, () => {
            sampler.running = false;
            check("flight.dives", root.seen > 5 && root.deepest >= 1.3, { seen: root.seen, deepest: root.deepest });
            check("flight.enter.quiet", root.leaked === null, root.leaked);
            const kinds = Object.keys(root.rendererSeen);
            check("flight.rings.geometry", kinds.includes("swing:" + Shape.GeometryRenderer)
                && !kinds.includes("swing:" + Shape.CurveRenderer), kinds);
            console.log("CUE_DONE");
            Qt.exit(0);
        });
    })
}
