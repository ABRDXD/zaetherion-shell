# Astra · motion inputs for the one motion language (Z247) · 1 December 2026

> Owner, 30 Nov: **"the animations are bland as FUCK"**, then: **"working on all the animations at once will mean
> they will have the same style and will feel cohesive."** That is Z247: Claude B designs one motion grammar for
> every surface and builds it. On 1 Dec the owner asked Claude B to leave part of the work to you. Your part is the
> **inputs** the grammar is built from. Claude B is meanwhile fixing the frame drops in room switches and then draws
> the grammar; you work in parallel and don't touch the same files.

**Read only:** this page; `docs/audits/motion-2026-11-30.md` (Top 10, Swaps with no motion, the bar);
`docs/B_MOTION_BUILD.md` §Step 1 (the six verbs); Z246 and Z247 in `docs/DECISIONS.md`; `docs/FLUID_IMPASTO_BRIEF.md`.
Your first edit within 5 tool calls.

## Where you work
- `git worktree add -b codex/motion-inputs ../zaetherion-motion-inputs b-motion-language` (it has the audit merged).
- **Don't edit:** `view/cues/`, `view/ui/Appear.qml`, `view/shell/Shell.qml`, `view/shell/OrbitSystem.qml`,
  `view/strata/` (Claude B's, in progress), the black hole and `shell-heavy.qml` (Claude A's). Studies live in
  `tools/<name>-study/`; a native part you propose goes in its own new file, unwired.
- Live restarts are the owner's. Render with the fixture / hidden desktop, as for your other studies.

## 1 · Impasto's motion, as Fluid's source (Z246 says copy all of it)
Impasto is pinned at `~/src/impasto-ref` (`311b808`). Fluid's form of every verb should come from it, so measure it
rather than guess: start at `home/.config/quickshell/theme/Motion.qml`, then the island (`bar/widgets/DynamicIsland.qml`,
`bar/island/`), notifications, the launcher, media/lyrics widgets and the desktop.
Deliver `docs/audits/impasto-motion-2026-12.md`: one row per motion with file:line, trigger, what moves, duration,
curve or spring (stiffness/damping or bezier), distance, stagger, and what happens on reversal mid-flight. Then
map each row to one of Claude B's six verbs: **arrive, leave, replace** (new content in an old slot: titles, covers,
digits, results), **respond** (to a press/drag/key), **emphasise**, **live** (continuous, only while music plays or in
Overdrive). Say which Impasto motions have no ZÆTHERION counterpart yet. Recordings (webp) of the four that matter
most: the island morph both ways, a notification arriving, a track change, the launcher list while typing.

## 2 · The music widget's motion options (still owed from your 29 Nov sign-off)
`view/widgets/music/MusicFace.qml`, `DesktopMusic.qml`, `tools/music-widget-study/`. Two or three options, both forms,
two palettes, normal and reduced (reduced = every change lands at its endpoint at once): arrival/leaving, **track
change** (title, artist, cover: today a swap), **play ↔ pause** (today the spectrum just vanishes), while playing, the
lyric line. Say which you'd pick. Claude B uses them as inputs to the grammar's directions and credits you.

## 3 · The desktop editor (audit Top 10 #9)
`view/widgets/DesktopEditor.qml`: choosing a widget, a move, snapping to a column, a resize, a turn all teleport today.
Study how each should move in both forms (a direct-manipulation tool: the thing follows the hand, and a snap
or release settles with a short spring/cut), as webps with reduced endpoints. Studies only; Claude B wires it in the
rollout so it speaks the same grammar.

## Rules you keep
Colours from `Design` roles and the palette, type from the scale; Angular's −12°/78° cuts, Fluid curves and springs;
**still at rest** (nothing moves when nothing happens, except Overdrive or while music plays); durations named as
roles, not literals. Everything you hand over is "open to retune" in either direction: Claude B may adjust values so
all surfaces share one rhythm, and says so.

## Hand back
A `HANDOFF.md` entry at the top, "Astra → Claude B · motion inputs", with the branch and commit, the Impasto table,
the webps per item, your picks, and what's open. Commit as you go; don't merge into `s0-seed` (Claude B merges).
