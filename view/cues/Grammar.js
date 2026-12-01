.pragma library

// The motion language (Z247, docs/MOTION_LANGUAGE.md): one grammar every surface speaks. Pure: a verb's pose at an
// eased progress, so the parts that animate it (Replace, Arrive, …) and the studies that render it frame by frame
// draw the same thing. Tested under Node (tests/test_grammar.py).
//
// Directions (the owner picks one; "" is the shell before Z247: replacements swap, arrivals fade):
//   cut    a seam crosses the slot: on the house angle (78°) in Angular, upright in Fluid. What is new is behind it.
//   turn   split-flap: content turns over on a hinge, the old away and the new down.
//   carry  the new pushes the old out of its slot from the side it comes from; arrivals travel from their source.
// Forms: Angular cuts (OutQuart in, InCubic out); Fluid rides a spring (a little overshoot, settled at t = 1).
// Every number here is open for Astra to retune.

var DIRECTIONS = ["cut", "turn", "carry"];
var SLANT = Math.tan(12 * Math.PI / 180);   // the house angle: an upright edge leans 12°, to 78°
var NUDGE = 8;                              // px a cut's content drifts with its seam

function clamp(t) { return Math.max(0, Math.min(1, t)); }

// Fluid's spring, normalised to settle at t = 1 (ζ 0.8: about 1.5 % overshoot, under 0.5 % left at the end).
function spring(t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    var zeta = 0.8, w = 6.6, wd = w * Math.sqrt(1 - zeta * zeta);
    return 1 - Math.exp(-zeta * w * t) * (Math.cos(wd * t) + zeta * w / wd * Math.sin(wd * t));
}

// A heavier spring for carry's weight (ζ 0.7: about 4.6 % past rest, under 0.6 % left at the end).
function heavy(t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    var zeta = 0.7, w = 7.4, wd = w * Math.sqrt(1 - zeta * zeta);
    return 1 - Math.exp(-zeta * w * t) * (Math.cos(wd * t) + zeta * w / wd * Math.sin(wd * t));
}

// A surface's response to a jolt (t 0..1 of its run), peaking near 1 and back to exactly 0 at t = 1. Angular: one
// knock. Fluid: a damped wobble.
function felt(fluid, t) {
    if (t <= 0 || t >= 1) return 0;
    if (fluid) return Math.exp(-3.5 * t) * Math.sin(3 * Math.PI * t) / 0.6;
    return Math.pow(1 - t, 3) * Math.sin(Math.PI * t) / 0.3;
}

// Angular's landing with weight: OutBack held to about 4 % past rest (a cut that lands, not a bounce).
function land(t) {
    var s = 1.05, u = t - 1;
    return 1 + (s + 1) * u * u * u + s * u * u;
}

// Time (0..1) to eased progress. Leaving never overshoots: it goes and is gone. `weight` (carry's trait) lands a
// little past rest and settles.
function ease(fluid, departing, t, weight) {
    t = clamp(t);
    if (departing)
        return fluid ? 1 - Math.pow(1 - t, 3) : t * t * t;
    if (weight)
        return fluid ? heavy(t) : land(t);
    return fluid ? spring(t) : 1 - Math.pow(1 - t, 4);
}

function pose() {
    return { dx: 0, dy: 0, opacity: 1, scale: 1, turn: 0, hinge: 0.5, from: 0, to: 1, tilt: 0 };
}

// Replace: `role` "in" (the new value) or "out" (the old one) at time t (0..1 of its run; eased here, since a
// split-flap eases each half on its own). `sense` ±1 is the change's way
// (+1: next track, a rising figure), `axis` "x" or "y", `size` the slot's extent along it in px.
// Window [from, to] is the part of the slot a layer shows, in fractions along the axis (a cut's seam); `tilt` leans it.
function replace(direction, fluid, role, t, sense, axis, size, weight) {
    var p = pose(), incoming = role === "in", s = sense < 0 ? -1 : 1, along = axis === "x" ? "dx" : "dy";
    var heavyCarry = !!weight && direction === "carry";
    var e = ease(fluid, false, t, heavyCarry && incoming);
    if (direction === "cut") {
        // The seam enters on the side the change comes from and crosses to the far side.
        var seam = s > 0 ? 1 - e : e;
        if (incoming) { p.from = s > 0 ? seam : 0; p.to = s > 0 ? 1 : seam; }
        else { p.from = s > 0 ? 0 : seam; p.to = s > 0 ? seam : 1; }
        p[along] = (incoming ? s * (1 - e) : -s * e) * NUDGE;
        p.tilt = fluid ? 0 : 12;
        if (fluid && !incoming) p.opacity = 1 - 0.6 * clamp(e);
    } else if (direction === "turn") {
        // Angular: one flap, the old half-turn then the new (a split-flap). Fluid: the two overlap, softer.
        if (fluid) {
            var k = incoming ? clamp((e - 0.25) / 0.75) : clamp(e / 0.7);
            p.turn = incoming ? -60 * s * (1 - k) : 60 * s * k;
            p.opacity = incoming ? k : 1 - k;
        } else {
            // The old falls away (accelerating), then the new lands; each half on its own curve.
            var half = incoming ? ease(false, false, t * 2 - 1) : ease(false, true, t * 2);
            p.turn = incoming ? -90 * s * (1 - half) : 90 * s * half;
            p.opacity = incoming ? (t >= 0.5 ? 1 : 0) : (t < 0.5 ? 1 : 0);
        }
    } else if (direction === "carry") {
        p[along] = (incoming ? s * (1 - e) : -s * e) * size;
        // Angular travels on the house angle when it moves up or down.
        if (!fluid && axis !== "x") p.dx = -p.dy * SLANT;
        if (fluid) p.opacity = incoming ? Math.min(1, 0.35 + e) : 1 - 0.5 * clamp(e);
        // Weight: the old recedes into the slot and dims as it goes.
        if (heavyCarry && !incoming) { p.scale = 1 - 0.08 * clamp(e); p.opacity = 1 - 0.7 * clamp(e); }
    } else {
        // Today: a swap.
        p.opacity = incoming ? (e > 0 ? 1 : 0) : (e > 0 ? 0 : 1);
    }
    return p;
}

