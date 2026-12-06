# Brief · the island stops growing down (Z262) · for Claude B, 7 December 2026

The owner, 6 December 2026, night:

> "every dynamic island thing that has to vertically expand ..... later change it to not eat vertical space , at first
> i though it was cool ,but not it just is annoying"

The Angular island hangs from the top edge. Today most of what it grows into gets **taller**: the launcher is
546 px deep. Those faces cover the top of whatever window is under them. The job: every face stays a **thin band**
and grows **sideways** instead. Same branch habits as the half redesign (`docs/B_EDITORIAL_2_BRIEF.md`): boards
first, the owner picks per board, build only the yeses.

## What "thin" means: ask first

Ask the owner one question before drawing anything, in plain words, with the rest band beside the session card
(`docs/design/island-thin/now/`):

- **A · one band:** every face is the rest height, 56 px. Anything that doesn't fit is cut, scrolled sideways, or left
  to its room.
- **B · two lines at most:** about 96 px. This is for a notification's body and its actions, or a launcher result's detail line.

Recommend A. It is what "not eat vertical space" says. Fall back to B only for the faces that can't work in one
line, and name them.

## Today's faces (measured 6 Dec, Sumi, fixture; `tools/island_shots.py`)

Sizes are from `IslandExpansion.shape()` and the captures. **Grows** = taller than the 56 px rest band.

| Face (kind) | Now, w × h | Grows? | What makes it tall | A thin form to draw |
|---|---|---|---|---|
| rest | 800 × 56 | — | — | stays |
| osd (volume, brightness, mic) | 444 × 56 | no | — | stays |
| track, timer, done (`TransitBand`) | 438 × 49 | no | — | stays |
| status (wifi, bt, prompt, debrief, resident, low-battery, …) | 420 × 56 | check `prompt` and `debrief` (the log line, l. 901–921) | an action row or log line under the text | text, then the actions as inline tags on the same line |
| session | 512 × 76 | +20 | 88 × 56 keys with icon over label | icon **beside** the label, keys 56 high |
| notification, critical | 496 × 124+ | +68, more as the body wraps; waiting cards stack under it; reply field | title over body over actions; `waiting` edges; reply | one line: app · title · body (elided) · actions as tags; the waiting stack becomes a count chip (the list lives in Inbox); reply opens to the right, not below |
| memory (pressure) | 448 × 140 | +84 | a reading over a bar over a hint | `> MEMORY · PRESSURE` · the bar inline · 12.1 / 15.5 GiB |
| workspace | 600 × 118 | +62 | planet labels under the edge-on plane | the plane fits 56 (star ⌀48, `orbitRy` 3); labels beside each planet or on hover |
| tray menu | 248 × up to 160 | up to +104 | a vertical list | a horizontal strip of entries; submenus replace the strip, with a back key |
| clips (quick paste) | 678 × 252 | +196 | filter line over rows over a key hint | a filmstrip: filter on the left, clips as short tiles to the right, ← → move, the hint dropped (the room has it) |
| launcher | 1600 × 546 | **+490** | the poster: input, a 96 px headline, kanji, 5 more results under a rule | input on the left, the ranked results in a row to its right, the pick inverted, its detail line in the band's right end; the poster headline goes |

Fluid (Impasto) has its own island: **leave it** ("Fluid stays as it is"), unless the owner says otherwise. Ask in
the same message.

## Where the code is

- `view/shell/IslandExpansion.qml` (952 lines): `shape(kind)` (the sizes above), `implicitHeight` (notices and clips
  size from their content, tray up to `deepest`), one `Component` per face (`notice`, `osd`, `transit`, `workspaces`,
  `memory`, `recording`, `tray`, `session`, `launcher`, `clips`, `status`).
- `view/shell/LauncherLayout.js`: `depth()` = 2·edgePad + input 36 + notice 20 + chart 470 = 546; `posterWidth` 1600.
  The Angular poster face is `posterFace` (l. 262–290).
