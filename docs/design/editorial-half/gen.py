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


def crop_of(image, x, y, w, h, left, top, scale=1.0, cls="", style="", src="before"):
    """A piece of a capture, placed at (left, top), scaled."""
    return (f'<div class="abs {cls}" style="left:{left}px;top:{top}px;width:{w}px;height:{h}px;overflow:hidden;'
            f'transform-origin:0 0;transform:scale({scale});{style}">'
            f'<img src="{src}/{image}" style="position:absolute;left:-{x}px;top:-{y}px;width:1920px;height:1080px"></div>')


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


SWATCHES = [("Ground", "#0e0c0a"), ("Surface · tiles, cards", "#1c1814"), ("Raised · hover", "#2b251e"), ("Rule", "#4a4136"),
            ("Faint ink", "#8c7f6c"), ("Muted ink", "#b9ab94"), ("Ink", "#f2ebde"), ("Paper", "#efe4cf"), ("Sepia · chosen", "#d9b98a"),
            ("Amber · warning", "#d08f4a"), ("Rust · alarm", "#c86448"), ("Sage · done", "#9fae7e")]
swatch_row = ('<div style="display:flex;gap:2px;margin:24px 40px 8px">' + "".join(
    f'<div style="flex:1"><div style="height:96px;background:{c};box-shadow:inset 0 0 0 1px rgba(255,255,255,.15)"></div>'
    f'<div class="cap" style="margin-top:8px;color:#fff">{n}</div><div class="cap num" style="font-size:11px">{c}</div></div>'
    for n, c in SWATCHES) + '</div>')
lock_ref = ('<section class="slot"><div class="label"><b>The reference · the lock</b><span>A silver print on warm paper. Sumi starts from its tone and '
            "carries it further, into the colours the print turns.</span></div>"
            '<div style="max-width:960px">' + capture("sumi/lock.png") + '</div></section>')
SURFACES = [("orbit", "The Orbit (Ctrl+M)", "Colours only, as you asked: the tiles umber, Home in sepia; rings, tilt and motion untouched."),
            ("home", "00 Home", "The ground warm black; today on paper."),
            ("media", "01 Media", "The ring and the bar in sepia, the play key paper."),
            ("performance", "02 Performance", ""), ("workspaces", "03 Workspaces", ""),
            ("devices", "04 Devices", "Wi-Fi and Bluetooth in sepia."),
            ("tasks", "05 Tasks", ""), ("timers", "06 Timers", ""),
            ("clipboard", "07 Clips", "The cards keep their own cream and green: the Clips board fixes that."),
            ("notifications", "08 Inbox", ""), ("codex", "09 Codex", "Held keys in sepia."),
            ("launcher", "The launcher", "The island's poster."), ("notice", "A notice", "The island's headline."),
            ("desk", "The desktop", "The clock and the music widget over a stand-in wallpaper, with the grain. The clock had its own slate and cream; it now takes the lock's key grey and paper, whatever the palette.")]
(OUT / "sumi.html").write_text(
    '<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><title>Half redesign · Sumi</title>\n'
    '<link rel="stylesheet" href="../editorial-pilot/board.css"><link rel="stylesheet" href="half.css">'
    '<script src="../editorial-pilot/board.js"></script></head><body>\n'
    "<header class=\"page\"><h1>Sumi 墨 · the lock's print, in full colour</h1><p>Not black and white any more: the whole "
    "desktop as a toned silver print. A warm black ground, umber tiles and cards, paper-white ink, sepia for what is "
    "chosen, amber and rust for warnings and alarms, sage for what went well: the colours an old print turns. And depth, all three kinds together: every tile, card and key is a thick slab (its edge shows, the chosen key sits pressed in), floats on a soft shadow that slides away from the pointer as if the light were in your hand, and each panel turns toward the pointer on its own, in perspective; the edges darken in the lock's vignette and the lock's grain lies over it all. The Orbit keeps its look. Every "
    "room, the Orbit, the island and the desktop widgets read them, so choosing Sumi in Settings → Palette turns all of "
    "them at once. Real captures, fixture data; left the fixture palette (Mocha), right Sumi, both the same build.</p></header>\n"
    + swatch_row + lock_ref
    + ('<section class="slot"><div class="label"><b>The tilt</b><span>The same room at rest, and with the pointer near the '
       'top right (the pink ring): each panel turns toward it its own way, the shadows slide away from it.</span></div><div class="pair">'
       f'<div><div class="side"><b>At rest</b></div>{capture("sumi/workspaces.png")}</div>'
       f'<div><div class="side"><b>Pointer top right</b></div>{capture("sumi/lean.png")}</div></div></section>')
    + "\n".join(colour_slot(r, n, d) for r, n, d in SURFACES) + "\n</body></html>\n")

