import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.view.strata
import qs.view.ui

// The palette's grain (owner, 6 Dec 2026: "add a grain texture to really sell it"): Design.grain follows the palette
// (Sumi's 0.14, clamped, absent is none), PaletteGrain takes it as its opacity, and it never draws on the software
// renderer (this harness) or in the Fluid form.
Scope {
    id: root
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail ?? {})); }
    FixtureAdapter { id: fixture }
    FloatingWindow {
        implicitWidth: 200; implicitHeight: 200; visible: true // scale: a small stage
        PaletteGrain { id: grain; anchors.fill: parent }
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
        const plain = Object.assign({}, fixture.palette.colors); delete plain.grain;
        fixture.palette.colors = plain;
        Design.refresh();
        check("grain.absent", Design.grain === 0, { grain: Design.grain });
        console.log("CUE_DONE");
        // Quit from the event loop: Qt.quit() during the first load does not end Quickshell.
        Qt.callLater(Qt.quit);
    }
}
