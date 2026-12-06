"""Writes the wave 1 half-redesign boards into docs/design/editorial-half/ (run from the repo root: python3 docs/design/editorial-half/gen.py)."""
from pathlib import Path

OUT = Path("docs/design/editorial-half")
ROOMS = ["Home", "Media", "Performance", "Workspaces", "Devices", "Tasks", "Timers", "Clips", "Inbox", "Codex"]
# The lock's inks (owner, 6 Dec: "follow the lock screen"): wallpaper under a scrim, white ink, paper, grain.
LOCK_GROUND = '<div class="wall"></div><div class="scrim" style="background:rgba(0,0,0,.6)"></div>'


# ---- parts -------------------------------------------------------------------------------------------------------
def key(jp, g, down=False, lamp=False, signal=False, w=72, h=60, cls="", style=""):
    c = "key" + (" down" if down else "") + (" signal" if signal else "") + (" " + cls if cls else "")
    lamp_html = '<span class="lamp"></span>' if lamp or signal else ""
    return (f'<div class="{c}" style="width:{w}px;height:{h}px;{style}">{lamp_html}'
            f'<span class="g">{g}</span><span class="jp">{jp}</span></div>')


def deck(*keys, style=""):
    return f'<div class="deckframe" style="{style}">' + "".join(keys) + "</div>"


def mark(x, y, w, h, tag, kind="kept", under=False, side=None):
    side = side or ("under" if under else "top")
    t = {"top": "", "under": "top:auto;bottom:-46px", "left": "left:auto;right:calc(100% + 24px);top:0",
         "right": "left:calc(100% + 24px);top:0"}[side]
    return (f'<div class="mark {kind}" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px">'
            '<i class="tl"></i><i class="tr"></i><i class="bl"></i><i class="br"></i>'
            f'<span class="tag" style="{t}">{tag}</span></div>')


KEPT, RESTYLED = "<b>残す</b> KEPT", "<b>残す</b> KEPT, restyled"
IMPORTED, NEW = "<b>移植</b> IMPORTED", "<b>新</b> NEW"


def scale(x, y, width, majors, minors, needle, delay=".5s", needle_from=None, labels=None, label_color=None):
    """A tuning scale: `majors` long ticks spread over `width`, `minors` short ones between, a needle at `needle` px."""
    step = width / (majors - 1)
    ticks = []
    for i in range(majors):
        ticks.append(f'<i style="left:{i * step:.1f}px;height:18px"></i>')
        if i < majors - 1:
            for j in range(1, minors + 1):
                h = 11 if j == (minors + 1) // 2 and minors % 2 else 6
                ticks.append(f'<i style="left:{i * step + j * step / (minors + 1):.1f}px;height:{h}px"></i>')
    move = f' mv travel" style="--from:translateX({needle_from - needle:.0f}px);left:{needle:.0f}px;transition-delay:{delay}' \
        if needle_from is not None else f'" style="left:{needle:.0f}px'
    out = f'<div class="scale" style="left:{x}px;top:{y}px;width:{width}px">{"".join(ticks)}<span class="needle{move}"></span></div>'
    if labels:
        out += "".join(
            f'<div class="abs cap num" style="left:{x + i * step - 4:.0f}px;top:{y + 44}px;font-size:11px;'
            f'color:{(label_color or (lambda i: "var(--ink3)"))(i)}">{l}</div>' for i, l in enumerate(labels))
    return out


def counter(digits, rest="", style=""):
    w = "".join(f'<span class="win">{d}</span>' if d != " " else '<span class="cap">&nbsp;</span>' for d in digits)
    return f'<div class="abs" style="{style}">{w}<span class="cap"> {rest}</span></div>'


def sleeve(size=96, obi="試験信号"):
    return (f'<div style="position:relative;width:{size}px;height:{size}px;flex:none">'
            f'<div class="abs" style="left:{size * .29:.0f}px;top:0;width:{size}px;height:{size}px;background:#1b1b1b"></div>'
            f'<div class="abs" style="left:{size * .15:.0f}px;top:0;width:{size}px;height:{size}px;background:#2b2b2b"></div>'
            f'<div class="abs" style="left:0;top:0;width:{size}px;height:{size}px;background:url(../editorial-pilot/wall.svg) 40% 30%/{size * 4}px;'
            'filter:grayscale(1);box-shadow:inset 0 1px 0 rgba(255,255,255,.25),0 2px 4px #000,0 16px 32px rgba(0,0,0,.6)"></div>'
            f'<div class="abs obi" style="left:{size * .08:.0f}px;top:0;width:{max(17, size * .18):.0f}px;height:{size}px;'
            f'font-size:{9 if size < 120 else 12}px">{obi}</div></div>')


def music_deck(x, y, w, delay=".6s", obi="試験信号"):
    """The lock's deck (MusicDeck) as one row at (x, y), `w` wide: sleeve, title, scale, keys, counter."""
    sx = x + 380
    sw = w - 380 - 620
    return (f'<div class="abs mv rise" style="left:{x}px;top:{y}px;transition-delay:{delay};display:flex;gap:18px;align-items:center">'
            f'{sleeve(96, obi)}<div style="margin-left:36px"><div style="font:650 20px var(--sans);text-shadow:0 1px 0 rgba(0,0,0,.5)">Fixture Signal</div>'
            '<div class="cap">Test Pattern</div></div></div>'
            + scale(sx, y + 20, sw, 4, 5, sw * 42 / 200)
            + f'<div class="abs cap" style="left:{sx}px;top:{y + 66}px;width:{sw}px;display:flex;justify-content:space-between;font-size:11px;color:var(--ink3)"><span>0</span><span>1</span><span>2</span><span>3</span></div>'
            + f'<div class="abs mv rise" style="left:{x + w - 590}px;top:{y + 18}px;transition-delay:{delay}">'
            + deck(key("前曲", "⏮"), key("再生", "▶", down=True, lamp=True), key("次曲", "⏭")) + "</div>"
            + counter("00 42", "/ 3:20", f"left:{x + w - 250}px;top:{y + 24}px"))


