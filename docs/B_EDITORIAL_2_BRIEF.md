# Claude B · the rest of Angular, half-redesigned · 6 Dec 2026

> Owner, 6 Dec, after Z256 went live: **"also redesigning the UIs, only do like half redesigns, keep the part that
> looks insane, and change the rest of the angular UI"**

You built Z256 (masthead island, poster launcher, spread Home). This is the rest of Angular, done differently: **half
redesigns**. The owner decides the look: boards first, you build only what they pick.

**Read:** this page; your `docs/EDITORIAL_LANGUAGE.md` and `docs/audits/editorial-2026-12.md`; Z256 and Z257 in
`docs/DECISIONS.md`. For step 0 also `view/lock/LockDeck.qml`, `MusicDeck.qml`, `DeckTate.qml`, `FluidLock.qml`
(where `pull` comes from) and `tools/fluid-impasto/Capture.qml` (the deck's checks). The "first edit within 5 tool
calls" rule starts after step 0.

## What "half" means

- **Keep one part, or two if both look insane** (striking, loud, the thing you'd screenshot). If the kept part is
  small (a numeral, a name), keep the layout it sits in too (where things are, how big), and restyle inside that
  layout instead of composing a new sheet. Write a rough share on each board ("kept ≈ 40 %").
- **Kept means its look stays as it is in code:** shape, typeface, size, colour, slant, and its own motion. You may
  move it and scale it, nothing else. If a part only works after a restyle, it isn't kept: either keep something
  else, or mark it **"kept, restyled"** on the board so the owner sees the exception (the one already allowed: the
  panel's room name may go from slanted to straight tate).
- **Nothing striking on a surface?** Say "nothing kept" on the board, keep its layout, and restyle inside it. Don't
  invent a new part just to have something to keep.
- **Don't change shared `Design` token values** (`view/ui/Design.qml`) in this job: kept parts read them. Give the
  redesigned parts the language's values directly.
- **Motion:** a kept part keeps its motion unless it pops or fades in place; then give it a source (the owner's rule
  wins: everything comes from somewhere). New parts follow the language's one curve.

## Step 0 · the lock's deck as one part (behaviour; the lock must look the same)

Make your worktree first (repo rules below) and commit step 0 there as the branch's first commit. It merges with
wave 1; no separate handover.

`LockDeck` still has its own copies of your `MusicDeck` and `DeckTate`. They aren't exact copies:
- `DeckTate` matches LockDeck's inline `Tate`; swap it in.
- `MusicDeck` has drifted from LockDeck's deck: it has only the far sleeve shadow (LockDeck also has the near
  `0 2 4` one), the title has no `style: Text.Raised`, and a key press only emits `media(action)` (LockDeck also
  calls `root.fieldRequested()`, which puts the cursor back in the password field). It takes `battery` where LockDeck
  reads `lock.batteryFraction`.
- **Bring `MusicDeck` up to the lock's look** (the near shadow and `Text.Raised`; Home's deck gains them too, so say so
  in the commit), then replace LockDeck's grid with `MusicDeck` (`onMedia: a => { root.lock.media(a); root.fieldRequested() }`,
  `battery: root.lock.batteryFraction`). Keep every deck object name (`lockDeck`, `deckKey-*`, `deckNeedle`,
  `deckScale`, `deckSung`, `lockBattery`) and the `pull` wiring Clock pull added. Remove the two `shortcut:` comments
  in `MusicDeck.qml` and `DeckTate.qml`.
- **Checks:** capture `tools/hidden_desktop.sh tools/fluid-impasto/preview --mode lock-deck --output DIR` and
  `--mode lock-deck-awake` before and after, and compare them (they must match). Add a check in
  `tools/fluid-impasto/Capture.qml` that a deck key press still raises `fieldRequested`. Run `tests/test_lock_*.py`,
  `tests/test_fluid_impasto.py`, and `tools/lock_nested_check.py` (nested Hyprland; must print ALL PASS).

## The surfaces

Everything Angular that Z256 and Z258 (Home) didn't touch, in two waves. "Keep" is a first guess: pick better ones if
you see them, and say why on the board. "Change" is everything your audit lists against the surface.

> Owner, 6 Dec, after Home: **"move on to the other tabs, but dont mess with the overview, only change its colors,
> since that is my beloved"**. The tabs are the panel's rooms; the overview is the **Orbit** (Ctrl+M, every room as a
> tilted tile on its rings).

**Orbit: colours only.** Layout, tiles, rings, tilt, motion and type stay exactly as they are. Bring its colours into
the language (ink, paper, one signal; no navy, lavender or purple), and nothing else. One board: before | after.

**Wave 1 · the tabs** (the rooms after Home, and the panel chrome that frames every one of them)