# ---- wave 1 · the tabs (Z260): every room after Home, in Sumi; the Orbit gets colours only --------------------------
# "Before" is the room as it is now in Sumi (the owner said yes to it), so each board shows only the half redesign.
def now(room, marks="", note=""):
    n = f'<div class="abs shotnote">{note}</div>' if note else ""
    return f'<div class="frame"><div class="board"><img class="shot" src="sumi/{room}.png">{marks}{n}</div></div>'


def tab_slot(name, desc, kept, room, before_marks, after_html):
    return (f'<section class="slot"><div class="label"><b>{name}</b><span>{desc}</span><em>{kept}</em>'
            '<button>再生 Replay</button></div><div class="pair">'
            f'<div><div class="side"><b>Before</b> · the room now, in Sumi</div>{now(room, before_marks)}</div>'
            f'<div><div class="side"><b>After</b> · half redesigned</div>{after_html}</div></div></section>')


def cap(text, x, y, delay=.4, style=""):
    return f'<div class="abs cap mv rise" style="left:{x}px;top:{y}px;transition-delay:{delay:.2f}s;{style}">{text}</div>'


def line(x, y, w, delay=.4, faint=False):
    return f'<div class="rule mv draw" style="left:{x}px;top:{y}px;width:{w}px;transition-delay:{delay:.2f}s;{"opacity:.35" if faint else ""}"></div>'


def keys_at(x, y, *keys, delay=.5):
    return f'<div class="abs mv rise" style="left:{x}px;top:{y}px;transition-delay:{delay:.2f}s">' + deck(*keys) + "</div>"


def gauge(label, jp, value, x, y, w, delay, unit="%", lamp=None):
    """A reading as the lock's tuning scale: the name, 0–100 with a needle that swings in from 0, the counter."""
    out = (f'<div class="abs mv rise" style="left:{x}px;top:{y}px;transition-delay:{delay:.2f}s;display:flex;gap:12px;align-items:baseline">'
           f'<span style="font:600 20px var(--sans)">{label}</span><span class="min" style="font-size:14px;color:var(--ink2)">{jp}</span>'
           + (f'<span class="cap" style="color:var(--signal)">{lamp}</span>' if lamp else "") + "</div>"
           + scale(x, y + 26, w, 5, 4, w * value / 100, delay=f"{delay + .1:.2f}s", needle_from=0)
           + counter(f"{value:>3}".replace(" ", "0"), unit, f"left:{x + w + 28}px;top:{y + 32}px"))
    return out


def room(index, content, marks, prev):
    return chrome(index, content, prev=prev, keep_mark=False) + marks + mark(40, 118, 150, 824, RESTYLED + " (chrome board)")


SAMPLE = "<span style='color:var(--ink3)'>(sample tasks: the fixture has none)</span>"

# 02 · Performance: the big % kept; the orbit of pills becomes the lock's tuning scales.
perf = "".join([
    cap("02 — Processor · fixture CPU · 48°C · every 3.0 s", 236, 136, .3),
    f'<div class="abs ital mv travel" style="--from:translateY(-160px);left:220px;top:170px;font-size:380px;font-weight:300;transition-delay:.35s">25%</div>',
    cap("Load, now", 240, 560, .5),
    line(236, 610, 760, .45),
    f'<div class="abs mv rise" style="left:236px;top:630px;font:700 44px/1.1 var(--sans);letter-spacing:-.03em;width:740px;transition-delay:.55s">Room to breathe. For now.</div>',
    *[gauge(n, j, v, 1080, 150 + i * 118, 600, .45 + i * .06) for i, (n, j, v) in enumerate(
        [("CPU", "演算", 25), ("Memory", "記憶", 50), ("GPU", "描画", 10), ("Disk", "円盤", 50), ("Swap", "交換", 0)])],
    line(236, 760, 1620, .6, faint=True),
    cap("Trace · 0–100 · newest → right · 2 of 60 samples", 236, 776, .65),
    '<svg class="abs mv brush-l" style="left:236px;top:800px;transition-delay:.7s" width="1620" height="140">'
    '<polyline fill="none" stroke="#fff" stroke-width="2" points="0,120 120,118 240,110 360,112 480,96 600,104 720,88 840,92 960,70 1080,84 1200,60 1320,72 1440,52 1560,58 1620,40"/>'
    + "".join(f'<line x1="{x}" y1="0" x2="{x}" y2="140" stroke="rgba(255,255,255,.12)"/>' for x in range(0, 1621, 180)) + "</svg>"])
