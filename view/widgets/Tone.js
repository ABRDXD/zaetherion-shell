.pragma library

// How bright a wallpaper is where a widget sits (audit F3: Offcut's "auto" ink). Pure, so Node tests run it
// (tests/test_wallpaper_tone.py). WallpaperTone.qml reads the pixels; this does the arithmetic.

// sRGB 8-bit → linear light, once.
var LINEAR = (function () {
    var table = [];
    for (var i = 0; i < 256; i++) {
        var v = i / 255;
        table.push(v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4));
    }
    return table;
})();

// The pixels of a miniature (w × h, the screen scaled by `scale`) that `region` (screen pixels) covers, as whole
// pixels clamped inside it: {x, y, width, height}; null when it covers none.
function sampleBox(region, scale, w, h) {
    if (!region || !(scale > 0 && w > 0 && h > 0))
        return null;
    var x0 = Math.max(0, Math.floor(region.x * scale)), y0 = Math.max(0, Math.floor(region.y * scale));
    var x1 = Math.min(w, Math.ceil((region.x + region.width) * scale));
    var y1 = Math.min(h, Math.ceil((region.y + region.height) * scale));
    return x1 > x0 && y1 > y0 ? { x: x0, y: y0, width: x1 - x0, height: y1 - y0 } : null;
}

// The mean relative luminance (WCAG weights, 0–1) of RGBA bytes, ignoring fully transparent pixels; -1 when none.
function meanLuminance(data) {
    var sum = 0, count = 0;
    for (var i = 0; i + 3 < data.length; i += 4) {
        if (data[i + 3] === 0)
            continue;
        sum += 0.2126 * LINEAR[data[i]] + 0.7152 * LINEAR[data[i + 1]] + 0.0722 * LINEAR[data[i + 2]];
        count++;
    }
    return count ? sum / count : -1;
}

// The grey whose relative luminance is `tone`, as "#rrggbb": a ground the contrast rule (Design.inkOn) can weigh
// inks against.
function ground(tone) {
    var l = Math.max(0, Math.min(1, tone));
    var v = l <= 0.0031308 ? l * 12.92 : 1.055 * Math.pow(l, 1 / 2.4) - 0.055;
    var n = Math.round(Math.max(0, Math.min(1, v)) * 255);
    var h = (n < 16 ? "0" : "") + n.toString(16);
    return "#" + h + h + h;
}
