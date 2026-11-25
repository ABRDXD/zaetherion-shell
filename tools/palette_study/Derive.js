// A study, not wired into Design (audit F21, docs/studies/palette-derivation/README.md): every surface and line
// colour derived in OKLCH from just the background and the accent, as Linear derives its themes. Today these come
// from the host's named roles, and light palettes break where a host's names don't mean what ours do.
//
// Plain JavaScript with no Qt, so Node runs it (tests/test_palette_derive.py) and the study's renderer feeds its
// output to the catalogue (tools/palette_study/render.py). Load after view/ui/Contrast.js (its `contrast`,
// `readable`), as the test does; in QML it would be `.import "Contrast.js" as Contrast`.

// The study's knobs, every one a choice for Astra: lightness steps (OKLCH L, 0–1) away from the background, toward
// white on a dark ground and toward black on a light one; the accent's share in the neutral surfaces' hue; the
// targets each role is searched to.
var STEPS = {
    surface: 0.045,        // a panel on the background
    surfaceRaised: 0.09,   // a raised panel; also Design.hover (it reads `surfaceRaised`)
    surfaceFloor: 1.10,    // …but at least this contrast with the background: near black, OKLCH's first steps
    raisedFloor: 1.22,     //    round to black in 8 bits (the built-in Amoled Black would lose every surface)
    hoverTint: 0.10,       // how much accent a hovered row takes (OKLab mix), on `surface`
    neutralChroma: 0.012,  // the chroma a grey background's surfaces take on, in the accent's hue
    accentPull: 0.35,      // how far a surface leans to the accent when the background has little hue
    lineContrast: 3.0,     // a line against the background: WCAG 1.4.11's 3:1 for parts of a control
    textContrast: 4.5,     // every text role, on every surface it sits on
    mutedShare: 0.55,      // muted text, between the text's lightness and the background's
    faintShare: 0.30       // faint text (ours is the *quieter second* line, between text and muted)
};

// sRGB ↔ OKLab (Björn Ottosson, 2020).
function toLinear(v) { return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); }
function toGamma(v) { return v <= 0.0031308 ? v * 12.92 : 1.055 * Math.pow(v, 1 / 2.4) - 0.055; }

function hexToRgb(hex) {
    var h = hex.charAt(0) === "#" ? hex.slice(1) : hex;
    if (h.length === 8) h = h.slice(2);
    return [0, 2, 4].map(function (i) { return parseInt(h.substr(i, 2), 16) / 255; });
}

function rgbToHex(rgb) {
    return "#" + rgb.map(function (v) {
        var n = Math.round(Math.max(0, Math.min(1, v)) * 255);
        return (n < 16 ? "0" : "") + n.toString(16);
    }).join("");
}

function oklab(hex) {
    var c = hexToRgb(hex).map(toLinear);
    var l = Math.cbrt(0.4122214708 * c[0] + 0.5363325363 * c[1] + 0.0514459929 * c[2]);
    var m = Math.cbrt(0.2119034982 * c[0] + 0.6806995451 * c[1] + 0.1073969566 * c[2]);
    var s = Math.cbrt(0.0883024619 * c[0] + 0.2817188376 * c[1] + 0.6299787005 * c[2]);
    return [0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s];
}

function rgbOfLab(lab) {
    var l = Math.pow(lab[0] + 0.3963377774 * lab[1] + 0.2158037573 * lab[2], 3);
    var m = Math.pow(lab[0] - 0.1055613458 * lab[1] - 0.0638541728 * lab[2], 3);
    var s = Math.pow(lab[0] - 0.0894841775 * lab[1] - 1.2914855480 * lab[2], 3);
    return [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s];
}

function inGamut(rgb) { return rgb.every(function (v) { return v >= -1e-4 && v <= 1 + 1e-4; }); }

function oklch(hex) {
    var lab = oklab(hex);
    var h = Math.atan2(lab[2], lab[1]) * 180 / Math.PI;
    return { l: lab[0], c: Math.hypot(lab[1], lab[2]), h: h < 0 ? h + 360 : h };
}

// OKLCH → "#rrggbb", lowering chroma (keeping lightness and hue) until it fits sRGB.
function fromOklch(l, c, h) {
    l = Math.max(0, Math.min(1, l));
    var rad = h * Math.PI / 180, chroma = Math.max(0, c);
    for (var i = 0; i < 40; i++) {
        var rgb = rgbOfLab([l, chroma * Math.cos(rad), chroma * Math.sin(rad)]).map(toGamma);
        if (inGamut(rgb) || chroma < 1e-4) return rgbToHex(rgb);
        chroma *= 0.9;
    }
    return rgbToHex(rgbOfLab([l, 0, 0]).map(toGamma));
}

// a + (b − a)·t in OKLab: a perceptual mix.
function mix(a, b, t) {
    var x = oklab(a), y = oklab(b);
    return rgbToHex(rgbOfLab([0, 1, 2].map(function (i) { return x[i] + (y[i] - x[i]) * t; })).map(toGamma));
}