perf_a = room(2, perf, mark(220, 190, 760, 340, KEPT, under=True), prev=1)
page("performance.html", "02 Performance, half redesigned",
     "Kept: the big %, as it is (the light italic), scaled up to a poster. The orbit of pills goes: each reading becomes "
     "one of the lock's tuning scales, its needle swinging in from zero. The trace keeps its job as a plain ruled line.",
     tab_slot("A · The figure and five scales", "The % drops in from above; the scales rise one by one and their needles "
              "swing from 0; the trace is brushed in from the left.", "kept ≈ 30 %", "performance",
              mark(440, 450, 160, 110, KEPT), perf_a))

# 03 · Workspaces: the desk header kept; planets become a row of keys, window cards a typeset index.
wins = [("Fixture", "Fixture window", True), ("Fixture-term", "Fixture terminal", False), ("Fixture-notes", "Fixture notes", False)]
work = "".join([
    f'<div class="abs ital mv travel" style="--from:translateY(-120px);left:232px;top:126px;font-size:150px;font-weight:700;transition-delay:.3s">01</div>',
    cap("Desk · here", 420, 150, .35, "color:#fff"),
    f'<div class="abs mv rise" style="left:420px;top:176px;font:700 40px/1.1 \'Roboto Condensed\',sans-serif;transition-delay:.4s">3 windows · fixture, fixture-term, fixture-notes</div>',
    cap("4 windows · 2 desks lit · a key goes to its desk", 1500, 270, .4),
    keys_at(236, 300, *[key(f"{i:02d}", "●" if i in (1, 3) else "·", down=i == 1, lamp=i in (1, 3), w=156, h=96) for i in range(1, 11)], delay=.45),
    line(236, 450, 1620, .5),
    *[f'<div class="abs mv rise" style="left:236px;top:{470 + i * 140}px;width:1620px;height:130px;transition-delay:{.55 + i * .07:.2f}s">'
      f'<div class="abs cap num" style="left:0;top:20px">{i + 1:02d}</div>'
      f'<div class="abs" style="left:64px;top:4px;font:800 {96 if lit else 72}px/1 var(--sans);letter-spacing:-.04em;color:{"#fff" if lit else "var(--ink2)"}">{n}</div>'
      f'<div class="abs cap" style="left:66px;top:{106 if lit else 84}px">{d}{" · focused" if lit else ""}</div>'
      + (f'<div class="abs" style="right:0;top:20px">' + deck(key("集中", "◉", down=True, lamp=True, w=96), key("移動", "→", w=96)) + "</div>" if lit
         else f'<div class="abs" style="right:0;top:20px">' + deck(key("集中", "◉", w=96), key("移動", "→", w=96)) + "</div>")
      + '<div class="hair" style="left:0;right:0;bottom:0"></div></div>' for i, (n, d, lit) in enumerate(wins)]])
work_a = room(3, work, mark(232, 140, 1100, 110, KEPT, side="right") + mark(236, 300, 1600, 102, NEW, "new", under=True), prev=2)
page("workspaces.html", "03 Workspaces, half redesigned",
     "Kept: the desk's header, the big numeral and its windows in one line, as it is, scaled up. The planets go: the ten "
     "desks are a row of keys, lit where windows live, pressed for the one you are on. The slanted italic window cards "
     "become a typeset index, the focused window set largest.",
     tab_slot("A · Keys for desks, an index for windows", "The numeral drops in; the keys rise as one deck; the windows "
              "rise row by row.", "kept ≈ 20 %", "workspaces", mark(100, 125, 580, 95, KEPT), work_a))