def tate_name(name, x, y, w, h, delay=0.0, fall=True):
    """The panel's room name, kept: the wedge's paper, hatching and condensed caps, set straight as tate."""
    size = min(184, int(h * .92 / len(name)))
    letters = "".join(
        f'<span class="mv travel" style="display:block;--from:translateY(-{y + h + 40}px);transition-delay:{delay + i * .06:.2f}s">{c}</span>'
        if fall else f'<span style="display:block">{c}</span>' for i, c in enumerate(name.upper()))
    return (f'<div class="abs spine" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px">'
            f'<div class="letters" style="font-size:{size}px;line-height:{size * .9:.0f}px">{letters}</div></div>')


def chrome(index, content, prev=None, keep_mark=True):
    """The panel's chrome, half redesigned: the kept room name as the spine, a masthead of keys, the rooms as a dial."""
    room = ROOMS[index]
    dial_x, dial_w = 236, 1180
    step = dial_w / 9
    out = [LOCK_GROUND,
           # Masthead
           f'<div class="abs cap mv travel" style="--from:translateY(-90px);left:64px;top:44px;color:#fff">ZÆTHERION</div>',
           f'<div class="abs mono mv travel" style="--from:translateY(-90px);left:236px;top:44px;width:820px;'
           'padding-bottom:8px;border-bottom:1px solid var(--hair);color:var(--ink3);transition-delay:.05s">› type a verb · ? lists them</div>',
           '<div class="abs mv travel" style="--from:translateY(-110px);left:1100px;top:22px;transition-delay:.1s">'
           + deck(key("軌道", "◎"), key("全面", "⤢"), key("調整", "☰"), key("保管", "▤"), key("電源", "⏻", lamp=True)) + "</div>",
           counter("64", "%", "left:1500px;top:36px"),
           '<div class="abs num" style="left:1600px;top:34px;font:700 26px/1 var(--sans);letter-spacing:-.02em">18:32</div>',
           '<div class="abs cap" style="left:1600px;top:66px;font-size:11px;color:var(--ink3)">Silent</div>',
           '<div class="abs mv travel" style="--from:translateY(-110px);left:1772px;top:22px;transition-delay:.14s">'
           + deck(key("閉じる", "⎋")) + "</div>",
           '<div class="rule mv draw" style="left:64px;width:1792px;top:106px;transition-delay:.2s"></div>',
           # The room (content)
           content,
           # Foot: the rooms as a tuning dial, the needle at this room
           '<div class="rule mv draw" style="left:236px;width:1620px;top:960px;opacity:.5;transition-delay:.3s"></div>',
           scale(dial_x, 972, dial_w, 10, 3, index * step, delay=".35s",
                 needle_from=None if prev is None else prev * step,
                 labels=[f"{i:02d} {r}" for i, r in enumerate(ROOMS)],
                 label_color=lambda i: "#fff" if i == index else "var(--ink3)"),
           '<div class="abs cap" style="left:1480px;top:984px">Fixture-net</div>',
           '<div class="abs cap" style="left:1480px;top:1006px;font-size:11px;color:var(--ink3)">⌃0–9 a room · ⌃M orbit · ⌃W desks</div>',
           f'<div class="abs num mv rise" style="right:64px;top:974px;font:700 40px/1 var(--sans);letter-spacing:-.03em;transition-delay:.4s">{index:02d}</div>',
           # Kept: the room name as the spine
           tate_name(room, 40, 118, 150, 824, delay=.25),
           '<div class="crop tl"></div><div class="crop tr"></div><div class="crop bl"></div><div class="crop br"></div><div class="grain"></div>']
    if keep_mark:
        out.append(mark(40, 118, 150, 824, RESTYLED))
    return "".join(out)


def crop_of(image, x, y, w, h, left, top, scale=1.0, cls="", style=""):
    """A piece of a capture, placed at (left, top), scaled."""
    return (f'<div class="abs {cls}" style="left:{left}px;top:{top}px;width:{w}px;height:{h}px;overflow:hidden;'
            f'transform-origin:0 0;transform:scale({scale});{style}">'
            f'<img src="before/{image}" style="position:absolute;left:-{x}px;top:-{y}px;width:1920px;height:1080px"></div>')


def portrait(x, y, side=200):
    """Kept from the Home before Z256: the slanted portrait, its offset frame, edit and lock, the resident's plate."""
    return (f'<div class="abs mv rise" style="left:{x}px;top:{y}px;width:{side + 54}px;height:{side + 12}px;transition-delay:.3s">'
            f'<div class="abs lean" style="left:0;top:12px;width:{side}px;height:{side}px;border:1px solid rgba(255,255,255,.7)"></div>'
            f'<div class="abs lean pic" style="left:12px;top:0;width:{side}px;height:{side}px"></div>'
            f'<div class="abs sq" style="left:{12 + side * .2126 + 6:.0f}px;top:8px">✎</div>'
            f'<div class="abs sq" style="left:{side + 12 - 44}px;top:8px">⊡</div></div>'
            f'<div class="abs mv rise" style="left:{x + 12}px;top:{y + side + 24}px;transition-delay:.35s">'
            '<div class="mono" style="font-size:13px;color:var(--ink2)">RESIDENT 01</div>'
            '<div class="plate">GUEST</div>'
            '<div class="mono" style="font-size:13px;color:var(--ink3);margin-top:6px">GUEST@ZAETHERION<br>UP FOR 1H 2M</div></div>')


