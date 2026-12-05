# Editorial audit: every Angular surface against the lock · Dec 2026

Brief: `docs/B_EDITORIAL_BRIEF.md`. Owner, 5 Dec: "ZAETHERION is all over the place, feels too plain still, doesn't
follow the original idea of japanese editorial, swiss type, aesthetic."

**The yardstick is the deck lock** (Z253, Z255; `docs/design/lock-deck/README.md`). At 1920×1080:

| Lock trait | Value |
|---|---|
| Margin | 64 (deck, music), 120 (password strip, wake rule) |
| Grid | 12 columns, 24 gutters, 64 margins (the deck) |
| Display | Inter Tight 700 px hours (wght 300–900 by the day), 260 px minutes at wght 200 |
| Tate | Shippori Mincho 800, 168 (season) / 64 (title); readings 22, terms 16 |
| Captions | 14 px; small print 14; lyric context 22 |
| Readouts | four sunken windows 20×30, 18 px figures |
| Colour | grayscale only; white ink at 1.0 / 0.6 / 0.45 / 0.42 / 0.4; paper #efefec for the obi |
| Radius | 1 px on keys; everything else square |
| Marks | crop corners + centre cross, 1 px at 0.4 white; one 1 px rule across; grain 0.09 overlay |
| Objects | piano keys (72×60, 3 px base), tuning scale with needle, tape counter, obi |
| Motion | one curve `cubic-bezier(.76,0,.18,1)`; everything rises from a rule, travels or is brushed in |

Verdicts: **fits** (could sit next to the lock), **drifts** (right family, wrong numbers), **fights** (another idea).

## Surfaces

Captures: `docs/captures/editorial-audit/` — `rooms/` (`tools/shots.py --size 1920x1080`, fixture, Mocha),
`island/` (an offscreen harness on `IslandSurface`, the same `smoke.prepare` path as `shots.py`; motion off),
`catalogue/` (`tools/catalogue.py`), `desktop/` (the approved study renders the widgets were built from: `tools/*-study/`).
Not captured, because ZÆTHERION has no such surface: **polkit** and **login** (DMS draws both, Z224/Z237). The
**header OSD** needs the panel's header slot; the island's own volume face wasn't reachable offscreen (listed from code).

### Seen all day

| # | Surface | Verdict | Why |
|---|---|---|---|
| 1 | **Island at rest** (`island/island-rest.png`) | drifts | A 420×36 navy trapezoid of Material icons, a blue album chip, an italic Roboto Condensed clock and mono caps. It reads as a status bar. No size contrast: every element is 12–15 px. Navy `islandFill` is the only coloured ground in the shell. |
| 2 | **Island on hover** (`island-hover.png`) | fights | Grows into a toolbar of 11 icons (weather, grid, music, wifi, battery, volume, bluetooth, mic, eject, bell, power). A toolbar of icons is the generic app UI the owner rejected. |
| 3 | **Launcher** (`island-launcher.png`) | fights | Apps on an elliptical orbit around a **round** grid button with a **glow halo**. The selected name is bold italic condensed, the rest grey 10 px mono. Everything is round, glowing and centred. |
| 4 | **Panel chrome**, header and footer of every room | drifts | Mono caps verb line in a field, six square icon buttons (one red), a battery glyph, "✕ CLOSE", then a footer of key hints. Typical HUD and toolbar, at 12 px throughout. |
| 5 | **Home** (`rooms/home.png`) | fights | It has everything the owner said no to: **rounded day pills** with a filled blue one, a **round cover disc**, a **purple** play key, four **cards in a dashboard**, and bulleted lists. Five accents (blue, lavender, purple, yellow, red). The good parts are the clock and the sky arc, the vertical HOME, the 00–09 index and the hairlines. |
| 6 | **Notification** (`island-notice.png`) | drifts | A slanted card with an FTag chip ("MAIL") and mono caps summary. Terse voice fits; chip and slant are app UI. |

### Seen daily