# 04 · Devices: nothing striking; the layout stays, everything inside it is the lock's.
dev = "".join([
    keys_at(236, 132, key("無線", "Wi-Fi · on · fixture-net · 192.0.2.10", down=True, lamp=True, w=760, h=120, cls="big"), delay=.3),
    keys_at(1020, 132, key("青歯", "Bluetooth · on · fixture headset · 70%", down=True, lamp=True, w=760, h=120, cls="big"), delay=.35),
    cap("Power", 236, 290, .4), keys_at(236, 318, key("省電", "Saver", w=110), key("均衡", "Balanced", down=True, lamp=True, w=110), key("性能", "Performance", w=110), delay=.42),
    gauge("Output", "出力", 40, 236, 420, 420, .45),
    cap("Fixture speakers ›", 236, 492, .5, "color:#fff"), line(236, 520, 520, .5, faint=True),
    gauge("Microphone", "入力", 60, 236, 560, 420, .5, lamp="muted"),
    cap("Fixture microphone ›", 236, 632, .55, "color:#fff"), line(236, 660, 520, .55, faint=True),
    gauge("Display", "輝度", 50, 236, 700, 420, .55),
    f'<div class="abs num mv travel" style="--from:translateY(-160px);left:860px;top:300px;font:800 300px/1 var(--sans);letter-spacing:-.07em;transition-delay:.4s">64</div>',
    cap("% · on battery · about 3 h 10 m", 880, 620, .5),
    scale(880, 660, 520, 11, 1, 520 * .64, delay=".6s", needle_from=0),
    cap("Mixer", 1500, 290, .45, "color:#fff"),
    gauge("Fixture player", "再生", 80, 1500, 330, 240, .5),
    keys_at(1500, 450, key("夜", "Night", w=86), key("静", "Quiet", w=86), key("覚", "Awake", w=86), delay=.55),
    line(236, 820, 1620, .6, faint=True),
    keys_at(236, 846, key("撮影", "Capture", w=110), key("録画", "Record", lamp=True, w=110), delay=.65),
    counter("192.0.2.10", "· copy", "left:1500px;top:862px")])
dev_a = room(4, dev, "", prev=3)
page("devices.html", "04 Devices, half redesigned",
     "Nothing kept: nothing here is striking, so the layout stays where it is (two switches on top, levels on the left, "
     "the machine in the middle, the mixer on the right) and everything inside it changes. The blue tiles become two long "
     "keys with lamps, the round sliders the lock's tuning scales, the dropdowns ruled lines, and the ringed planet the "
     "battery as a big figure.",
     tab_slot("A · The same layout, as a deck", "The two switches rise first; the scales' needles swing from 0; the "
              "battery figure drops in.", "nothing kept · layout kept", "devices", "", dev_a))

# 05 · Tasks: the big numeral kept; the checkbox list becomes numbered rules with a key each.
tasks = [("Fixture task one", "@inbox · today", False), ("Fixture task two", "@study · Fri", False), ("Fixture task three", "@inbox · done", True)]
task = "".join([
    cap("Open · tasks " + SAMPLE, 236, 136, .3),
    f'<div class="abs mv travel" style="--from:translateY(-200px);left:228px;top:150px;font:italic 300 320px/1 \'JetBrains Mono\',monospace;letter-spacing:-.06em;transition-delay:.35s">02</div>',
    *[counter(v, n, f"left:{236 + i * 150}px;top:540px") for i, (v, n) in enumerate([("01", "today"), ("00", "late"), ("01", "done")])],
    f'<div class="abs mv rise" style="left:236px;top:600px;font:italic 400 30px/1.3 \'JetBrains Mono\',monospace;color:var(--ink2);transition-delay:.5s">one thing,<br>then another.</div>',
    f'<div class="abs mono mv rise" style="left:860px;top:150px;width:996px;padding-bottom:10px;border-bottom:1px solid #fff;font-size:22px;color:var(--ink3);transition-delay:.4s">› new task @list !due</div>',
    *[f'<div class="abs mv rise" style="left:860px;top:{230 + i * 150}px;width:996px;height:140px;transition-delay:{.45 + i * .07:.2f}s;{"opacity:.45" if done else ""}">'
      f'<div class="abs cap num" style="left:0;top:18px">{i + 1:02d}</div>'
      f'<div class="abs" style="left:56px;top:6px;font:700 52px/1.1 var(--sans);letter-spacing:-.035em;{"text-decoration:line-through" if done else ""}">{t}</div>'
      f'<div class="abs cap" style="left:58px;top:76px">{c}</div>'
      f'<div class="abs" style="right:0;top:16px">' + deck(key("完了", "✓", down=done, lamp=done, w=86)) + "</div>"
      '<div class="hair" style="left:0;right:0;bottom:0"></div></div>' for i, (t, c, done) in enumerate(tasks)],
    keys_at(860, 820, key("進行", "In progress", down=True, lamp=True, w=130), key("完了", "Finished", w=130), key("全部", "Everything", w=130), delay=.6),
    keys_at(1600, 820, key("集中", "Begin focus", w=150, lamp=True), delay=.65)])