def media_strip(x, y, w):
    """Kept from the Home before Z256: the signal band between two rules, its hatched edge, round cover and keys."""
    return (f'<div class="abs strip mv rise" style="left:{x}px;top:{y}px;width:{w}px;transition-delay:.55s">'
            '<div class="hatch"></div><div class="disc"><span>♪</span></div>'
            '<div class="abs" style="left:150px;top:14px"><div class="mono" style="font-size:13px;color:var(--ink2)">■ SIGNAL HELD '
            '<span style="color:var(--ink3)">VIA FIXTURE PLAYER</span></div>'
            '<div class="strip-title">Fixture Signal</div><div class="mono" style="font-size:15px;color:var(--ink2)">Test Pattern</div></div>'
            '<div class="abs" style="right:0;top:30px;display:flex;gap:6px"><span class="sq big">⏮</span><span class="sq big on">▶</span>'
            '<span class="sq big">⏭</span><span class="sq big">→</span></div></div>')


INDEX = [("01", "18:32", "Sunday 6 December", "Week 49 · sunset 21:22 · moon 6%"), ("02", "0", "Tasks", "Clear · 1 list · 0 done"),
         ("03", "25:00", "Timers", "Idle · focus 25 · break 5"), ("04", "1", "Inbox", "Unread · 1 held"),
         ("05", "01", "Desk", "3 windows · 2 desks in use")]


def home_content(dy=0):
    """Home: the Z256 spread in the lock's inks, with the portrait and the media strip back."""
    rows = "".join(
        f'<div class="abs mv rise" style="left:1060px;top:{170 + i * 104 + dy}px;width:796px;height:104px;transition-delay:{.45 + i * .05:.2f}s">'
        f'<div class="abs cap num" style="left:0;top:16px">{n}</div><div class="abs num" style="left:48px;top:6px;font:700 52px/1 var(--sans);letter-spacing:-.04em">{f}</div>'
        f'<div class="abs" style="left:300px;top:10px;font:600 22px var(--sans)">{t}</div><div class="abs cap" style="left:300px;top:44px;color:var(--ink3)">{c}</div>'
        '<div class="hair" style="left:0;right:0;bottom:0"></div></div>' for i, (n, f, t, c) in enumerate(INDEX))
    return "".join([
        portrait(236, 132 + dy),
        f'<div class="abs cap mv rise" style="left:560px;top:140px;transition-delay:.4s;color:#fff;margin-top:{dy}px">Lead · Inbox</div>',
        f'<div class="abs num lens mv travel" style="--from:translateY(-200px);left:540px;top:{170 + dy}px;font:800 340px/1 var(--sans);letter-spacing:-.07em;transition-delay:.35s">01</div>',
        f'<div class="abs mv rise" style="left:560px;top:{610 + dy}px;font:700 56px/1.05 var(--sans);letter-spacing:-.035em;transition-delay:.5s">Calibration notice.</div>',
        f'<div class="abs min tate mv unroll" style="left:950px;top:{140 + dy}px;font-size:64px;line-height:1;transition-delay:.4s">本日</div>',
        f'<div class="abs" style="left:1020px;top:{140 + dy}px;width:1px;height:640px;background:var(--hair)"></div>',
        f'<div class="abs cap mv rise" style="left:1060px;top:{140 + dy}px;color:#fff;transition-delay:.4s">Index of the day</div>',
        f'<div class="abs min mv rise" style="right:64px;top:{132 + dy}px;font-size:22px;transition-delay:.4s">橘始黄 <span style="font:500 13px var(--sans);color:var(--ink2)">たちばなはじめてきばむ</span></div>',
        rows,
        media_strip(236, 834 + dy, 1620)])


# ---- page --------------------------------------------------------------------------------------------------------
def before(image, marks="", note=""):
    n = f'<div class="abs shotnote">{note}</div>' if note else ""
    return f'<div class="frame"><div class="board"><img class="shot" src="before/{image}">{marks}{n}</div></div>'


def after(inner):
    return f'<div class="frame"><div class="board">{inner}</div></div>'


def slot(name, desc, kept, before_html, after_html):
    return (f'<section class="slot"><div class="label"><b>{name}</b><span>{desc}</span><em>{kept}</em>'
            '<button>再生 Replay</button></div><div class="pair">'
            f'<div><div class="side"><b>Before</b> · the shell now (fixture capture)</div>{before_html}</div>'
            f'<div><div class="side"><b>After</b> · half redesigned</div>{after_html}</div></div></section>')


def page(file, title, intro, *slots):
    (OUT / file).write_text(
        '<!doctype html>\n<html lang="en"><head><meta charset="utf-8">'
        f'<title>Half redesign · {title}</title>\n<link rel="stylesheet" href="../editorial-pilot/board.css">'
        '<link rel="stylesheet" href="half.css"><script src="../editorial-pilot/board.js"></script></head><body>\n'
        f'<header class="page"><h1>{title}</h1><p>{intro}</p></header>\n' + "\n".join(slots) + "\n</body></html>\n")


# ---- 0 · Home: the portrait and the media strip back ---------------------------------------------------------------
home_after = chrome(0, home_content(), prev=1, keep_mark=False) + "".join([
    mark(236, 132, 260, 330, KEPT + " (portrait, as before Z256)"),
    mark(236, 834, 1620, 104, KEPT + " (media strip, as before Z256)")])
page("home.html", "Home, with the portrait and the media strip back",
     "Z256 dropped them; they stay. Kept from the Home before Z256: the slanted portrait with its offset frame, edit and "
     "lock, the resident's plate, and the media strip (round cover, title, previous · play · next · open). Their shapes "
     "stay; their colours follow the lock: black, white ink, the wallpaper under a scrim, grain. The rest is the Z256 "
     "spread in the same inks. Your picture goes where the placeholder texture is.",
     slot("A · The spread, portrait and strip back", "The portrait rises first, then the lead; the index rises row by row; "
          "the strip rises out of its rule at the foot.", "kept ≈ 35 %",
          before("home-before-z256.png", mark(208, 128, 245, 300, KEPT) + mark(208, 447, 1594, 98, KEPT, under=True),
                 "The Home before Z256 (fixture: no picture, so the halftone)."), after(home_after)))