| # | Surface | Verdict | Why |
|---|---|---|---|
| 7 | **Media** (`rooms/media.png`) | fights | A **round** disc with a dotted ring, a **purple** play button, a lavender bar of segments. The lock's deck (sleeve, obi, tuning scale, piano keys, tape counter) is the same job done right, two screens away. |
| 8 | **Settings** (`rooms/settings*.png`) | drifts | A dark sheet over Home with numbered tabs (good), then lavender slanted fills on ALL-CAPS condensed values (TOP, NOTCH, FOCUSED), mono lists, a coloured swatch list. Three type voices in one panel. |
| 9 | **Session card** (`island-session.png`) | drifts | Five icon + mono caps actions in a row, one highlighted. Close to the lock's power keys, but flat and iconic. |
| 10 | **Clips quick paste** (`island-clips.png`) | drifts | A plain mono list with a lavender selected row and a key-hint footer: the "tidy list" the owner calls plain. |
| 11 | **Tasks** (`rooms/tasks.png`) | drifts | A plain checkbox list. The big 05 numeral and the italic mono aside are the right instinct, too small. |
| 12 | **Workspaces** (`rooms/workspaces.png`) | fights | Desks as planets on an orbit, windows as slanted italic cards. A metaphor, not a layout. |
| 13 | **Orbit** (`rooms/orbit.png`) | fights | Rooms as tilted tiles over concentric rings. Iconic and the owner has liked it, but it is the Cosmos idea, not the editorial one. **Owner's call.** |
| 14 | **Desktop widgets** (`desktop/`) | mixed | **Day index / WEDNESDAY**: fits (it's a typeset glyph plate, the family the owner loves). **Notes**: drifts (slanted sheet, coloured fold, good big numeral). **Sky**: drifts (a print with a scale, but coloured). **Music**: fights (round cover in a ring, coloured bar). |
| 15 | **Boot** (`desktop/boot-study--printer-angular.png`) | fits | A spaced ZÆTHERION, one rule, a timed log in mono. Swiss and terse. Too small and too centred for the lock's scale. |

### Seen sometimes

| # | Surface | Verdict | Why |
|---|---|---|---|
| 16 | Devices | fights | Two big **blue** slanted tiles, **rounded sliders with a dot**, dropdowns, a ringed planet. |
| 17 | Performance | fights | An elliptical orbit of **pills** around a big italic %. |
| 18 | Timers | drifts | A huge empty field with one diagonal line and a small 0:00; pill presets. Empty without being composed. |
| 19 | Inbox | drifts | A timeline is editorial (good); the lavender slanted card isn't. |
| 20 | Clips room | drifts | Paper cards are the right object; cream and green paper and slanted corners aren't. |
| 21 | Codex | fits-ish | A slanted keyboard of real keys: a real object, the closest room to the lock's deck. Mono caps everywhere. |
| 22 | Idle settings | drifts | Coloured slanted tiles for the four timers, a big 00:07. |
| 23 | Widget editor | drifts | A grid with a ruler (good) on a cream tool tray of chips. |

## The cross-shell table: "all over the place", measured

From the Angular views (`view/shell rooms ui satellites widgets faces idle strata selector`), Dec 5.

| Axis | The lock | The rest of Angular |
|---|---|---|
| **Typefaces** | Inter Tight (display, captions), Shippori Mincho (tate, keys), Zen Kaku Gothic (small JP) | **Roboto Condensed** (sans, often italic), **JetBrains Mono** (every label, in caps: 83 uppercase sites), Inter / Inter Display (widgets), Poppins (one widget), DejaVu (fallbacks). No Mincho anywhere. |
| **Type sizes** | 700 · 260 · 168 · 76 · 68 · 64 · 26 · 22 · 20 · 18 · 16 · 14 · 12 · 11 · 9 | Tokens 12 · 15 · 16 · 26 · 34 · 42 · 72 (`Design`). 57 uses of the 12 px caption, 39 of 26, **4 of the 72 display**. The scale tops out at 72: nothing is ever poster-sized. |
| **Ratio, largest to caption** | 700 : 14 = **50 : 1** | 72 : 12 = **6 : 1**, and in practice 42 : 12 |
| **Weights** | 200 / 300–900 by the day / 800 Mincho | Font.Black ×39, DemiBold ×16, Bold ×14, Light ×7: heavy everywhere, so nothing is heavy |
| **Radius** | 1 px on keys; nothing round | tokens 0 / 1 / 2 / 24 (panel); literals 2.5, 3, 4, 4.5, 8, 12, 14, 15, 24, 120; plus `width/2` circles ×25 (discs, dots, handles, rings) |
| **Colour** | grayscale, one paper (#efefec) | five accent roles in one room (accent 232 uses, warm 32, danger 49, highlight, success), navy island fill, 87 distinct hex literals |
| **Margins** | 64 / 120, 12 columns, 24 gutters | panel insets 24–40, inner spacing 2–40 in 20 different values (6 ×30, 2 ×27, 10 ×25, 8 ×24, 4 ×18, 12 ×15 …). No column grid outside the widget editor. |
| **Angle** | 0° (type set straight; the cut is the crop) | −12° shear on cards, titles, tiles, chips (42 uses of `Design.shear`) |
| **Ornament** | crop marks, centre cross, one rule, grain | hairlines and corner `+` marks (good, kept), halftone, hatch, glows, halos, dotted rings, orbits |
| **Motion** | one curve, things come from a rule or travel | Z247 "carry" language: travel is there; but many faces still fade in place (island events, settings sheet, launcher rows) |

**In one line:** the lock is one poster with a 50 : 1 type ratio, two faces and no colour; the rest of Angular is a
HUD with a 6 : 1 ratio, three faces in caps, five accents and round things.

## Montage × Cosmos pieces under the new direction (none deleted; owner picks)

| Piece | Under Japanese editorial × Swiss type |
|---|---|
| −12° / 78° cuts | **Fits as a typographic cut**: a crop line through a poster numeral or a rule at 78°, not a skew on every card. |
| Vertical slanted room name (HOME, MEDIA) | **Fits if set straight and tate**: the lock's season column is the same idea done in Mincho. |
| Terse machine voice (`> WIFI · ONLINE`) | **Fits as captions** at 12–14 px; fights as every label in mono caps. |
| The real sky | **Fits as the image the type is set over**, like the wallpaper in the lock's hours. |
| Orbits, planets, launcher ellipse | **Fights**: round, centred, a metaphor instead of a layout. |
| Signal colour per role (navy, lavender, purple) | **Fights**: the lock is monochrome. One signal at most. |
| Glitch / scan cues | Neutral; keep them rare. |

## Top 10 offenders, by how often the owner sees them

1. **Island at rest**: always on screen; a navy icon bar.
2. **Island hover**: an icon toolbar every time the pointer passes.
3. **Launcher**: several times an hour; round, glowing, centred.
4. **Home**: the panel opens on it; rounded pills, disc, five accents, cards.
5. **Panel chrome**: on every room; HUD toolbar.
6. **Notifications**: many a day; chip + slanted card.
7. **Media**: daily; round disc beside a lock that already has the deck.
8. **Settings**: three voices and lavender fills.
9. **Desktop music widget**: on the desktop all day; round cover in a ring.
10. **Clips quick paste**: a plain list.

So the pilot is **the island (rest, hover, notice), the launcher, and Home**.