task_a = room(5, task, mark(228, 170, 470, 310, KEPT, under=True), prev=4)
page("tasks.html", "05 Tasks, half redesigned",
     "Kept: the big numeral (the thin italic mono) and its aside, scaled up into the lead. The plain checkbox list becomes "
     "numbered rules with the task set large and one key to finish it; the filters and Begin focus are keys. Sample tasks, "
     "since the fixture has none.",
     tab_slot("A · The count, then the list", "The numeral drops in; the new-task line draws; each task rises out of "
              "its rule.", "kept ≈ 25 %", "tasks", mark(1420, 265, 100, 90, KEPT), task_a))

# 06 · Timers: the diagonal and the reading kept; the empty field goes, presets become keys.
tim = "".join([
    cap("06 — Countdown · focus 25:00 · held", 236, 136, .3),
    f'<div class="abs ital mv travel" style="--from:translateX(-300px);left:220px;top:300px;font-size:330px;font-weight:700;transition-delay:.35s">25:00</div>',
    cap("Remaining · countdown", 240, 270, .4, "color:#fff"),
    '<svg class="abs mv brush" style="left:1100px;top:130px;transition-delay:.3s" width="260" height="810"><line x1="250" y1="0" x2="10" y2="810" stroke="#fff" stroke-width="2"/></svg>',
    cap("Future / 100%", 1380, 150, .45), cap("Now", 1100, 900, .45),
    scale(236, 690, 900, 7, 4, 900 * 25 / 60, delay=".6s", needle_from=0, labels=["0", "10", "20", "30", "40", "50", "60"]),
    cap("Mode", 1420, 300, .45, "color:#fff"),
    keys_at(1420, 330, key("倒数", "Countdown", down=True, lamp=True, w=104), key("集中", "Focus", w=104), key("計時", "Stopwatch", w=104), delay=.5),
    keys_at(1420, 410, key("時間", "Session", w=104), delay=.52),
    cap("Presets", 1420, 520, .55, "color:#fff"),
    keys_at(1420, 550, *[key(j, g, w=80, down=g == "25") for j, g in [("五", "5"), ("十五", "15"), ("廿五", "25"), ("四五", "45"), ("足す", "+1")]], delay=.55),
    keys_at(1420, 800, key("戻す", "Reset", w=110), key("開始", "Start", lamp=True, w=200, cls="big"), delay=.6)])
tim_a = room(6, tim, mark(1100, 130, 260, 810, KEPT, side="right") + mark(220, 300, 860, 330, KEPT, under=True), prev=5)
page("timers.html", "06 Timers, half redesigned",
     "Kept: the diagonal and the big reading, as they are (the bold italic), the reading scaled up until it fills the "
     "left page. The empty grey field goes; the diagonal now cuts the room itself. A dial of minutes sits under the "
     "reading; the modes and pill presets become keys.",
     tab_slot("A · The reading and the cut", "The diagonal is drawn top to bottom; the reading slides in from the left "
              "along its line; the dial's needle swings to 25.", "kept ≈ 35 %", "timers",
              mark(1050, 215, 170, 700, KEPT, side="right") + mark(220, 375, 160, 95, KEPT, under=True), tim_a))

# 07 · Clips: the paper cards kept, restyled: the deck's paper, square, with an obi.
clips = [("文字", "Text · 2", "fixture clip text"), ("画像", "Image · 1", "[[ binary data 1 KiB png 8x8 ]]")]
clip = "".join([
    f'<div class="abs mono mv rise" style="left:236px;top:140px;width:1000px;padding-bottom:10px;border-bottom:1px solid #fff;font-size:22px;color:var(--ink3);transition-delay:.3s">› search the archive</div>',
    keys_at(1400, 122, key("全部", "All", down=True, lamp=True, w=110), key("固定", "Pinned", w=110), key("画像", "Images", w=110), delay=.35),
    cap("2 records · local archive · pins retained", 236, 196, .4),
    *[f'<div class="sheet mv rise" style="left:{236 + i * 820}px;top:250px;width:780px;height:300px;transition-delay:{.45 + i * .08:.2f}s">'
      f'<div class="obi">{j}</div>'
      f'<div class="abs cap" style="left:56px;top:24px;color:#555">{c}</div>'
      f'<div class="abs" style="left:56px;top:60px;right:32px;font:700 52px/1.1 \'Roboto Condensed\',sans-serif">{t}</div>'
      '<div class="abs" style="left:56px;right:32px;bottom:22px;display:flex;gap:24px;font:600 16px var(--sans);border-top:1px solid #111;padding-top:12px">'
      '<span>Copy</span><span>Pin</span><span style="margin-left:auto">Delete</span></div></div>' for i, (j, c, t) in enumerate(clips)],
    f'<div class="abs min tate mv unroll" style="right:64px;top:600px;font-size:96px;line-height:1;transition-delay:.5s">断片</div>',
    cap("Fragments, retained.", 236, 600, .55)])
