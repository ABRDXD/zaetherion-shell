# The Fluid lock screen: "poster and deck" (owner's pick, 3 Dec 2026)

The owner's words: "THIS COULD BE AN INSANE LOCK SCREEN FOR ZAETHERION". This design replaces Impasto's plain lock
look, which Astra ported on `codex/fluid-lock-dock` (`25e7efa`), for the music state. The owner chose the look;
everything below is its spec.

- **Live reference:** https://claude.ai/artifact/T69D94H4goMMsZh6mQacEj (the owner's private design canvas). The
  "At rest" board is the design; the second row tests it on loud and very bright covers.
- **Source of the reference:** `reference.dc.html`, the HTML of that board. Read it for any number that isn't
  given here. The covers (`sun.svg`, `art.svg`) and the grain are original placeholder art, not shipped assets.
- **Lyrics and titles in the reference are invented placeholders.** On the real screen they come from the host
  (`lock.track`, `lock.lyricLines`).

All sizes are at 1920×1080. Scale with the screen, as the lock does now (`unit`).

## Rejected, so don't drift back

- A "lyric booklet" rebuild was tried and rejected as "worse and more modern": Bodoni time printed as 21時30分,
  vertical lyric columns with readings over the kanji, and no visible controls.
- An "unslop" clean-up was rejected for the same reason.
- No round objects: no discs, pills or circular buttons, and no spinning record. The owner asked for this twice.
- No generic app controls, such as white pill buttons or a rounded slider with a dot.
- Monochrome: the whole screen is grayscale (`filter: grayscale(1)` in the reference). Any cover goes black and white.

## Layers, back to front

1. **Ground:** the cover, zoomed far past recognition. Two copies sit in an 800 px box scaled 2.2–2.8×. They drift
   and turn in opposite directions, over 46 s and 61 s, with ease-in-out, and are blurred only lightly (10 px).
   The second copy is at 0.55 opacity, blended by difference. If motion is reduced, nothing drifts.
2. **Scrim:** black over the ground. The reference sets its opacity per cover (0.3 dark, 0.45 loud, 0.6 very
   bright). **On the real screen, measure the cover's brightness.** Then a darker edge, from transparent at 40% to
   0.5 black at the corners.
3. **Frost behind the type only:** one layer blurring what's behind it by 64 px and darkening it to 0.8. Its mask
   is a cluster of seven soft ellipses (in `reference.dc.html`, `.frost`) round the hours, the minutes and the
   lyric, so the edge is irregular and has no visible border. Each ellipse is full at 28%, 0.7 at 50%, 0.35 at 72%,
   then gone. The cover stays nearly sharp everywhere else.
4. **Grain:** fractal noise at 0.09 opacity, overlay blend.
5. **Print marks:** crop corners and a centre cross, 1 px at 0.4 white. No circle.

## Type

- **Hours:** the "window" effect, the centrepiece. They are 700 px Inter Tight, line height 560, tracking −0.07em,
  tabular figures, at (40, 40). They're filled with the **sharp cover** (the cover image clipped to the glyphs,
  820 px placed at −20, −40), with a soft shadow (0 10 40, 0.45 black).
  - The weight follows the day: `wght = 300 + 600·sin(π·minuteOfDay/1440)`, so they're light at night and heavy at
    noon.
- **Minutes:** 260 px Inter Tight weight 200, white, at (812, 372), line height 208, on the same baseline as the
  hours.
  - Under them, a 236×2 line that fills across each minute: the seconds without a ticking number.
  - Above them, 14 px: "01 — Thursday 3 December".
- **Vertical title column, right edge** (64 in from the top and right):
  - the song title in Shippori Mincho 800, 64 px, set top to bottom;
  - beside it, the date in kanji (十二月三日　木曜日) at 18 px.
- **Lyric:** from (64, 640), 1300 wide.
  - The previous line is above it at 22 px, 0.45 opacity, and the next line is below it at 22 px, 0.6.
  - The sung line is large:
    - **Japanese:** Shippori Mincho 800, 68 px, tracking 0.04em. Characters fill from 0.3 to full white as sung.
      The small lines use Zen Kaku Gothic New.
    - **Latin:** Inter Tight 760, 76 px, tracking −0.035em. Each word is a 1.4 px outline that fills solid as it is
      sung.
  - Use word timing when the line has it (`LyricLine.words`); otherwise split the line's time evenly.

## The deck: the music controls along the bottom, the part the owner loved

- A shadow rises 220 px from the bottom edge so the controls sit below the poster.
- A 1 px rule at y 936, then a 12-column grid (64 margins, 24 gutters) from y 952, 104 tall.
- **Cover, columns 1–4:**
  - a 96 px square sleeve with real depth (top inner highlight, shadows 0 2 4 and 0 16 32);
  - two inner sleeves behind it, stepped 14 px and 28 px to the right, in #2b2b2b and #1b1b1b;
  - **an obi (帯):** a 17 px paper band (#efefec) down the sleeve's left edge, 8 px in, carrying the title and
    artist in 9 px vertical Mincho.
  - Next to the sleeve: the title at 20 px weight 650, and the artist at 14 px.
- **Progress, columns 5–8: a radio tuning scale, not a slider.**
  - Ticks every 10 s: 6 px tall, 11 px at each 30 s, 18 px at each minute.
  - The minute numbers (0 1 2 3) sit under the long ticks at 11 px.
  - One 2 px white needle, 34 tall, marks the position.
- **Transport, columns 9–10: three joined piano keys in one dark frame, like a cassette deck.**
  - The frame is #070707 with a sunken shadow and 3 px padding.
  - Each key is 72×60, corner radius 1 px, with a gradient from #3d3d3d to #1b1b1b, a top highlight and a 3 px
    hard base.
  - Each key carries a 16 px glyph over its label in 12 px Mincho: **前曲** (previous song), **再生** (play),
    **次曲** (next song).
  - **The play key latches down while playing:** it sits 3 px lower and darker, and its 14×3 lamp is lit. A second
    press releases it, which pauses.
  - Any key presses 3 px down while held.
- **Counter, columns 11–12:** a tape counter, mm ss in four sunken windows (20×30, 18 px figures), then
  "/ 3:34" (the length), with the battery under it.

## Behaviour

- **What to keep from Astra's port (`codex/fluid-lock-dock`):**
  - wake and rest;
  - the password field and pill;
  - power arming: two presses within `Session.ARM_MS`;
  - fading out when unlocking;
  - the island lock notch.
- **What this design replaces:** only the music look (ground, clock, lyric and deck). The look with no music
  playing is still open; the owner hasn't picked one.
- **Data:**
  - `lock.track`: `artUrl`, `title`, `artist`, `length` and `playing`;
  - `lock.lyricLines` and `lock.lyricIndex`;
  - `lock.lyricClock.now()` for the position;
  - `lock.media("previous" | "next" | "toggle")`.
- **ZÆTHERION has no Japanese title.** In the vertical column and the obi, use `track.title` as it is. Latin
  titles set vertically are fine.