# ---- 1 · panel chrome --------------------------------------------------------------------------------------------
chrome_a = chrome(0, home_content(), prev=1)

spine_b = "".join([
    LOCK_GROUND, home_content(dy=-70),
    '<div class="abs" style="left:0;top:0;width:216px;height:1080px;background:#000"></div>',
    '<div class="abs cap mv travel" style="--from:translateX(-220px);left:24px;top:28px;color:#fff">ZÆTHERION</div>',
    '<div class="abs cap mv travel" style="--from:translateX(-220px);left:24px;top:48px;font-size:11px;color:var(--ink3)">18:32 · 64% · Silent</div>',
    tate_name("Home", 33, 84, 150, 620, delay=.2),
    '<div class="abs mv travel" style="--from:translateX(-220px);left:24px;top:730px;transition-delay:.3s;display:grid;grid-template-columns:84px 84px;gap:0">'
    + deck(key("軌道", "◎", w=80), key("全面", "⤢", w=80), style="grid-column:span 2")
    + deck(key("調整", "☰", w=80), key("保管", "▤", w=80), style="grid-column:span 2;margin-top:6px")
    + deck(key("電源", "⏻", lamp=True, w=80), key("閉じる", "⎋", w=80), style="grid-column:span 2;margin-top:6px") + "</div>",
    '<div class="rule mv draw" style="left:216px;width:1640px;top:904px;transition-delay:.25s"></div>',
    '<div class="abs mono mv rise" style="left:236px;top:922px;width:880px;color:var(--ink3);font-size:18px;transition-delay:.35s">› type a verb · ? lists them</div>',
    scale(1180, 916, 620, 10, 3, 0, delay=".35s", needle_from=620 / 9,
          labels=[f"{i:02d}" for i in range(10)], label_color=lambda i: "#fff" if i == 0 else "var(--ink3)"),
    '<div class="abs cap" style="left:1180px;top:1010px;font-size:11px;color:var(--ink3)">Home · ⌃0–9 a room · ⌃M orbit · ⌃W desks · Fixture-net</div>',
    '<div class="abs num mv rise" style="right:64px;top:990px;font:700 40px/1 var(--sans);letter-spacing:-.03em;transition-delay:.4s">00</div>',
    '<div class="grain"></div>', mark(33, 84, 150, 620, RESTYLED, under=True)])

page("chrome.html", "Panel chrome, half redesigned",
     "Every room's header, footer and name. Kept: the room name, set straight as tate (the one allowed restyle). "
     "The rest follows the editorial language: keys instead of icon buttons, one rule, the rooms as a tuning dial "
     "instead of the 00–09 ribbon and the key-hint footer. Home is drawn as on the Home board: portrait and media strip back, in the lock\'s colours.",
     slot("A · Masthead and dial", "The toolbar is a row of piano keys hanging from the top edge. The command line is a "
          "ruled line. The ten rooms are stations on a dial at the foot: changing room swings the needle, the new name "
          "drops in letter by letter, the room comes in from the right.", "kept ≈ 25 %",
          before("home.png", mark(41, 118, 150, 824, KEPT)), after(chrome_a)),
     slot("B · Spine (louder)", "No top bar at all. Everything lives in a black spine down the left, like a book's: "
          "the name, then the keys in pairs. The room gets the full height. The command line and the dial share the foot.",
          "kept ≈ 25 %", before("home.png", mark(41, 118, 150, 824, KEPT)), after(spine_b)))

# ---- 2 · media room ----------------------------------------------------------------------------------------------
sung = [("Someone is keeping time.", "var(--ink3)", 40, 500), ("Silence. A bold choice.", "#fff", 76, 560),
        ("Calibration, held.", "var(--ink3)", 40, 660)]
media_room = "".join(
    ['<div class="abs cap mv rise" style="left:236px;top:136px;transition-delay:.3s">01 — Now playing · Test Pattern · via fixture player</div>',
     '<div class="abs kept-title mv brush-l" style="left:228px;top:150px;font-size:204px;transition-delay:.35s">FIXTURE SIGNAL</div>',
     '<div class="rule mv draw" style="left:236px;width:1400px;top:404px;transition-delay:.45s"></div>',
     '<div class="abs min tate mv unroll" style="right:64px;top:132px;font-size:120px;line-height:1;transition-delay:.4s">再生中</div>',
     '<div class="abs tate mv unroll" style="right:200px;top:136px;font:500 18px var(--sans);transition-delay:.45s">さいせいちゅう</div>']
    + [f'<div class="abs mv rise" style="left:236px;top:{top}px;font:700 {size}px/1 var(--sans);letter-spacing:-.035em;color:{c};'
       f'transition-delay:{.55 + i * .08:.2f}s">{t}</div>' for i, (t, c, size, top) in enumerate(sung)]
    + ['<div class="abs cap mv rise" style="left:236px;top:740px;transition-delay:.8s">Lyrics · fixture · line 2 of 3</div>',
       '<div class="abs mv rise" style="left:1300px;top:722px;transition-delay:.8s;display:flex;gap:16px">'
       + deck(key("乱順", "⤨", lamp=True), key("反復", "↻", lamp=True)) + deck(key("歌詞", "¶", down=True, lamp=True), key("開く", "↗")) + "</div>",
       '<div class="rule mv draw" style="left:236px;width:1620px;top:820px;opacity:.5;transition-delay:.5s"></div>',
       music_deck(236, 836, 1620, delay=".6s")])