clip_a = room(7, clip, mark(236, 250, 1600, 300, RESTYLED + " (the deck's paper, square, an obi)", under=True), prev=6)
page("clips-room.html", "07 Clips, half redesigned",
     "Kept, restyled: the paper cards. They stay paper, but the deck's white paper, square, with the lock's obi down "
     "the left naming the kind (文字 text, 画像 image); the cream and green and the cut corners go. The filters become "
     "keys, the search a ruled line.",
     tab_slot("A · Paper on the desk", "The search line draws; the cards rise one after another, each with its obi.",
              "kept ≈ 40 %, restyled", "clipboard", mark(120, 195, 1600, 165, KEPT), clip_a))

# 08 · Inbox: the timeline kept; the slanted card becomes a headline (Z256's notifications).
inbox = "".join([
    f'<div class="abs ital mv travel" style="--from:translateY(-120px);left:232px;top:124px;font-size:110px;font-weight:700;transition-delay:.3s">01</div>',
    cap("Unread · from fixture", 380, 150, .35, "color:#fff"),
    keys_at(1500, 126, key("静音", "Quiet off", w=110), key("既読", "Mark read", w=110), delay=.35),
    crop_of("notifications.png", 206, 216, 1600, 474, 236, 250, scale=1.0, cls="mv rise", style="mix-blend-mode:lighten;transition-delay:.4s", src="sumi"),
    line(236, 790, 1620, .5),
    cap("Fixture · 05:30", 236, 806, .55),
    f'<div class="abs mv brush-l" style="left:230px;top:832px;font:800 104px/1 var(--sans);letter-spacing:-.045em;transition-delay:.6s">Calibration notice.</div>',
    cap("Fixture body text.", 1300, 830, .65, "font-size:20px;color:#fff"),
    keys_at(1300, 870, key("消去", "Dismiss", w=110), key("開く", "Open center", w=150), delay=.7)])
inbox_a = room(8, inbox, mark(236, 250, 1600, 474, KEPT, under=True), prev=7)
page("inbox.html", "08 Inbox, half redesigned",
     "Kept: the timeline, exactly as it is. The slanted card under it goes: the message is set as a headline across the "
     "room, the way the island's notices are since Z256; its actions are keys.",
     tab_slot("A · The day's timeline and a headline", "The timeline rises; the rule draws; the headline is brushed in "
              "from the left.", "kept ≈ 45 %", "notifications", mark(200, 210, 1610, 480, KEPT), inbox_a))

# 09 · Codex: the keyboard kept; the mono caps become a typeset index.
binds = [("Utilities", [("Super V", "Clipboard history"), ("Super Shift S", "Screen snip"), ("Ctrl Print", "Screenshot to file")]),
         ("Window", [("Super Q", "Close")]), ("Apps", [("Super Enter", "Terminal")])]
codex = "".join([
    f'<div class="abs mv travel" style="--from:translateY(-120px);left:232px;top:118px;font:800 150px/1 var(--sans);letter-spacing:-.05em;transition-delay:.3s">Keys</div>',
    f'<div class="abs min mv rise" style="left:640px;top:150px;font-size:72px;transition-delay:.35s">鍵</div>',
    keys_at(1500, 140, key("鍵", "Keys", down=True, lamp=True, w=110), key("要素", "Elements", w=110), delay=.35),
    crop_of("codex.png", 150, 195, 870, 330, 236, 300, scale=1.3, cls="mv rise", style="mix-blend-mode:lighten;transition-delay:.4s", src="sumi"),
    cap("All binds · 5", 1420, 300, .45, "color:#fff"),
    *[f'<div class="abs mv rise" style="left:1420px;top:{340 + sum(len(b) for _, b in binds[:i]) * 64 + i * 64}px;width:436px;transition-delay:{.5 + i * .06:.2f}s">'
      f'<div style="font:700 26px var(--sans);letter-spacing:-.02em;border-bottom:1px solid #fff;padding-bottom:6px">{g}</div>'
      + "".join(f'<div style="display:flex;align-items:center;gap:14px;height:56px;border-bottom:1px solid var(--hair)">'
                + "".join(f'<span class="key mini" style="height:30px"><span class="g">{k}</span></span>' for k in combo.split())
                + f'<span style="margin-left:auto;font:500 18px var(--sans)">{what}</span></div>' for combo, what in b)
      + "</div>" for i, (g, b) in enumerate(binds)]])
