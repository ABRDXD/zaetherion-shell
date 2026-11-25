.pragma library

// The one contrast rule (audit S2), mirroring the core's lift (core/palette_catalog.py `readable`): WCAG relative
// luminance, 4.5:1 for text. `Design` wraps these; nothing else keeps a private threshold. Colours are "#rrggbb"
// strings or anything with r, g, b in 0–1 (a QML color). Results are "#rrggbb" strings.

var TEXT_CONTRAST = 4.5;

function rgb(c) {
    if (typeof c === "string") {
        var hex = c.charAt(0) === "#" ? c.slice(1) : c;
        if (hex.length === 8) hex = hex.slice(2);  // #aarrggbb: the colour, not its alpha
        return [0, 2, 4].map(function (i) { return parseInt(hex.substr(i, 2), 16) / 255; });
    }
    return [c.r, c.g, c.b];
}

function hex(channels) {
    return "#" + channels.map(function (v) {
        var n = Math.round(Math.max(0, Math.min(1, v)) * 255);
        return (n < 16 ? "0" : "") + n.toString(16);
    }).join("");
}

function luminance(c) {
    var lin = function (v) { return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); };
    var ch = rgb(c);
    return 0.2126 * lin(ch[0]) + 0.7152 * lin(ch[1]) + 0.0722 * lin(ch[2]);
}

function contrast(a, b) {
    var x = luminance(a), y = luminance(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}

// `fg` as it is when it reads at 4.5:1 on every ground; otherwise moved the least way toward black or white that
// does (in 1% steps, as the core does).
function readable(fg, grounds) {
    grounds = Array.isArray(grounds) ? grounds : [grounds];
    var score = function (c) { return Math.min.apply(null, grounds.map(function (g) { return contrast(c, g); })); };
    if (score(fg) >= TEXT_CONTRAST) return hex(rgb(fg));
    var target = score("#000000") >= score("#ffffff") ? [0, 0, 0] : [1, 1, 1];
    var start = rgb(fg);
    for (var step = 1; step <= 100; step++) {
        var mixed = hex(start.map(function (v, i) { return v + (target[i] - v) * step / 100; }));
        if (score(mixed) >= TEXT_CONTRAST) return mixed;
    }
    return hex(target);
}

// Of two inks, the one that reads better on `ground`, lifted if even that one falls short of 4.5:1.
function inkOn(ground, dark, light) {
    var pick = contrast(dark, ground) >= contrast(light, ground) ? dark : light;
    return readable(pick, [ground]);
}