media_a = chrome(1, media_room, prev=0, keep_mark=False) + "".join([
    mark(228, 168, 1180, 196, KEPT, under=True), mark(236, 836, 1620, 104, IMPORTED, "imported", under=True),
    mark(1300, 722, 336, 66, NEW, "new"), mark(40, 118, 150, 824, RESTYLED + " (chrome board)")])
page("media.html", "Media room, half redesigned",
     "Kept: the huge condensed title, as it is in code, only scaled up to a poster. The round disc, purple play key "
     "and lavender bar go; the lock's deck comes in at the foot (the same part, MusicDeck). The sung line is set large, "
     "as on the lock. Shown in chrome A.",
     slot("A · Poster title and the deck", "The title is brushed in from the left along its line; the lyrics rise out "
          "of the rule one by one; 再生中 unrolls down the right edge; the deck rises at the foot. Shuffle, repeat, "
          "lyrics and open player become four keys.", "kept ≈ 25 %",
          before("media.png", mark(634, 210, 745, 105, KEPT)), after(media_a)))

# ---- 3 · settings ------------------------------------------------------------------------------------------------
TABS = ["Palette", "Wallpaper", "Presets", "Island", "Idle", "Notifications", "Clips", "Wi-Fi", "Bluetooth"]
PALETTES = [("Amoled black", "#ffffff", "DMS"), ("Crimson", "#ff657a", "Study"), ("Ice", "#8edfff", "Study"),
            ("Acid", "#c4f56a", "Study"), ("Amber", "#ffc66d", "Study"), ("Violet", "#c6a0ff", "Study"),
            ("Mono", "#e8e8e8", "Study"), ("Mint", "#83ecc3", "Study")]
tabs = "".join(
    f'<div class="abs tab mv rise{" on" if i == 0 else ""}" style="left:56px;top:{470 + i * 52}px;transition-delay:{.3 + i * .03:.2f}s">'
    f'<span class="n">{i + 1:02d}</span><span class="l">{t.upper()}</span></div>' for i, t in enumerate(TABS))
chips = "".join(
    f'<div class="abs mv rise" style="left:{520 + i * 72}px;top:600px;transition-delay:{.5 + i * .04:.2f}s">'
    f'<div class="cap num" style="font-size:11px;color:{"#fff" if i == 0 else "var(--ink3)"}">{i + 1:02d}</div>'
    f'<div style="margin-top:6px;width:72px;height:{150 if i == 0 else 120}px;background:{c};{"box-shadow:0 0 0 2px #000,0 0 0 3px #fff" if i == 0 else ""}"></div>'
    f'<div style="height:{0 if i == 0 else 30}px;background:linear-gradient(90deg,#000 0 33%,#3a3a3a 33% 66%,#fff 66%)"></div>'
    f'<div style="margin-top:10px;writing-mode:vertical-rl;font:500 14px var(--sans);color:{"#fff" if i == 0 else "var(--ink2)"}">{n}</div></div>'
    for i, (n, c, _) in enumerate(PALETTES))
settings_inner = "".join([
    LOCK_GROUND, '<div class="abs" style="inset:0;opacity:.2">' + home_content() + '</div>',
    '<div class="abs mv travel" style="--from:translateY(720px);left:40px;top:360px;width:1180px;height:660px;background:#0b0b0b;'
    'box-shadow:0 -1px 0 rgba(255,255,255,.5)">' + "</div>",
    '<div class="abs min tate mv unroll" style="left:1100px;top:392px;font-size:64px;line-height:1;transition-delay:.3s">設定</div>',
    '<div class="abs tate mv unroll" style="left:1068px;top:396px;font:500 14px var(--sans);color:var(--ink2);transition-delay:.35s">せってい</div>',
    tabs,
    '<div class="abs cap mv rise" style="left:264px;top:392px;transition-delay:.35s">01 — Settings</div>',
    '<div class="abs mv rise" style="left:258px;top:410px;font:700 76px/1 var(--sans);letter-spacing:-.035em;transition-delay:.4s">Palette</div>',
    '<div class="rule mv draw" style="left:264px;width:780px;top:504px;transition-delay:.45s"></div>',
    # Design style: two latching keys
    '<div class="abs cap mv rise" style="left:264px;top:524px;transition-delay:.5s">Design style</div>',
    '<div class="abs mv rise" style="left:264px;top:548px;transition-delay:.5s">' + deck(key("角", "Angular", down=True, lamp=True, w=96), key("流", "Fluid", lamp=True, w=96)) + "</div>",
    # Values: caption over a value, stepped by a key
    "".join(f'<div class="abs mv rise" style="left:264px;top:{640 + i * 64}px;width:220px;transition-delay:{.55 + i * .04:.2f}s">'
            f'<div class="cap" style="font-size:11px;color:var(--ink3)">{c}</div><div style="font:700 26px/1.1 var(--sans);letter-spacing:-.02em">{v}</div></div>'
            for i, (c, v) in enumerate([("Shell asides", "Italic"), ("Size", "Panel"), ("Exterior", "Clock")])),
    '<div class="abs cap mv rise" style="left:264px;top:838px;font-size:11px;color:var(--ink3);transition-delay:.7s">Motion</div>',
    scale(264, 852, 200, 3, 1, 200, delay=".7s", needle_from=100),
    '<div class="abs cap" style="left:264px;top:896px;width:212px;display:flex;justify-content:space-between;font-size:11px;color:var(--ink3)"><span>Off</span><span>Reduced</span><span style="color:#fff">Full</span></div>',
    '<div class="abs mv rise" style="left:264px;top:930px;transition-delay:.75s">' + deck(key("視覚", "Visualiser", down=True, lamp=True, w=96), key("再読", "Lyrics", w=96)) + "</div>",
    # The palettes as a printer's colour bar
    '<div class="abs cap mv rise" style="left:520px;top:524px;transition-delay:.5s">Saved · <span style="color:#fff">Amoled black</span></div>',
    '<div class="abs mono mv rise" style="left:520px;top:552px;width:576px;padding-bottom:6px;border-bottom:1px solid var(--hair);color:var(--ink3);transition-delay:.5s">› find a palette…</div>',
    chips,
    '<div class="abs cap mv rise" style="left:520px;top:880px;font-size:11px;color:var(--ink3);transition-delay:.8s">Hover or ← → previews · click or Enter saves</div>',
    '<div class="abs mv rise" style="left:520px;top:906px;transition-delay:.85s">' + deck(key("使う", "Use", w=96), key("戻す", "Undo", w=96), key("自動", "ATGCL", lamp=True, w=96)) + "</div>",
    '<div class="grain"></div>',
    mark(56, 470, 190, 460, KEPT), mark(520, 600, 576, 260, NEW + " (colour bar)", "new", under=True)])