codex_a = room(9, codex, mark(236, 300, 1131, 429, KEPT, under=True), prev=8)
page("codex.html", "09 Codex, half redesigned",
     "Kept: the keyboard of real keys, as it is, scaled up. The mono caps everywhere go: the title is set large, and "
     "the binds are a typeset index whose keys are small keys, the same caps as the board.",
     tab_slot("A · The board and its index", "The title drops in; the board rises; the index rises group by group.",
              "kept ≈ 40 %", "codex", mark(140, 185, 890, 350, KEPT), codex_a))

# The Orbit: colours only (the owner: "dont mess with the overview, only change its colors"). Sumi already does it.
(OUT / "orbit.html").write_text(
    '<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><title>Half redesign · the Orbit</title>\n'
    '<link rel="stylesheet" href="../editorial-pilot/board.css"><link rel="stylesheet" href="half.css">'
    '<script src="../editorial-pilot/board.js"></script></head><body>\n'
    "<header class=\"page\"><h1>The Orbit, colours only</h1><p>Layout, tiles, rings, tilt, motion and type stay exactly "
    "as they are. Sumi alone does the rest: the navy ground goes warm black, the lavender tile sepia, the "
    "tiles umber. No code change to the Orbit. Real captures, the same build.</p></header>\n"
    '<section class="slot"><div class="label"><b>Before | after</b><span>Left the fixture palette, right Sumi.</span></div><div class="pair">'
    f'<div><div class="side"><b>Before</b> · the fixture palette (Mocha)</div>{capture("before/rooms/orbit.png")}</div>'
    f'<div><div class="side"><b>After</b> · Sumi</div>{capture("sumi/orbit.png")}</div></div></section>\n</body></html>\n')

TABS = [("orbit", "The Orbit", "colours only: nothing else changes"), ("chrome", "Panel chrome", "the room name, set straight (A, B)"),
        ("media", "01 Media", "the huge title; the lock's deck brought in"), ("performance", "02 Performance", "the big %"),
        ("workspaces", "03 Workspaces", "the desk's header"), ("devices", "04 Devices", "nothing; the layout"),
        ("tasks", "05 Tasks", "the big numeral"), ("timers", "06 Timers", "the diagonal and the reading"),
        ("clips-room", "07 Clips", "the paper cards, restyled"), ("inbox", "08 Inbox", "the timeline"), ("codex", "09 Codex", "the keyboard")]

# ---- index ----------------------------------------------------------------------------------------------------------
PICKED = [("sumi", "Sumi 墨 · the lock's colours", "yes: the whole desktop in one palette"), ("home", "00 Home", "yes: the portrait and the media strip")]
WAVE2 = [("settings", "Settings", "the numbered tabs"), ("session", "Session card", "the row of five, as keys (A, B)"),
         ("clips", "Clips quick paste", "nothing kept; one new loud part"), ("desk", "Desktop music widget", "the lyric slip")]


def index(file, title, intro, boards):
    (OUT / file).write_text(
        '<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><title>Half redesign · ' + title + '</title>\n'
        '<link rel="stylesheet" href="../editorial-pilot/board.css"><link rel="stylesheet" href="half.css"></head><body>\n'
        f'<header class="page"><h1>Half redesign · {title}</h1><p>{intro}</p></header>\n<ol class="index">'
        + "".join(f'<li><a href="{f}.html"><img src="{f}.png" alt=""><span class="num">{i + 1:02d}</span><b>{n}</b><em>Kept: {k}</em></a></li>'
                  for i, (f, n, k) in enumerate(boards)) + "</ol>\n</body></html>\n")


index("index-wave1.html", "wave 1 · the tabs",
      "Picked already: Sumi and Home (first two). Then the Orbit (colours only) and every tab in the panel's order, each "
      "shown in Sumi: the room now on the left, the half redesign on the right; the kept part is marked 残す / KEPT on "
      "both. Answer per board: yes, no, or keep something else.", PICKED + TABS)
