# ZÆTHERION's language: Japanese editorial × Swiss type

One page. Every number comes from the deck lock (Z253, `docs/design/lock-deck/README.md`) unless marked *proposed*.
Sizes at 1920×1080; scale with the screen (`unit`). Proposed by Claude B, 5 Dec 2026; **the owner decides the look.**
The audit behind it: `docs/audits/editorial-2026-12.md`.

**The idea in one line:** every surface is a printed sheet. Type does the work, the grid holds it, objects are real,
and nothing just appears.

## 1. Grid and margins

- **Margins: 64** on any sheet that touches the screen's edge; **120** for a form on a poster (the lock's strip).
- **12 columns, 24 gutters** inside the margins. A panel, a launcher and a widget each use the same grid scaled to
  their width (*proposed*: below 640 wide, 6 columns, 16 gutters, 24 margins).
- **Asymmetry:** content hangs off the left columns; the right is a field or a tate column. No centred layouts.
- **Baseline 4** (kept from `Design.baseline`). Spacing is a multiple of 8: 8 · 16 · 24 · 40 · 64 · 120.
- **Captions hang off the grid:** 14 px, aligned to a column edge, above or below what they name.

## 2. Type

Three faces, each with one job. No others.

| Role | Face | Sizes | Rules |
|---|---|---|---|
| **Display** (numbers, titles) | Inter Tight | 700 · 260 · 120 · 76 · 40 · 26 | Tracking −0.07em at 260+, −0.035em at 76. Weight follows the job: 200 for a quiet second number, 700–900 for the one that matters (the hours by the day, Z253). Tabular figures. |
| **Tate and seals** | Shippori Mincho 800 | 168 · 64 · 18 (keys 12–14) | Set top to bottom at a right margin. Kanji names, not decoration: a room's name, a season, a key's label (前曲, 解錠). |
| **Captions and readouts** | Inter Tight 500 | 22 · 18 · 14 · 11 | Sentence case. *Proposed:* JetBrains Mono only inside recessed readout windows (the tape counter) and the command line. |

- **Ratio:** one element per sheet is at least **20×** the caption (the lock is 50×). Nothing between 26 and 76
  except one title size (*proposed*: 40), so steps read as steps.
- **No italic, no all caps** for labels. Caps only for a two-letter code or a seal.
- **Tate rules:** only for Japanese, or a Latin title the lock already sets vertically. A tate column stands 64 in
  from the top and right, with its reading or caption beside it at 1/8 the size.

## 3. Ink, paper and one signal

- **Ink** white at 1.0 (primary), 0.6 (next), 0.45 (context), 0.4 (marks). **Ground** black, with the image under a
  scrim (0.28–0.6) and grain at 0.09.
- **Paper** #efefec, for an obi, a slip or an inverted strip only.
- **One signal**, a single colour for "this needs you now" (a late task, a critical notice, an armed power key).
  *Proposed:* the palette's accent, used nowhere else. Everything else is greyscale; images go monochrome.
- `Design`'s palette roles stay for the owner's palettes, but a sheet uses only ink, ground, paper, signal.

## 4. Print marks and rules

- Crop corners at the four corners of a sheet, and a centre cross where a sheet is a poster: 1 px at 0.4.
- **One rule per sheet** drawn across, at a grid line: things rise out of it. Hairlines (1 px at 0.15) for tables.
- Grain on every ground. **No** glows, halos, dotted rings, gradients on type, glass or shadows except the deck's
  object shadows.
- The −12° cut survives only as a **crop**: a 78° edge where a poster numeral or image is cut, never a sheared card.

## 5. Real-object controls

Every control is a thing with weight. Corner radius **1**; nothing round.

| Instead of | Use |
|---|---|
| a button | a **piano key** (72×60, #3d3d3d → #1b1b1b, 3 px hard base, presses 3 px; label in Mincho over a 16 px glyph) |
| a toggle | a **latching key** with a 14×3 lamp |
| a slider | a **tuning scale** (ticks 6 / 11 / 18 px, one 2 px needle) |
| a number | a **tape counter** (sunken 20×30 windows, 18 px figures) |
| a chip or tag | an **obi** (paper band, vertical 9 px Mincho) or an inverted paper slip |
| a list row | a **ruled line** with a hanging number (01, 02 …) at caption size |
| a card | nothing: type on the ground, separated by space and a rule |

## 6. The motion rule

*"Everything should come from somewhere."* (owner, 5 Dec)

- **One curve**, `cubic-bezier(.76,0,.18,1)` (`Motion.wakeCurve`), 0.6–1.3 s for a sheet, 0.2 s for a key.
- **Every entrance has a source:** it rises out of a rule, travels from where it was (the hours to their corner),
  unrolls from a column edge, or is brushed in along its stroke. **No fade in place, no pop, no scale from zero.**
- Exits retrace the entrance, faster (0.9 s for a sheet, Z253).
- Staggered by 0.04–0.25 s in reading order. Reduced motion: every part at its end at once.

## Mapping the existing tokens (`view/ui/Design.qml`, `docs/fart/MONTAGE.md` §2)

| Token | Now | Verdict |
|---|---|---|
| `sans` "Roboto Condensed" | condensed, often italic | **change** → Inter Tight (`FluidTokens.deckSans` already finds it) |
| `mono` JetBrains Mono | every label, in caps | **change** to readouts and the command line only |
| *(none)* | | **add** `mincho` = `FluidTokens.deckMincho` |
| `caption` 12 | 57 uses | **change** → 14 |
| `control` 15, `body` 16 | | **merge** → 18 |
| `readout` 26 | | **keep** |
| `figure` 34, `headline` 42 | | **merge** → 40 |
| `display` 72 | 4 uses | **change** → 120, and **add** `poster` 260 for the one number per sheet |
| `radiusSmall` 0, `radiusControl` 1 | | **keep** |
| `radiusCard` 2, `radiusPanel` 24 | | **drop** → 1 and 0 |
| `shear` −12°, `slope` 78° | 42 uses | **change** to the crop edge only (§4) |
| `baseline` 4, `minHit` 24 | | **keep** |
| `accent` + `warm`, `danger`, `highlight`, `success` | five accents in a room | **change** → one signal; the rest become ink levels |
| `islandFill` navy | | **drop** → black ground |
| Motion's Z247 carry language | | **keep**, add the source rule above |