page("settings.html", "Settings, half redesigned",
     "Kept: the numbered tabs, their italic numerals and labels as in code. The lavender slanted fill becomes a straight "
     "paper slip. The rest is one voice (Inter Tight): toggles are latching keys, Motion is a tuning scale, and the "
     "swatch list becomes a printer's colour bar, one strip per palette.",
     slot("A · Tabs and the colour bar", "The sheet rises from the foot of the screen; the tabs rise in order; "
          "設定 unrolls down the sheet's edge; the strips rise one by one; the saved one stands taller, ringed.",
          "kept ≈ 30 %", before("settings.png", mark(56, 466, 186, 476, KEPT)), after(settings_inner)))

# ---- 4 · session card --------------------------------------------------------------------------------------------
ACTIONS = [("施錠", "⊡", "Lock"), ("休止", "☾", "Suspend"), ("退出", "⇥", "Log out"), ("再起動", "↻", "Reboot"), ("電源断", "⏻", "Power off")]
desk_ground = '<div class="wall"></div><div class="scrim" style="background:rgba(0,0,0,.35)"></div>'
island = ('<div class="abs" style="left:560px;top:0;width:800px;height:56px;background:#000;box-shadow:0 1px 0 rgba(255,255,255,.5)">'
          '<div class="abs cap" style="left:24px;top:18px;color:#fff">18:32</div>'
          '<div class="abs cap" style="right:24px;top:18px">Sunday 6 December</div></div>')
session_a = "".join([
    desk_ground,
    '<div class="abs mv unroll" style="left:560px;top:56px;width:800px;height:300px;background:#000;transition-delay:.1s"></div>',
    island,
    '<div class="abs mv rise" style="left:600px;top:82px;transition-delay:.3s">' + deck(*[
        key(jp, g, w=142, h=76, down=(i == 0), lamp=(i == 0), signal=(i == 3), cls="big")
        for i, (jp, g, _) in enumerate(ACTIONS)]) + "</div>",
    '<div class="rule mv draw" style="left:600px;width:720px;top:184px;opacity:.5;transition-delay:.4s"></div>',
    '<div class="abs cap mv rise" style="left:600px;top:200px;transition-delay:.45s">01 — Session</div>',
    '<div class="abs mv rise" style="left:594px;top:218px;font:700 76px/1 var(--sans);letter-spacing:-.035em;transition-delay:.5s">Lock.</div>',
    '<div class="abs cap mv rise" style="left:600px;top:310px;transition-delay:.55s">← → choose · Enter does it · Restart and power off need a second press <span style="display:inline-block;width:8px;height:8px;background:var(--signal);margin-left:6px"></span> armed</div>',
    '<div class="abs min tate mv unroll" style="left:1290px;top:200px;font-size:40px;line-height:1;transition-delay:.5s">終業</div>',
    '<div class="grain"></div>',
    mark(600, 82, 720, 82, RESTYLED + " (the row of five)"), mark(594, 214, 240, 90, NEW + " (the pick, as a headline)", "new", side="right")])
long_keys = "".join(
    f'<div class="abs longkey mv travel{" down" if i == 0 else ""}{" armed" if i == 3 else ""}" style="--from:translateY(-560px);left:{560 + i * 162}px;top:56px;transition-delay:{.15 + i * .07:.2f}s">'
    f'<span class="lamp"></span><span class="g">{g}</span><span class="jp tate min">{jp}</span><span class="en">{en}</span></div>'
    for i, (jp, g, en) in enumerate(ACTIONS))
session_b = "".join([desk_ground, long_keys, island, '<div class="grain"></div>',
                     mark(560, 56, 800, 500, RESTYLED + " (the row of five, as an octave)", under=True)])
page("session.html", "Session card, half redesigned",
     "Kept: the row of five actions, in place under the island. They become keys, like the lock's power keys "
     "(restart and power off arm on the first press, the lamp lights). The flat icons and mono caps go.",
     slot("A · Five keys and a headline", "The card unrolls from the island's rule; the keys rise; the chosen action is "
          "set as a headline under them, and it changes as you move.", "kept ≈ 50 %",
          before("session.png", mark(724, 7, 448, 56, KEPT)), after(session_a)),
     slot("B · An octave (louder)", "The five hang from the island as long piano keys, each named down its length in "
          "Mincho. They drop one after another; the chosen one is pressed down; an armed one shows the signal lamp.",
          "kept ≈ 50 %", before("session.png", mark(724, 7, 448, 56, KEPT)), after(session_b)))