index("index-wave2.html", "wave 2 · the rest", "Drawn early, before the brief moved them to wave 2; they wait their turn.", WAVE2)


# ---- Depth: three kinds, the same room (owner: "none of them have any real depth tho") ------------------------------
def depth_room(kind):
    """Devices in Sumi, drawn three ways: slabs (thick objects), layers (heights and focus), tilt (a 3D room)."""
    tiles = [("Wi-Fi", "fixture-net · 192.0.2.10", 236, 150, 700, 170, True), ("Bluetooth", "fixture headset · 70%", 980, 150, 700, 170, True)]
    keys = [("Saver", 236), ("Balanced", 366), ("Performance", 496)]
    rows = [("Output", 40, 380), ("Microphone", 60, 500), ("Display", 50, 620)]
    out = [f'<div class="d-{kind}">', '<div class="d-ground"></div>']
    for n, c, x, y, w, h, on in tiles:
        out.append(f'<div class="d-obj d-tile mv rise" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;--z:3">'
                   f'<div class="d-face" style="background:#d9b98a;color:#1c1814"><b style="font:800 56px/1 var(--sans);letter-spacing:-.03em">{n}</b>'
                   f'<span class="cap" style="color:#1c1814;display:block;margin-top:8px">{c}</span><span class="cap" style="position:absolute;right:24px;top:20px;color:#1c1814">ON</span></div></div>')
    for n, x in keys:
        on = n == "Balanced"
        out.append(f'<div class="d-obj d-key mv rise" style="left:{x}px;top:{350 if False else 345}px;width:124px;height:64px;--z:{1 if on else 2}">'
                   f'<div class="d-face" style="background:{"#d9b98a;color:#1c1814" if on else "#2b251e;color:#f2ebde"}">{n}</div></div>')
    for n, v, y in rows:
        out.append(f'<div class="d-obj d-card mv rise" style="left:236px;top:{y + 60}px;width:560px;height:100px;--z:2">'
                   f'<div class="d-face" style="background:#1c1814;color:#f2ebde"><b style="font:600 22px var(--sans)">{n}</b>'
                   f'<span class="d-well"><span style="width:{v}%"></span></span><span class="cap num" style="position:absolute;right:20px;top:16px">{v}%</span></div></div>')
    out.append('<div class="d-obj d-big mv rise" style="left:900px;top:420px;width:760px;height:420px;--z:4">'
               '<div class="d-face" style="background:#1c1814;color:#f2ebde"><div class="cap">Battery · on battery · about 3 h 10 m</div>'
               '<div style="font:800 300px/1 var(--sans);letter-spacing:-.07em;margin-top:6px">64<span style="font-size:80px;color:#d9b98a">%</span></div></div></div>')
    out.append('<div class="grain"></div><div class="d-vig"></div></div>')
    return "".join(out)


DEPTHS = [("slabs", "A · Slabs", "Every tile is a thick object, like the lock's keys and the record sleeve: you see its edge, it throws a long soft shadow, and the chosen key is pressed in. Things you touch feel solid."),
          ("layers", "B · Layers", "The room is stacked in heights, like paper cut-outs held over each other: the far layer sinks back and goes soft and dark, the near one lifts with a big shadow. Depth of field, as on the lock's frosted poster."),
          ("tilt", "C · Tilt", "The whole room is a real 3D space, like the Orbit you love: it leans back in perspective, each part floats at its own height, and it turns gently toward the pointer. Move the mouse over it.")]
(OUT / "depth.html").write_text(
    '<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><title>Half redesign · depth</title>\n'
    '<link rel="stylesheet" href="../editorial-pilot/board.css"><link rel="stylesheet" href="half.css"><link rel="stylesheet" href="depth.css">'
    '<script src="../editorial-pilot/board.js"></script><script src="depth.js"></script></head><body>\n'
    '<header class="page"><h1>Depth, three ways</h1><p>The same room (Devices, in Sumi) drawn with three different kinds of '
    'depth. Pick one, or mix them ("A\'s keys with C\'s tilt"); whichever you pick goes into every room.</p></header>\n'
    + "\n".join(f'<section class="slot"><div class="label"><b>{t}</b><span>{d}</span><button>再生 Replay</button></div>'
                f'<div class="frame"><div class="board">{depth_room(k)}</div></div></section>' for k, t, d in DEPTHS)
    + "\n</body></html>\n")
