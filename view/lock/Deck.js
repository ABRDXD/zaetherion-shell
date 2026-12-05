.pragma library

// The lock's "poster and deck" music look (docs/design/lock-deck): its pure maths, so Node can test it
// (tests/test_lock_deck.py). Times are seconds; positions along the tuning scale are fractions 0–1.

// The tuning scale: a tick every 10 s, 11 px at each 30 s and 18 px at each minute, else 6 px.
function ticks(length) {
    const out = [];
    if (!(length > 0)) return out;
    for (let i = 0; i * 10 <= length; i++)
        out.push({ at: i * 10 / length, h: i % 6 === 0 ? 18 : i % 3 === 0 ? 11 : 6 });
    return out;
}

// The minute figures under the long ticks.
function figures(length) {
    const out = [];
    if (!(length > 0)) return out;
    for (let m = 0; m * 60 <= length; m++) out.push({ at: m * 60 / length, label: String(m) });
    return out;
}

// The needle's place: the position over the length, held inside the scale.
function needle(position, length) {
    return length > 0 ? Math.max(0, Math.min(1, position / length)) : 0;
}

// The scrim over the ground from the cover's mean luminance (0–1): 0.3 on a dark cover (the design's night cover
// measures 0.36), 0.45 on a loud one, 0.6 on a very bright one.
function scrimFor(luma) {
    const l = Number(luma);
    if (!isFinite(l)) return 0.45;
    return Math.max(0.3, Math.min(0.6, 0.3 + (l - 0.35) * 0.75));
}

// The deck's monochrome tones (the owner's four, 4 Dec; the canvas board Main's `tone`). The whole face goes through a
// tone curve (view/strata/LockDeckTone.qml): luminance, then `curve` (values evenly spaced over 0–1; `steps` makes flat
// bands, like a screen print), then from `ink` to `paper` (RGB 0–1; above 1 tints, as CSS sepia does). The curve is
// what cuts the midtones. Under it: `gain` is the ground's brightness, `blur` its softness in px, `scrim` scales
// scrimFor, `vignette` is the dark edge, `frost` the brightness behind the type, `shade` a plain dark there (for a
// ground that runs to white), `grain` the noise, and `lens` a curve for the cover inside the hours (null: none).
// CSS contrast() then brightness(), as a curve of 11 points.
function line(contrast, brightness) {
    const out = [];
    for (let i = 0; i <= 10; i++) out.push(Math.max(0, Math.min(1, ((i / 10 - 0.5) * contrast + 0.5) * brightness)));
    return out;
}
const S = [0, 0, 0.01, 0.06, 0.2, 0.5, 0.8, 0.94, 0.99, 1, 1]; // black below about 0.15, paper above about 0.85
const INK = [0.08, 0.063, 0.047], PAPER = [0.945, 0.914, 0.855]; // warm black, warm paper
const TONES = {
    // A silver print on warm paper: CSS sepia(.25) contrast(1.15) brightness(1.03), the hours' cover crisper.
    toned: { curve: line(1.15, 1.03), steps: false, ink: [0, 0, 0], paper: [1.088, 1.051, 0.984], gain: 0.95, blur: 16, scrim: 0.6, vignette: 0.4, frost: 0.8, shade: 0, grain: 0.14, lens: line(1.35, 1.08) },
    print: { curve: S, steps: false, ink: INK, paper: PAPER, gain: 1.2, blur: 16, scrim: 0.35, vignette: 0.25, frost: 0.75, shade: 0, grain: 0.1, lens: null },
    poster: { curve: [0, 0.2, 0.8, 1], steps: true, ink: INK, paper: PAPER, gain: 1.15, blur: 16, scrim: 0.45, vignette: 0.3, frost: 0.8, shade: 0, grain: 0.16, lens: null },
    bright: { curve: S, steps: false, ink: INK, paper: PAPER, gain: 1.5, blur: 36, scrim: 0.15, vignette: 0.08, frost: 0.65, shade: 0.32, grain: 0.08, lens: null }
};
// The no-music poster's hours: the sharp wallpaper brightened so they read (CSS brightness(1.7) contrast(1.15)).
const WALL_LENS = line(1.15, 1.7);
function tone(name) {
    return TONES[name] || TONES.print;
}

// The hours' weight through the day: light at midnight, heaviest at noon. `stepped` is the nearest 100, for fonts
// without a weight axis.
function weight(minuteOfDay) {
    return 300 + 600 * Math.sin(Math.PI * minuteOfDay / 1440);
}
function stepped(w) {
    return Math.max(100, Math.min(900, Math.round(w / 100) * 100));
}

