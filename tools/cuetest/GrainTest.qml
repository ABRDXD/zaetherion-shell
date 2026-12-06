import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.view.strata
import qs.view.ui

// The palette's textures (owner, 6 Dec 2026: "add a grain texture to really sell it", "more depth"): Design.grain follows the palette
// (Sumi's 0.14, clamped, absent is none), PaletteGrain takes it as its opacity, and it never draws on the software
// renderer (this harness) or in the Fluid form; with relief, opaque planes and frames stand up, lit, and clear ones don't.
Scope {
    id: root
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail ?? {})); }
    FixtureAdapter { id: fixture }
    FloatingWindow {
        implicitWidth: 200; implicitHeight: 200; visible: true // scale: a small stage
        PaletteGrain { id: grain; anchors.fill: parent }
        Plane { id: paper; width: 80; height: 40; role: "paper" } // scale: a small tile
        Plane { id: clear; width: 80; height: 40; role: "clear" } // scale: a small tile
        Plane { id: flat; width: 80; height: 40; role: "paper"; standing: false } // scale: an Orbit tile
        Plane { id: sheet; width: 1040; height: 40; role: "paper" } // scale: a room-wide sheet
        FFrame { id: frame; width: 80; height: 40 } // scale: a small key
        FFrame { id: held; width: 80; height: 40; sunk: true } // scale: a small key, pressed
    }
    Component.onCompleted: {
        Design.source = fixture.palette;
        Design.form = "angular";
        fixture.palette.colors = Object.assign({}, fixture.palette.colors, { grain: 0.14 });
        Design.refresh();
        check("grain.follows", Math.abs(Design.grain - 0.14) < 1e-6 && Math.abs(grain.opacity - 0.14) < 1e-6, { grain: Design.grain, opacity: grain.opacity });
        check("grain.software", !grain.hardware && !grain.visible, { hardware: grain.hardware, visible: grain.visible });
        fixture.palette.colors = Object.assign({}, fixture.palette.colors, { grain: 5 });
        Design.refresh();
        check("grain.clamped", Math.abs(Design.grain - 0.3) < 1e-6, { grain: Design.grain });
        // Relief (owner: "now i want more depth in the UIs"): opaque planes and frames stand up; clear ones don't.
        fixture.palette.colors = Object.assign({}, fixture.palette.colors, { relief: 1 });
        Design.refresh();
        check("relief.raised", Design.relief === 1 && paper.raised && !clear.raised && frame.raised, { relief: Design.relief, paper: paper.raised, clear: clear.raised, frame: frame.raised });
        check("relief.flat", paper.raised && !flat.raised, { flat: flat.raised });
        check("relief.sink", held.sink > 0 && held.sink < Design.slab && frame.sink === 0, { held: held.sink, frame: frame.sink });
        // Each panel turns toward the pointer on its own (owner: "each panel tilted differently"); big ones turn less,
        // the Orbit's don't, and nothing turns while the pointer is away (tilt 0).
        Design.tilt = 1;
        Design.pointer = Qt.point(340, 20); // 300 px right of the small tiles' centres
        const right = paper.turn.x;
        Design.pointer = Qt.point(-260, 20);
        check("tilt.toward", right > 0 && paper.turn.x < 0 && Math.abs(paper.turn.y) < 1e-6, { right: right, left: paper.turn.x });
        Design.pointer = Qt.point(sheet.width / 2 + 300, 20);
        check("tilt.big", sheet.turn.x > 0 && sheet.turn.x < right, { sheet: sheet.turn.x, small: right });
        check("tilt.flat", flat.turn.x === 0 && clear.turn.x === 0, { flat: flat.turn.x, clear: clear.turn.x });
        Design.tilt = 0;
        check("tilt.rest", paper.turn.x === 0 && sheet.turn.x === 0, { paper: paper.turn.x });
        const mid = Qt.color("#808080"); // a surface with room both ways
        check("relief.lit", Design.raisedTop(mid).hslLightness > mid.hslLightness && Design.raisedFoot(mid).hslLightness < mid.hslLightness, { top: String(Design.raisedTop(mid)), foot: String(Design.raisedFoot(mid)) });
        const plain = Object.assign({}, fixture.palette.colors); delete plain.grain; delete plain.relief;
        fixture.palette.colors = plain;
        Design.refresh();
        check("grain.absent", Design.grain === 0, { grain: Design.grain });
        check("relief.absent", Design.relief === 0 && !paper.raised && !frame.raised && held.sink === 0, { relief: Design.relief });
        console.log("CUE_DONE");
        // Quit from the event loop: Qt.quit() during the first load does not end Quickshell.
        Qt.callLater(Qt.quit);
    }
}