# ---- 5 · clips quick paste ---------------------------------------------------------------------------------------
clips_a = "".join([
    desk_ground,
    '<div class="abs mv unroll" style="left:600px;top:56px;width:720px;height:440px;background:#000;transition-delay:.1s"></div>',
    island,
    '<div class="abs mono mv rise" style="left:632px;top:80px;width:420px;padding-bottom:6px;border-bottom:1px solid var(--hair);color:var(--ink3);transition-delay:.25s">› paste · type to filter</div>',
    '<div class="abs mv rise" style="left:1076px;top:82px;display:flex;gap:16px;transition-delay:.3s">'
    '<span class="cap" style="color:#fff;border-bottom:2px solid #fff;padding-bottom:4px">All</span><span class="cap">Pinned</span>'
    '<span class="cap">Images</span><span class="cap">Reading</span></div>',
    '<div class="abs cap mv rise" style="left:632px;top:132px;transition-delay:.35s">01 — Text · just now</div>',
    '<div class="abs mv brush-l" style="left:628px;top:152px;font:700 76px/1 var(--sans);letter-spacing:-.035em;transition-delay:.4s">fixture clip text</div>',
    '<div class="rule mv draw" style="left:632px;width:656px;top:256px;transition-delay:.45s"></div>',
    '<div class="abs slip mv travel" style="--from:translateY(56px);left:632px;top:268px;width:656px;height:48px;transition-delay:.55s"></div>',
    "".join(f'<div class="abs mv rise" style="left:632px;top:{268 + i * 56}px;width:656px;height:48px;display:flex;align-items:center;gap:16px;'
            f'color:{"#111" if i == 0 else "#fff"};transition-delay:{.5 + i * .05:.2f}s">'
            f'<span class="num" style="font:500 14px var(--sans);width:24px;padding-left:10px;opacity:.6">{i + 1:02d}</span>'
            f'<span class="obi" style="width:17px;height:40px;{"background:#111;color:var(--paper)" if i == 0 else ""}">{k}</span>'
            f'<span style="font:600 18px var(--sans)">{t}</span><span class="cap" style="margin-left:auto;padding-right:12px;color:inherit;opacity:.6">{m}</span></div>'
            for i, (k, t, m) in enumerate([("文", "fixture clip text", "Text · 17 letters"), ("画", "An image, 8 × 8", "PNG · 1 KiB")])),
    '<div class="hair" style="left:632px;width:656px;top:380px"></div>',
    '<div class="abs cap mv rise" style="left:632px;top:450px;font-size:11px;color:var(--ink3);transition-delay:.7s">Enter copies · Shift+Enter pastes · Ctrl+S pins · Del removes</div>',
    '<div class="abs cap mv rise" style="right:632px;top:450px;font-size:11px;transition-delay:.7s">Ctrl+O the Clips room ›</div>',
    '<div class="abs min tate mv unroll" style="left:1292px;top:300px;font-size:24px;line-height:1;color:var(--ink2);transition-delay:.4s">貼付</div>',
    '<div class="grain"></div>',
    '<div class="abs shotnote" style="left:632px;top:520px">Nothing kept: the layout stays (filter, tabs, list, hints, under the island).</div>',
    mark(628, 132, 600, 110, NEW + " (the chosen clip, large)", "new", side="right")])
page("clips.html", "Clips quick paste, half redesigned",
     "Nothing striking to keep: the audit calls it plain, and it is. So its layout stays (filter line, tabs, the list, "
     "the hints, all under the island) and everything inside is restyled. One new loud part: the chosen clip set large.",
     slot("A · Nothing kept, one loud part", "The drop unrolls from the island; the chosen clip is brushed in along its "
          "line; the paper slip travels to the row you move to; the rows rise out of the rule.", "kept ≈ 0 % (layout only)",
          before("clips.png"), after(clips_a)))

# ---- 6 · desktop music widget ------------------------------------------------------------------------------------
desk_a = "".join([
    '<div class="abs" style="inset:0;background:#000"></div>',
    crop_of("desk.png", 360, 300, 1200, 300, 360, 300, style="opacity:.35"),
    '<div class="abs mv travel" style="--from:translateX(120px);left:666px;top:652px;transition-delay:.15s">' + sleeve(176, "試験信号") + "</div>",
    '<div class="abs cap mv rise" style="left:924px;top:652px;transition-delay:.3s">Test Pattern · paused</div>',
    '<div class="abs mv rise" style="left:920px;top:672px;font:700 52px/1 var(--sans);letter-spacing:-.035em;transition-delay:.35s">Fixture Signal</div>',
    '<div class="rule mv draw" style="left:924px;width:332px;top:740px;transition-delay:.4s"></div>',
    '<div class="abs kept-slip mv brush-l" style="left:838px;top:756px;width:418px;height:42px;transition-delay:.45s"><span>Second fixture line</span></div>',
    counter("00 42", "/ 3:20", "left:666px;top:848px"),
    '<div class="abs mv rise" style="left:1040px;top:830px;transition-delay:.5s">' + deck(key("前曲", "⏮", w=64, h=52), key("再生", "▶", lamp=True, w=64, h=52), key("次曲", "⏭", w=64, h=52)) + "</div>",
    '<div class="grain"></div>',
    '<div class="abs shotnote" style="left:360px;top:610px">The clock above isn\'t in this wave (dimmed). Fixture: no wallpaper.</div>',
    mark(838, 756, 418, 42, KEPT, side="right"), mark(666, 652, 228, 176, IMPORTED + " (the lock's sleeve)", "imported", side="left")])
page("desk.html", "Desktop music widget, half redesigned",
     "Kept: the white lyric slip, slanted, in its condensed bold, as in code. The round cover in a dotted ring and the "
     "blue card go: the lock's sleeve and obi instead, the title on the ground under a rule, the time in a tape counter, "
     "three keys.",
     slot("A · The slip and the sleeve", "The sleeve slides out to the left, as a record from its stack; the title rises "
          "out of the rule; the slip is brushed in along its line each time the sung line changes.", "kept ≈ 20 %",
          before("desk.png", mark(836, 781, 420, 42, KEPT), "Fixture: no wallpaper. The study render isn't used: this is "
                 "the shipped widget (DesktopStage, Angular)."), after(desk_a)))