// The hue and chroma a neutral takes: the background's own, leaning toward the accent (a straight line in OKLab's
// a–b plane, so a warm ground greys toward a cool accent rather than turning green) the less hue the ground has.
function neutralOf(background, accent) {
    var g = oklab(background), x = oklab(accent), xc = Math.hypot(x[1], x[2]) || 1;
    var gc = Math.hypot(g[1], g[2]);
    var pull = STEPS.accentPull * Math.max(0, 1 - gc / 0.04);
    var toward = xc >= 0.005 ? STEPS.neutralChroma / xc : 0;  // a grey accent pulls toward grey
    var a = g[1] + (x[1] * toward - g[1]) * pull;
    var b = g[2] + (x[2] * toward - g[2]) * pull;
    var h = Math.atan2(b, a) * 180 / Math.PI;
    // A grey ground takes the accent's hue, unless the accent is grey too (white on black stays grey).
    var tinted = gc < 0.005 && xc >= 0.005 ? STEPS.neutralChroma : 0;
    return { c: Math.max(Math.hypot(a, b), tinted), h: h < 0 ? h + 360 : h };
}

// The first lightness from `from` along `dir` (in 0.005 steps) where `fits(hex)` holds, else the far end.
function search(from, dir, chroma, hue, fits) {
    for (var l = from; l >= 0 && l <= 1; l += dir * 0.005) {
        var hex = fromOklch(l, chroma, hue);
        if (fits(hex)) return hex;
    }
    return fromOklch(dir > 0 ? 1 : 0, 0, hue);
}

function worst(fg, grounds) {
    return Math.min.apply(null, grounds.map(function (g) { return contrast(fg, g); }));
}

// The roles Design reads, from a background and an accent ("#rrggbb"). Status colours (warm, danger, success)
// stay the host's: hue carries meaning there. `textOnSelected` and `textOnHover` are what a part would draw on
// those fills (Design.readable / inkOn).
function derive(background, accent) {
    var bg = oklch(background), ac = oklch(accent);
    var dark = bg.l < 0.6, dir = dark ? 1 : -1;
    var neutral = neutralOf(background, accent);
    var hue = bg.c < 0.005 ? ac.h : neutral.h, chroma = neutral.c;
    var atLeast = function (ratio) { return function (hex) { return contrast(hex, background) >= ratio; }; };
    var surface = search(bg.l + dir * STEPS.surface, dir, chroma, hue, atLeast(STEPS.surfaceFloor));
    var further = function (a, b) { return dark ? Math.max(a, b) : Math.min(a, b); };
    var raised = search(further(bg.l + dir * STEPS.surfaceRaised, oklch(surface).l + dir * 0.02), dir, chroma, hue,
                        atLeast(STEPS.raisedFloor));
    var grounds = [background, surface, raised];
    var line = search(oklch(raised).l + dir * 0.02, dir, chroma, hue, atLeast(STEPS.lineContrast));
    // Text: from the far end, kept a little off pure white or black, then held at 4.5:1 on every surface.
    var textL = dark ? 0.94 : 0.26;
    var text = readable(fromOklch(textL, Math.min(chroma, 0.02), hue), grounds);
    var tl = oklch(text).l;
    var tone = function (share) {
        var wanted = fromOklch(tl + (bg.l - tl) * share, Math.min(chroma * 1.5, 0.03), hue);
        return readable(wanted, grounds);
    };
    var textMuted = tone(STEPS.mutedShare), textFaint = tone(STEPS.faintShare);
    // Selected (a primary button, a chosen tab): the accent, its lightness moved until the background reads on it.
    var selected = worst(background, [accent]) >= STEPS.textContrast ? fromOklch(ac.l, ac.c, ac.h)
        : search(ac.l, dark ? 1 : -1, ac.c, ac.h,
                 function (hex) { return contrast(background, hex) >= STEPS.textContrast; });
    var hover = mix(surface, selected, STEPS.hoverTint);
    return {
        background: rgbToHex(hexToRgb(background)), accent: rgbToHex(hexToRgb(accent)), dark: dark,
        surface: surface, surfaceRaised: raised, line: line, hover: hover, selected: selected,
        text: text, textMuted: textMuted, textFaint: textFaint,
        textOnSelected: readable(background, [selected]), textOnHover: readable(text, [hover])
    };
}

// The same roles under the catalogue's names (tools/catalogue.py PALETTES): `highlight` is Design.selected.
function asPalette(derived, status) {
    var out = { background: derived.background, surface: derived.surface, surfaceRaised: derived.surfaceRaised,
                text: derived.text, textMuted: derived.textMuted, textFaint: derived.textFaint, line: derived.line,
                accent: derived.accent, highlight: derived.selected };
    for (var k in status || {}) out[k] = status[k];
    return out;
}

if (typeof module !== "undefined")
    module.exports = { STEPS: STEPS, oklab: oklab, oklch: oklch, fromOklch: fromOklch, mix: mix, derive: derive,
                       asPalette: asPalette };
