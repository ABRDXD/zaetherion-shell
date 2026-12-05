// impasto · github.com/andreumassanet/impasto
// Adapted for ZÆTHERION, 2026-12-01: the band arithmetic of services/CavaService.qml and desktop/spectrum.frag
// at 311b808, as plain functions over MediaDomain.spectrum (56 bins, not cava's 64).
.pragma library

// cava reports linear amplitude; a fractional power keeps quiet passages visible (CavaService.level, Spectrum.curve).
var curve = 0.55;

// The island's eight: four groups of bands, mirrored so the lows meet in the middle (CavaService.values).
function island(bands, count) {
    var half = count / 2;
    var groups = [];
    for (var group = 0; group < half; group++) {
        var from = Math.floor(group * bands.length / half), to = Math.floor((group + 1) * bands.length / half);
        var total = 0;
        for (var index = from; index < to; index++) total += Math.max(0, bands[index] || 0);
        groups.push(to > from ? total / (to - from) : 0);
    }
    return groups.slice().reverse().concat(groups);
}

// Mean of the island's bars as one loudness, for the player's ring chip (CavaService.level).
function level(values) {
    if (!values.length) return 0;
    var total = 0;
    for (var i = 0; i < values.length; i++) total += Math.max(0, values[i]);
    return Math.pow(total / values.length, curve);
}

// 0 the lowest band, 1 the highest, read between the two nearest (spectrum.frag bandAt).
function at(bands, position) {
    if (!bands.length) return 0;
    var place = Math.max(0, Math.min(1, position)) * (bands.length - 1);
    var below = Math.floor(place), above = Math.min(bands.length - 1, below + 1);
    var a = bands[below] || 0, b = bands[above] || 0;
    return a + (b - a) * (place - below);
}

// Which band a bar `middle` of the way along the bottom edge reads: mirrored, lows at both corners (positionOf).
function corners(middle) {
    return 1 - Math.abs(2 * middle - 1);
}