# ---- Sumi: the lock's inks as a palette, for the whole UI -----------------------------------------------------------
def capture(path, note=""):
    n = f'<div class="abs shotnote">{note}</div>' if note else ""
    return f'<div class="frame"><div class="board"><img class="shot" src="{path}">{n}</div></div>'


def colour_slot(room, name, desc):
    return (f'<section class="slot"><div class="label"><b>{name}</b><span>{desc}</span></div><div class="pair">'
            f'<div><div class="side"><b>Now</b> · the fixture palette (Mocha)</div>{capture(f"before/rooms/{room}.png")}</div>'
            f'<div><div class="side"><b>Sumi</b> · the lock\'s inks</div>{capture(f"sumi/{room}.png")}</div></div></section>')


SWATCHES = [("Ground", "#000000"), ("Surface · tiles, cards", "#1d1c1b"), ("Raised · hover", "#2f2d2a"), ("Rule", "#42403c"), ("Faint ink", "#7a766e"), ("Muted ink", "#a39e94"),
            ("Ink", "#ffffff"), ("Paper · chosen", "#f4f4f2"), ("Sepia · needs you", "#d9c6a5")]
swatch_row = ('<div style="display:flex;gap:2px;margin:24px 40px 8px">' + "".join(
    f'<div style="flex:1"><div style="height:96px;background:{c};box-shadow:inset 0 0 0 1px rgba(255,255,255,.15)"></div>'
    f'<div class="cap" style="margin-top:8px;color:#fff">{n}</div><div class="cap num" style="font-size:11px">{c}</div></div>'
    for n, c in SWATCHES) + '</div>')
lock_ref = ('<section class="slot"><div class="label"><b>The reference · the lock</b><span>A silver print on warm paper: the '
            "wallpaper toned, white type, warm greys, the deck's paper. Sumi takes its colours from here.</span></div>"
            '<div style="max-width:960px">' + capture("sumi/lock.png") + '</div></section>')
SURFACES = [("orbit", "The Orbit (Ctrl+M)", "Colours only, as you asked: tiles, rings, tilt and motion untouched."),
            ("home", "00 Home", "Your portrait plate and today on paper; the rest white on black."),
            ("media", "01 Media", "The lavender play key and bar become white."),
            ("performance", "02 Performance", ""), ("workspaces", "03 Workspaces", ""),
            ("devices", "04 Devices", "Wi-Fi and Bluetooth on paper; the muted mic in sepia."),
            ("tasks", "05 Tasks", ""), ("timers", "06 Timers", ""),
            ("clipboard", "07 Clips", "The cards keep their own cream and green: that is fixed in the Clips board (wave 1)."),
            ("notifications", "08 Inbox", ""), ("codex", "09 Codex", "Held keys on paper."),
            ("launcher", "The launcher", "The island's poster."), ("notice", "A notice", "The island's headline."),
            ("desk", "The desktop", "The clock and the music widget. The clock had its own slate and cream; it now takes the lock's key grey and paper, whatever the palette. Fixture: no wallpaper.")]
(OUT / "sumi.html").write_text(
    '<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><title>Half redesign · Sumi</title>\n'
    '<link rel="stylesheet" href="../editorial-pilot/board.css"><link rel="stylesheet" href="half.css">'
    '<script src="../editorial-pilot/board.js"></script></head><body>\n'
    "<header class=\"page\"><h1>Sumi 墨 · the lock's colours for the whole desktop</h1><p>One palette taken from the lock "
    "screen: black, white ink, warm silver-print greys, the deck's paper for what is chosen, and the print's sepia (not "
    "red) for what needs you now. Every room, the Orbit, the island and the desktop widgets read their colours from the "
    "palette, so choosing Sumi in Settings → Palette turns all of them at once. Real captures, fixture data; left the "
    "fixture palette (Mocha), right Sumi, both the same build.</p></header>\n"
    + swatch_row + lock_ref + "\n".join(colour_slot(r, n, d) for r, n, d in SURFACES) + "\n</body></html>\n")

# ---- index -------------------------------------------------------------------------------------------------------
BOARDS = [("sumi", "Sumi 墨 · the lock's colours", "the whole desktop in one palette: rooms, the Orbit, the island, widgets"), ("home", "Home", "the portrait and the media strip, back"), ("chrome", "Panel chrome", "the room name, set straight (A, B)"), ("media", "Media room", "the huge title; the lock's deck brought in"),
          ("settings", "Settings", "the numbered tabs"), ("session", "Session card", "the row of five, as keys (A, B)"),
          ("clips", "Clips quick paste", "nothing kept; one new loud part"), ("desk", "Desktop music widget", "the lyric slip")]
(OUT / "index-wave1.html").write_text(
    '<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><title>Half redesign · wave 1</title>\n'
    '<link rel="stylesheet" href="../editorial-pilot/board.css"><link rel="stylesheet" href="half.css"></head><body>\n'
    '<header class="page"><h1>Half redesign · wave 1</h1><p>Home first: the portrait and the media strip are back. Then six surfaces seen every day, all in the lock\'s colours. On each board: the shell now on '
    'the left, the redesign on the right; the kept part is marked 残す / KEPT on both. Answer per surface: yes, no, or '
    'keep something else.</p></header>\n<ol class="index">'
    + "".join(f'<li><a href="{f}.html"><img src="{f}.png" alt=""><span class="num">{i + 1:02d}</span><b>{n}</b><em>Kept: {k}</em></a></li>'
              for i, (f, n, k) in enumerate(BOARDS)) + "</ol>\n</body></html>\n")