- `view/shell/WorkspaceLayout.js`: `width` 600, `depth` 118, `planeY` 57.
- `view/shell/IslandClips.qml`: the quick-paste face.
- `view/shell/IslandSurface.qml`: `restHeight` (56 Angular, 36 Fluid), `deepest` (l. 78) = max(160, launcher depth),
  the morph (`ExtentTween` on width and height, l. 296–343).
- `view/shell/IslandWindow.qml`: the layer window is `deepest + edgeGap` tall **all the time** (l. 106), so a
  morph never resizes the surface. Input is masked to the drawn island (l. 116). `exclusiveZone` is the rest height
  (l. 109): windows are never pushed down. That stays.

## Build notes

- Once no face is taller than the band, lower `deepest` to the tallest thin face. The layer window then stops
  spanning 600+ px of the top of the screen. Check the mask still covers tray menus and the reply field.
- The morph gets simpler: height barely changes, so faces grow in width only. Keep the motion language (Z247,
  "carry"): `ExtentTween`, `Motion.verbDuration`. Nothing new.
- The launcher's keys don't change (type, ↑↓ become ←→ as well, Enter, Esc); `LauncherRoutes` and the ranking
  (`launcherEngine`) are untouched. Only the face changes. `launcherRows` (the setting) becomes how many results
  show in the row.
- Very wide faces: cap at the screen width less the corners (the launcher is already 1600 at 1920). On a narrow
  screen, fewer results show; never wrap to a second line.
- Bottom-edge islands (`bottomEdge`) mirror. Draw one board in bottom-edge mode too.
- Code rules as always: no duplicated logic, a `// scale:` comment on bare numbers, test every behaviour,
  `test_layout` scans every `.qml`.

## Tests to update or add

- `tests/test_island.py` (16 tests), `tests/test_core_island.py` (5), `tests/test_island_settings.py` (3); grep
  `tests/` for `shape(`, `deepest`, `LauncherLayout`, `posterWidth`, `WorkspaceLayout.depth`.
- New: one check that **no Angular face is taller than the band** (every kind through `shape()` plus the
  content-sized ones with fixture data: long notification body, 3 waiting, 20 clips, 12 tray entries, 9 launcher
  results). That check is the owner's ask in one line.

## Order for tomorrow

1. Ask the A/B question (and Fluid yes/no). Don't draw before the answer.
2. Boards, `docs/design/island-thin/`: one per growing face, before (`now/*.png`) | after, at 1920 wide, in Sumi. Add
   an index like `index-wave1.html`. Capture with `tools/island_shots.py OUT --preset zaetherion:sumi --steps …`
   (run steps one at a time if a batch drops one).
3. The owner picks per board: yes / no / keep. Build only the yeses, as **Z262** (Z260 = wave 1 tabs, Z261 = wave 2
   are taken).
4. Captures of every built face, the full suite, `DECISIONS.md` row, `HANDOFF.md` entry, commit as `ABRSDXD` with
   no `Co-Authored-By`.

## Also open from 6 December (depth, Z259)

- The owner said **"YESSSSSSSSSSS"** to the depth (slabs, soft shadows, each panel tilting to the pointer, 8f95a10
  and after). Z259 is complete on `b-editorial-half`. Ask the owner whether Claude A should merge it now, before the
  wave 1 picks, so they get it live (merge, then the owner restarts the view).
- Not measured: the tilt's cost on the real screen (every raised panel recomputes on pointer moves). Measure with
  `tools/measure` on the hidden desktop or after the merge; if it is heavy, compute the turn only for panels near
  the pointer.
- Skipped on purpose: blurring far layers (a GPU blur per room).
- Known limit (`Plane.qml`, `shortcut:`): a panel that moves under a still pointer keeps its old turn until the
  pointer moves.
- Still waiting: the owner's per-board picks for wave 1 (`docs/design/editorial-half/index-wave1.html`).
