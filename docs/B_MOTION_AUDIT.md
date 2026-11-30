# Claude B · audit every animation in ZÆTHERION · 30 November 2026

> The owner: **"the animations are bland as FUCK"**, and now: **audit ALL the animations**, except the settings
> panel's opening and closing and its tab switching. This comes **before S1/S5** in your queue.

You are Claude B. Read the top of `HANDOFF.md` (the 29 Nov "where things stand" entry), `docs/MOTION_BRIEF.md`
(Astra's brief: her design rules hold for you too) and `view/cues/README.md` + `docs/CUES.md`. Then start.
Work in your own worktree (`git worktree add -b b-motion-audit ../zaetherion-shell-motion s0-seed`); never commit
in `~/src/zaetherion-shell` (the owner's uncommitted `session/hypr/zaetherion.lua` lives there).

## Leave these alone (the owner likes them)
- `settings.arrival`: the settings panel opening and closing (`view/shell/PreferencesPane.qml`).
- `settings.page`: the page changing when a section is picked (same file).
- The section tabs' colour `Tween`s in `view/shell/SettingsNavigation.qml` (Angular) and `view/shell/LimbNavigation.qml` (Fluid).
List them in the audit as "kept, owner's reference", and use them as **the bar**: what the owner considers good.

Also not yours: the overview black hole's off-axis eye (`view/strata/BlackHole.qml`, `shell-heavy.qml`'s eye),
which Claude A is moving to webcam head tracking.

## What "all" means
Every moving thing: every `Cue`, `Appear`, `IdleLoop`, `Pulse`, `Timeline`/`Track`, `Tween` and `Activity` user
under `view/`, `adapters/`, `shell*.qml` (about 164 named cues: `grep -rho 'name: "[a-zA-Z0-9.]*"' view adapters shell*.qml | sort -u`),
plus the unnamed `Tween`s, the time-driven shaders (`view/strata/shaders/*`, `Medium`, the heavy layer) and
anything that **changes without moving at all** (a swap in one frame where a person would expect motion: those
count most). Both forms, Angular and Fluid; Overdrive, normal, and reduced motion.

## For each one, record
| column | what |
|---|---|
| name / file:line | the cue's `name` (or "unnamed Tween") and where |
| surface | island, panel room, orbit, launcher, lock, desktop widgets, OSD, notifications… |
| trigger | what starts it |
| what moves | opacity, position, scale, colour, shader time… |
| timing | duration + easing, Angular and Fluid; whether it comes from a `Motion` role or a `// scale:` literal |
| reduced | lands at the same endpoint? (test it, don't read it) |
| at rest | still when nothing happens? (Overdrive and music playing excepted) |
| defects | jank, dropped frames, a flash, a double animation, a retarget that jumps, a binding loop, wrong scope (runs while hidden), a swap with no motion |
| verdict | **bland / fine / strong** next to the kept settings animations, with one line of why |

Measure, don't guess: use `Motion.activeNames` / `Activity` (the running-animation report), `tools/cuetest.py`,
the studies' render scripts and `tools/catalogue.py`; for jank, the frame timings `tools/measure` gives. Live
restarts are the owner's: use the fixture shell and `tools/hidden_desktop.sh`, never the live session.

## What you may fix, and what you may not
- **Fix (behaviour, yours):** real defects: a cue running while its scope is hidden, a missing reduced endpoint,
  a binding loop, a raw `Behavior`/`NumberAnimation` the contract missed, a retarget jump, a wrong `scope`. One commit
  per fix, with a test (cuetest harness or unit test), suite green apart from the known `test_launcher_view`.
- **Don't change how anything looks or feels** (durations, easings, choreography): that's Astra's design and the
  owner's pick. For the bland ones, write what's flat and why; Astra uses your list.

## Hand back
1. `docs/audits/motion-2026-11-30.md`: the table, grouped by surface, flattest first within each; then
   **"Top 10 flattest"** (the 10 Astra should redesign first, each with file, cue and one line of why) and
   **"Swaps with no motion"**.
2. A `HANDOFF.md` entry at the top: "Claude B → Claude A + Astra · motion audit · `b-motion-audit` ready to merge":
   the fixes (commit, test), the audit's path, the suite line (`Ran N tests…`), and what you couldn't measure.
3. Add a line to `docs/MOTION_BRIEF.md` §3 pointing Astra at the audit's Top 10.