// The tape counter's four figures, mm ss.
function counter(seconds) {
    const s = Math.max(0, Math.floor(seconds || 0));
    const pad = n => String(n).padStart(2, "0");
    return (pad(Math.min(99, Math.floor(s / 60))) + pad(s % 60)).split("");
}

// Han, kana, Japanese punctuation (、。「」) and full-width forms (！？): a line mostly of these is set in Mincho and
// fills character by character, and set vertically they stand upright.
const CJK = /[\u3000-\u30ff\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff\uff01-\uff60\uff66-\uff9f]/;
function japanese(text) {
    const chars = Array.from(String(text || "")).filter(c => c.trim());
    return chars.length > 0 && chars.filter(c => CJK.test(c)).length * 2 >= chars.length;
}

// The sung line's tokens, each { text, time, sung }. With word timing (LyricLine.words) each word is a token, its
// characters for Japanese; without it the line is split, Japanese into characters and Latin into words, and the line's
// time (to `end`, else `next`, else 4 s on) is shared evenly.
function tokens(line, next, now) {
    if (!line) return [];
    const ja = japanese(line.text);
    const start = Number(line.time) || 0;
    let out = [];
    const words = Array.isArray(line.words) ? line.words.filter(w => String(w.text ?? "").trim()) : [];
    if (words.length) {
        for (let i = 0; i < words.length; i++) {
            const w = words[i], text = String(w.text);
            const t = Number(w.time) || start;
            const end = Number(w.end) > t ? Number(w.end) : i + 1 < words.length ? Number(words[i + 1].time) || t : t;
            if (ja) {
                const chars = Array.from(text.trim());
                chars.forEach((c, k) => out.push({ text: c, time: t + (end - t) * k / chars.length }));
            } else {
                out.push({ text: text.trim() + (i + 1 < words.length ? " " : ""), time: t });
            }
        }
    } else {
        const parts = ja ? Array.from(String(line.text)) : String(line.text).split(/\s+/).filter(Boolean).map((w, i, a) => i + 1 < a.length ? w + " " : w);
        const endAt = Number(line.end) > start ? Number(line.end) : Number(next?.time) > start ? Number(next.time) : start + 4;
        out = parts.map((text, i) => ({ text, time: start + (endAt - start) * i / parts.length }));
    }
    return out.map(t => ({ text: t.text, time: t.time, sung: now >= t.time }));
}

// Kanji numerals up to 31, as a printed Japanese date writes them (十二月三日).
function kanji(n) {
    const ones = "一二三四五六七八九";
    return (n >= 20 ? "一二三"[Math.floor(n / 10) - 1] : "") + (n >= 10 ? "十" : "") + (n % 10 ? ones[n % 10 - 1] : "");
}
function tateDate(date) {
    return kanji(date.getMonth() + 1) + "月" + kanji(date.getDate()) + "日　" + "日月火水木金土"[date.getDay()] + "曜日";
}

// Vertical setting (the title column, the obi): Han and kana stand upright one under another; Latin runs lie on their
// side, as vertical-rl sets them. Each run is { text, upright }.
// Punctuation that vertical-rl sets differently, as Unicode's vertical presentation forms: the font's vert feature
// turns ー but leaves these where horizontal text puts them.
const TATE = { "、": "︑", "。": "︒", "，": "︐", "「": "﹁", "」": "﹂", "『": "﹃", "』": "﹄", "（": "︵", "）": "︶" };
function runs(text) {
    const out = [];
    for (const c of Array.from(String(text || ""))) {
        const upright = CJK.test(c) || c === "　";
        const last = out[out.length - 1];
        if (last && last.upright === upright && !upright) last.text += c;
        else out.push({ text: upright ? TATE[c] || c : c, upright });
    }
    return out;
}

// The wrong-password shake at t (0–1): −14, +12, −8, +4, back to 0 px, straight between the design's keyframes.
const SHAKE = [0, -14, 12, -8, 4, 0];
function shake(t) {
    const at = Math.max(0, Math.min(1, t)) * (SHAKE.length - 1), i = Math.min(Math.floor(at), SHAKE.length - 2);
    return SHAKE[i] + (SHAKE[i + 1] - SHAKE[i]) * (at - i);
}

// A micro-season's days for its meaning line ("2–6 December", "27 November – 1 December"); `months` are the names.
function span(season, months) {
    const from = season.month, to = season.until.month;
    return from === to ? season.day + "–" + season.until.day + " " + months[to - 1]
        : season.day + " " + months[from - 1] + " – " + season.until.day + " " + months[to - 1];
}