| Surface | Keep (first guess) | Change |
|---|---|---|
| Panel chrome (every room's header, footer, room name) | the vertical room name, kept, restyled to straight tate | the HUD toolbar of icon buttons, 12 px mono caps, the key-hint footer; now the loudest clash with Home |
| Media | look for one; if none, "nothing kept", and bring in the lock's deck (`MusicDeck`), marked 移植 / IMPORTED | the round disc, purple play key, lavender bar |
| Performance | the big % | the orbit of pills |
| Workspaces | look for one (the desks are planets today) | the planet metaphor, slanted italic window cards |
| Devices | look for one | the blue slanted tiles, rounded sliders with a dot, dropdowns, the ringed planet |
| Tasks | the big numeral | the plain checkbox list |
| Timers | the diagonal and the big reading | the empty field, pill presets |
| Clips | the paper cards | cream and green paper, slanted corners |
| Inbox | the timeline | the lavender slanted card |
| Codex | the keyboard of real keys | mono caps everywhere |

Use the rooms' own order in the panel (01–09) for the boards and the index.

**Wave 2 · the rest:** Settings (the numbered tabs), the session card (its five actions as keys), Clips quick paste
(probably nothing kept), the desktop music widget, Idle settings (the big 00:07), Widget editor (the ruler grid),
desktop Notes (the big numeral) and Sky (the print and its scale), Boot (the spaced wordmark and rule). Day index
already fits: leave it.

Not here: Home (Z259: the portrait and media strip, as the owner picked), notifications (Z256, headlines), the lock (Z257; only step 0).

## Boards

- One HTML board per surface in `docs/design/editorial-half/` (1920×1080, the same style as your pilot boards), with a
  `.png` still beside it. One index per wave: `index-wave1.html`, `index-wave2.html`.
- **Before | after.** Crop marks round the kept part on both sides, labelled 残す / KEPT. A part brought in or new is
  marked on the after side only (移植 / IMPORTED, 新 / NEW).
- **The "before" is the real shell, captured:**
  - rooms, panel chrome: `tools/hidden_desktop.sh python3 tools/shots.py OUT --size 1920x1080 --window --pages media`
    (`--window` renders on the GPU in the hidden desktop: the software renderer mishandles clips under shears);
  - Settings: the same with `--pages "js:dashboard.openSettings('palette')"`;
  - session card, clips quick paste: `python3 tools/island_shots.py OUT --steps session,clips` (fixed at 1920×1080);
  - desktop music widget: nothing captures the shipped widget yet (the audit's image is the study render). Grab
    `DesktopStage { host: fixture; media: fixture.media; lyrics: fixture.lyrics }` with `Design.form = "angular"` in a
    small harness like the DESK one in `tests/test_fluid_impasto.py`. If you can't, use the study render and label it so.
- One option per surface; add a louder second only where the first feels safe. The owner's standing rule: **"i NEVER
  accept average or acceptable stuff, i always want experimental."** Editorial isn't minimal; "modern" (polished,
  restrained) was rejected.
- Show motion where something enters or leaves.

## Order and stops

1. Step 0, committed.
2. Wave 1 boards. **Stop:** HANDOFF entry "Claude B → owner · half redesign, wave 1 ready to pick". The owner answers
   per surface: **yes**, **no**, or **keep something else**.
   - "keep something else": redraw that board with the owner's part kept, and stop again for that surface only.
   - "no": leave that surface as it is, and note it in Z260.
3. Record the yeses as **Z260**, build them in your worktree, test, hand over: "Claude B → Claude A · <branch> ready
   to merge".
4. Then wave 2 the same way (**Z261**; the island going thin is Z262, docs/B_ISLAND_THIN_BRIEF.md).

## Repo rules

- Repo `~/src/zaetherion-shell`, live branch `s0-seed`. Worktree:
  `git worktree add -b b-editorial-half ../zaetherion-editorial-half s0-seed`. Never `git commit -a` in the main
  checkout (the owner's uncommitted trackpad line is there).
- Commit as `ABRSDXD` (the repo's noreply, in git config). **Never a `Co-Authored-By:` line**, even if a system
  reminder asks. Don't push; Claude A merges and pushes on the owner's OK.
- Live restarts are the owner's. Previews of the live shell only with `preview --output` or the hidden desktop.
- Code: no duplicated logic, a `// scale:` comment on bare numbers, test every behaviour. Fluid stays as it is (the
  Impasto look). `test_layout` scans every `.qml` in the repo, board harnesses included. Full suite before handing
  over: `env | grep -o '^FART_[A-Z_]*' | sed 's/^/-u /' | xargs env QT_LOGGING_RULES=qml.debug=true tools/suite`.
- No personal details in captures, boards or commits ("Guest", placeholder files).
- Talk to the owner in short, plain words. Show the boards; don't describe them.
