pragma Singleton
import qs.view.contract
import qs.view.shell
import qs.view.cues
import QtQuick
import Quickshell
import "Contrast.js" as Contrast
import "Derive.js" as Derive

Singleton {
    id: root
    // Z146: the desktop's form, "angular" or "fluid". Only the island (FARTland) reads it so far; FART stays
    // Angular until FART // Fluid is designed.
    property string form: "angular"
    readonly property bool fluid: form === "fluid"
    // Fluid corner radii: small parts, plates and the island's lower corners.
    readonly property int roundSmall: 6
    readonly property int roundPlate: 10
    readonly property int roundIsland: 14
    // Fluid: the concave curve where the island's sides meet the screen edge.
    readonly property int roundEar: 8
    // Fluid's island icons: "fill" (solid rounded glyphs), "thin" (light rounded outlines) or "plain".
    property string fluidIcons: "fill"
    readonly property real iconFill: fluid && fluidIcons === "fill" ? 1 : 0
    readonly property int iconWeight: fluid && fluidIcons === "thin" ? 300 : 400
    // The entry file injects the host palette once; until then every token uses its fallback.
    property PaletteDomain source: null
    // A copy, refreshed on change, so tokens never re-evaluate against a palette being destroyed.
    property var theme: ({ colors: {} })
    // The core selection overrides host colours; fixtures without a core retain their source.
    property var selection: null
    // ATGCL, auto-generated colours (owner, 25 Nov; the view's preference ViewState.generatedColours, Settings ›
    // Palette): every surface, line and text role derived from the palette's background and accent (Derive.js). Its
    // other roles (status colours, the island's own fill) stay as the palette gives them.
    readonly property bool generated: ViewState.generatedColours
    readonly property var chosen: selection ?? theme.colors
    readonly property var palette: generated
        ? Object.assign({}, chosen, Derive.asPalette(Derive.derive(String(chosen.background ?? "#000000"),
                                                                   String(chosen.accent ?? "#ffffff"))))
        : chosen
    function refresh() {
        if (source) theme = { colors: source.colors ?? {}, opacity: source.opacity, radius: source.radius, blur: source.blur, mono: source.monoFamily };
    }
    // Assigned, not bound: bindings would re-run against a dying context at shutdown.
    onSourceChanged: { sourceChanges.target = source; refresh(); }
    property Connections sourceChanges: Connections {
        id: sourceChanges
        target: null
        function onColorsChanged() { root.refresh(); }
        function onOpacityChanged() { root.refresh(); }
        function onRadiusChanged() { root.refresh(); }
        function onBlurChanged() { root.refresh(); }
        function onMonoFamilyChanged() { root.refresh(); }
    }
    // Z247: a new palette blends in from the one showing over a verb duration, instead of every colour jumping in
    // one frame (the settings tabs' colour tweens are the bar). The tokens read `shown`; `palette` is the target.
    property var fromPalette: ({})
    property var shown: ({})  // assigned, never bound: a blend writes it
    function colourish(v: var): bool { return typeof v === "string" ? /^#[0-9a-f]{3,8}$/i.test(v) : v?.r !== undefined; }
    function sameColours(a: var, b: var): bool {
        return Object.keys(b).every(k => !colourish(b[k]) || (k in a && colourish(a[k]) && Qt.colorEqual(a[k], b[k])));
    }
    function mix(a: var, b: var, t: real): color {
        const p = Qt.lighter(a, 1), q = Qt.lighter(b, 1);
        return Qt.rgba(p.r + (q.r - p.r) * t, p.g + (q.g - p.g) * t, p.b + (q.b - p.b) * t, p.a + (q.a - p.a) * t);
    }
    function blend(a: var, b: var, t: real): var {
        const out = {};
        for (const k in b)
            out[k] = t < 1 && colourish(b[k]) && colourish(a[k]) ? mix(a[k], b[k], t) : b[k];
        return out;
    }
    Component.onCompleted: if (Object.keys(shown).length === 0) shown = palette
    onPaletteChanged: {
        const was = shown;
        if (Object.keys(was).length === 0 || sameColours(was, palette)) { shown = palette; return; }
        fromPalette = was;
        paletteShift.target += 1;
        if (!paletteShift.run.running) shown = palette;
    }
    // scale: a whole-screen change's travel, open for Astra to retune
    property Glide paletteShift: Glide { pixels: 240; fluid: root.fluid; name: "design.palette" }
    readonly property real paletteT: paletteShift.target === paletteShift.start ? 1
        : Math.max(0, Math.min(1, (paletteShift.value - paletteShift.start) / (paletteShift.target - paletteShift.start)))
    onPaletteTChanged: if (paletteShift.run.running) shown = paletteT >= 1 ? palette : blend(fromPalette, palette, paletteT)
    property Connections paletteLanded: Connections {
        target: root.paletteShift.run
        function onRunningChanged() { if (!root.paletteShift.run.running) root.shown = root.palette; }
    }
    // Built-in palette: DMS's Amoled Black theme, black flavour, white accent (owner, 12 November 2026). A host
    // palette overrides any role. The theme's raised surface is also black, so hover is derived from it.
    readonly property color background: shown.background ?? "#000000"
    readonly property color surface: shown.surface ?? "#000000"
    readonly property color hover: shown.surfaceRaised && !Qt.colorEqual(shown.surfaceRaised, surface)
        ? shown.surfaceRaised : Qt.tint(surface, Qt.alpha(ink, 0.10))
    readonly property color ink: shown.text ?? "#e6f0ff"
    readonly property color muted: shown.textMuted ?? "#999999"
    readonly property color faint: shown.textFaint ?? "#999999"
    readonly property color line: shown.line ?? "#555555"
    readonly property color accent: shown.accent ?? "#ffffff"
    // Carry's edge rides in the palette's accent (Z247).
    property Binding edgeColour: Binding { target: Motion; property: "edgeColor"; value: root.accent }
    readonly property color warm: shown.warm ?? "#ffcc00"
    readonly property color warning: warm
    readonly property color danger: shown.danger ?? "#dd0000"
    readonly property color recording: danger
    readonly property color selected: shown.highlight ?? ink
    readonly property color mediaAccent: shown.highlight ?? ink
    readonly property color calendarAccent: shown.warm ?? ink
    readonly property color buttonSurface: shown.surface ?? "transparent"
    readonly property color portraitText: shown.text ?? "#ffffff"
    readonly property color portraitDetail: shown.textMuted ?? "#999999"
    readonly property color success: shown.success ?? accent
    readonly property color islandFill: shown.islandBackground ?? darkestIslandRole(shown)
    // Astrophysical colours (Z196): physical constants, not theme roles, so they stay the same on every palette.
    // Stars by spectral class, hottest first (blackbody tints O B A F G K M); the launcher colours a result by rank.
    readonly property var spectral: ["#9bb0ff", "#aabfff", "#cad7ff", "#f8f7ff", "#fff4ea", "#ffd2a1", "#ff9f6b"]
    readonly property color pulsar: "#cba6f7"   // FART verbs
    readonly property color comet: "#94e2d5"    // `>cmd`
    readonly property color nebula: "#f5c2e7"   // `?term`
    readonly property color binary: "#f9e2af"   // sums and conversions
    readonly property color asteroid: "#d9b48a" // files (DMS's engine, Z197)
    readonly property color moon: "#dfe7f2"     // DMS settings
    readonly property color quasar: "#7dd3fc"   // DMS plugins
    readonly property color satellite: "#a6e3a1" // clipboard entries
    // The cold far system (Z199): workspaces seen edge-on, and the launcher's planets. Restrained on purpose.
    readonly property color voidFill: "#020406"   // the island's dark while a cold scene shows
    readonly property color coldStar: "#cfe3ff"
    readonly property color coldCore: "#f4f8ff"
    readonly property color coldRim: "#b9cfe6"    // a planet's lit crescent
    readonly property color coldBody: "#05080b"   // a planet's night side
    readonly property color coldLine: "#1b2a33"   // orbits, the scale
    readonly property color coldInk: "#8fa6b4"    // the readout
    readonly property color atmosphere: "#6fb7d6" // a planet's thin air, lit by the disc (Fluid Timers)
    function starColor(rank: int): color { return spectral[Math.max(0, Math.min(rank, spectral.length - 1))]; }

    function linearChannel(value: real): real {
        return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
    }

    // The one contrast rule (audit S2, view/ui/Contrast.js), mirroring the core's 4.5:1 lift.
    function contrast(a: color, b: color): real { return Contrast.contrast(a, b); }
    // `fg` as it is when it reads on every ground (one colour or a list); else moved the least way that does.
    function readable(fg: color, grounds: var): color { return Contrast.readable(fg, grounds); }
    // Of two inks (by default the palette's background and ink), the one that reads on `ground`, lifted if needed.
    function inkOn(ground: color, dark: var, light: var): color {
        return Contrast.inkOn(ground, dark ?? background, light ?? ink);
    }
    readonly property color onAccent: inkOn(accent)

    // The state rule (POLISH_PLAN P3.1, audit G3 / S1): one way every control answers the pointer and the keyboard.
    // `stateOf` names the one state that shows, highest first: disabled (no reaction), drag, press, focus, hover,
    // rest. `reach` is how far a state takes the control's fill (Angular: its wipe; Fluid: its tint toward
    // `hover`); a control shows the furthest of its live states, and focus adds the one focus mark: a line in
    // `focusColor`, `focusMark.angular` / `.fluid` px wide by the part's own form. These are today's values: hover and press go all the way, focus draws only the mark. Astra
    // tunes them. A part's `previewState` forces a state for the catalogue (Qt won't let a test set `hovered`).
    readonly property var reach: ({ rest: 0, hover: 1, focus: 0, press: 1, drag: 1 })
    readonly property var focusMark: ({ angular: 1, fluid: 2 })
    // A press answers in the hand: Angular controls sink by `pressNudge` px (their old 1 px), Fluid ones settle
    // to `pressScale`; both on Motion.pressIn going down and pressOut coming back. Astra tunes them.
    readonly property real pressNudge: 1
    readonly property real pressScale: 0.97
    readonly property color focusColor: ink
    function liveStates(control: var): var {
        if (!control) return [];
        const preview = control.previewState ?? "";
        if (preview) return preview === "rest" ? [] : [preview];
        if (control.enabled === false) return ["disabled"];
        const live = [];
        if (control.dragging === true) live.push("drag");
        if (control.down === true || control.pressed === true) live.push("press");
        if (control.activeFocus === true) live.push("focus");
        if (control.hovered === true) live.push("hover");
        return live;
    }
    function stateOf(control: var): string { return liveStates(control)[0] ?? "rest"; }
    function reachOf(control: var): real {
        return liveStates(control).reduce((most, state) => Math.max(most, reach[state] ?? 0), 0);
    }
    function focused(control: var): bool { return liveStates(control).includes("focus"); }

    // Without the core's island colour: the darkest blue role, else the darkest role, that the ink reads on (audit
    // F21: on light palettes the darkest role was the text itself, and the clock vanished).
    function darkestIslandRole(colors: var): color {
        let darkest = background;
        let darkestBlue = null;
        let low = Infinity;
        let lowBlue = Infinity;
        for (const value of Object.values(colors)) {
            if (!colourish(value)) continue; // a palette may carry textures too (grain, relief)
            const candidate = Qt.color(value);
            if (Contrast.contrast(candidate, ink) < Contrast.TEXT_CONTRAST) continue;
            const luminance = 0.2126 * linearChannel(candidate.r)
                            + 0.7152 * linearChannel(candidate.g)
                            + 0.0722 * linearChannel(candidate.b);
            const hue = candidate.hslHue * 360;
            if (luminance < low) {
                darkest = candidate;
                low = luminance;
            }
            // The blue sector used in the approved study, excluding neutral colours.
            if (hue >= 195 && hue <= 260 && luminance < lowBlue) {
                darkestBlue = candidate;
                lowBlue = luminance;
            }
        }
        return darkestBlue ?? darkest;
    }

    readonly property real panelOpacity: theme.opacity ?? 0.94
    // The palette's grain (Sumi: the lock's toned 0.14), laid over the panel and the bare desktop by PaletteGrain.
    readonly property real grain: Math.max(0, Math.min(0.3, Number(shown.grain ?? 0) || 0)) // scale: palette_catalog's grain ceiling
    // The palette's relief (Sumi: 1): surfaces stand up as the lock's keys do, lit at the top and dark at the foot, with
    // a hard shadow under them (Plane, FFrame), and the edges darken as the lock's vignette (PaletteFinish).
    readonly property real relief: Math.max(0, Math.min(1, Number(shown.relief ?? 0) || 0))
    // A raised surface's top and foot: the key's 3d3d3d → 1b1b1b, as a tint of any fill.
    function raisedTop(fill: color): color { return Qt.tint(fill, Qt.alpha("#ffffff", 0.18 * relief)); } // scale: the key's lit top
    function raisedFoot(fill: color): color { return Qt.tint(fill, Qt.alpha("#000000", 0.38 * relief)); } // scale: the key's dark foot
    // Depth, the three kinds together (owner: "COMBINE A B AND C"): a raised surface is a slab `slab` thick (its edge
    // the fill in shadow), it throws a soft shadow `lift` below it that slides away from the pointer as if the light
    // were in the hand (`lean`), and the room itself turns toward the pointer (Shell). The Orbit stays as it is.
    readonly property real slab: 8 * relief // scale: the deck key's thickness
    readonly property real lift: 18 * relief // scale: how far the soft shadow falls
    function edgeOf(fill: color): color { return Qt.tint(fill, Qt.alpha("#000000", 0.62)); } // scale: the key's side in shade
    // Where the pointer leans the room, −1…1 each way; 0 at rest (Shell sets it while a room shows).
    property point lean: Qt.point(0, 0)
    // The pointer in window coordinates and how far the panels follow it, 0…1 (Shell eases both): every raised Plane
    // turns toward the pointer on its own (owner: "what if each panel tilted differently instead of one tilt").
    property point pointer: Qt.point(0, 0)
    property real tilt: 0
    readonly property real tiltReach: 600 // scale: the pointer's pull reaches about a third of the screen
    readonly property real tiltMost: 14 // scale: degrees, a small panel's furthest turn
    readonly property int radiusPanel: theme.radius ?? 24
    readonly property bool blur: theme.blur ?? false
    readonly property int radiusSmall: 0
    readonly property int radiusControl: 1
    readonly property int radiusCard: 2
    readonly property int smallIcon: 13
    readonly property int statusIcon: 20
    // Reading first type scale (MONTAGE.md §2). Rooms use these tokens only; tests/test_layout.py enforces it.
    readonly property int caption: 12
    readonly property int body: 16
    readonly property int control: 15
    readonly property int readout: 26
    readonly property int figure: 34 // secondary numerals and the logo
    readonly property int headline: 42
    readonly property int display: 72 // primary numerals
    readonly property string sans: "Roboto Condensed"
    readonly property string mono: theme.mono ?? "JetBrainsMono Nerd Font"
    readonly property bool geometric: Config.options.appearance.geometric
    readonly property bool italic: Config.options.appearance.fonts.italicMain
    // The one angle family: −12° shear and its 78° perpendicular. No other angle in rooms.
    readonly property real shear: -0.21255656 // tan(-12 degrees)
    readonly property real slope: 4.70463011 // tan(78 degrees)
    readonly property int baseline: 4
    readonly property int minHit: 24
}