// Arrive (e 0 → 1) and leave (e 1 → 0, on the departing curve): `fromX`, `fromY` point to the source's side (−1..1,
// e.g. 0, −1 for something that comes down from the island), `distance` px it travels from there.
function arrive(direction, fluid, e, fromX, fromY, distance, weight) {
    var p = pose(), away = 1 - e;
    if (direction === "cut") {
        // Revealed from the source's edge: the window grows away from it.
        var vertical = Math.abs(fromY) >= Math.abs(fromX), from = vertical ? fromY : fromX;
        if (from <= 0) { p.from = 0; p.to = clamp(e); } else { p.from = 1 - clamp(e); p.to = 1; }
        p.axis = vertical ? "y" : "x";
        p.dx = fromX * away * NUDGE;
        p.dy = fromY * away * NUDGE;
        p.tilt = fluid ? 0 : 12;
        if (fluid) p.opacity = clamp(e * 1.6);
    } else if (direction === "turn") {
        // Unfolds on a hinge at the source's edge.
        p.hinge = fromY > 0 ? 1 : 0;
        p.turn = (fromY > 0 ? -1 : 1) * 90 * away * (fluid ? 0.75 : 1);
        p.opacity = clamp(e * (fluid ? 1.5 : 3));
    } else if (direction === "carry") {
        p.dx = fromX * away * distance;
        p.dy = fromY * away * distance;
        if (!fluid && fromY !== 0) p.dx -= p.dy * SLANT;
        p.opacity = clamp(e * 2.5);
        if (fluid || weight) p.scale = 0.94 + 0.06 * e;
    } else {
        // Today: Appear's fade (Fluid also rises its 6 px).
        p.opacity = clamp(e);
        if (fluid) p.dy = away * 6;
    }
    return p;
}

// Emphasise, once (t 0..1 of its run, linear time): the thing that wants attention, after it has arrived.
// cut: a bright seam sweeps across (`sweep` 0..1, null when none); turn: one rattle on its hinge; carry: a knock
// towards the person (fromX/fromY as for arrive: it comes on a little further than its rest, then settles).
function emphasise(direction, fluid, t, fromX, fromY) {
    var p = pose(), bump = Math.sin(Math.PI * clamp(t)) * (1 - clamp(t));
    p.sweep = null;
    if (direction === "cut") p.sweep = clamp(t);
    else if (direction === "turn") { p.hinge = fromY > 0 ? 1 : 0; p.turn = (fluid ? 10 : 16) * bump; }
    else if (direction === "carry") { p.dx = -fromX * 10 * bump; p.dy = -fromY * 10 * bump; }
    return p;
}

// Respond: the person's own press, held (0..1). Back on release on the arriving curve.
function respond(direction, fluid, press) {
    var p = pose(), k = clamp(press);
    if (direction === "cut") { p.dy = 2 * k; p.dx = -2 * k * SLANT; }
    else if (direction === "turn") p.turn = 6 * k;
    else if (direction === "carry") p.scale = 1 - 0.03 * k;
    else p.opacity = 1 - 0.15 * k;
    return p;
}

// How long a verb takes: near things are quick, far things travel. `travel` px moved, `sizeChange` 0..1.
// Angular on the bar's cut rule (Motion.cutDuration); Fluid on its spring's settling, a little longer, never under
// 220 ms. Leaving takes 0.72 of arriving. Unscaled ms (Motion.verbDuration scales and zeroes it when reduced).
function duration(fluid, travel, sizeChange, departing) {
    var distance = Math.abs(travel) + 240 * Math.abs(sizeChange || 0);
    var ms = fluid ? Math.max(220, Math.min(520, 190 + 13 * Math.sqrt(distance)))
                   : Math.max(200, Math.min(460, 160 + 12 * Math.sqrt(distance)));
    return Math.round(ms * (departing ? 0.72 : 1));
}
