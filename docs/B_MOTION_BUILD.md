# Claude B · one motion language for all of ZÆTHERION · prompt for a new chat · 30 November 2026

> Owner, 30 Nov: **"working on all the animations at once will mean they will have the same style and will feel
> cohesive."** Before that: **"the animations are bland as FUCK"**. The four words the UI must meet: **dynamic,
> complete, cohesive, professional**. This is Z247 (`docs/DECISIONS.md`; numbered Z246 on its branch, renumbered at the merge since Impasto took Z246): you (Claude B) design and build the motion
> for every surface in one pass, one language, both forms. The owner picks the language before you roll it out.

You are Claude B. **Read only these first:** this page; `docs/audits/motion-2026-11-30.md` (your own audit: every
animation, the Top 10 flattest, the swaps with no motion, the 144 Hz frame numbers); the top three `HANDOFF.md`
entries; `docs/MOTION_BRIEF.md` (the rules you keep); `view/cues/Motion.qml`, `Cue.qml`, `view/ui/Appear.qml`.

## Where you work
- If `b-motion-audit` isn't merged into `s0-seed` yet, merge it first (fast-forward only, suite line quoted).
- Then: `git worktree add -b b-motion-language ../zaetherion-shell-language s0-seed`. **Never** commit in
  `~/src/zaetherion-shell`: the live view runs from it and the owner has uncommitted work there.
- Live restarts are the owner's. Use the fixture, `tools/cuetest.py` and `tools/hidden_desktop.sh`. For 144 Hz
  numbers on the real screen, ask the owner to keep their hands off first (`tools/measure/desktop_nav.py`).
- Off limits: the overview black hole and its eye (`view/strata/BlackHole.qml`, `shell-heavy.qml`), Claude A's.
- Kept as they are, and **the bar**: `settings.arrival`, `settings.page`, the settings tab colour Tweens.

## Before anything moves more: the frames
At 144 Hz room switches already drop **147 of 2 421 frames** on the GUI thread (rooms build in 4–11 ms, Media in
42 ms; 6 Nov: about 1 ms). More motion on a stuttering thread reads as cheap, not dynamic. So, first:
1. Find what costs the frames in a room switch (room builds, the orbit flight's per-frame JS, strata, bindings).
   Use the measure tools and a profiling pass. Fix what's a defect, one commit each, with a test or a measurement.
2. Make 144 Hz a gate for everything below: every surface you change gets a before/after `desktop_nav.py` (or a
   per-surface equivalent) and must not drop more frames than before. Prefer transforms, opacity and shader
   uniforms to layout changes; a property that re-lays-out a list every frame is a regression.

## Step 1 · The language (owner picks)
Today the shell has a dozen unrelated motions and one generic fade (`Appear`, 35 sites, opacity only in Angular).
Design **one small grammar** that every surface speaks, as parts in `view/cues/` (the contract requires it):
- **The verbs**, few and named: *arrive*, *leave*, *replace* (new content where old was: titles, covers, digits,
  events, results), *respond* (to the person's own press, drag or key), *emphasise* (something wants attention),
  *live* (continuous, only while music plays or in Overdrive). Each verb has an Angular and a Fluid form: Angular
  cuts on its −12°/78° angles, Fluid curves and springs. Each takes its duration from distance and size, the way the
  bar does (`cutDuration` / `flowDuration`), so near things are quick and far things travel.
- **Where things come from.** The bar works because the pane grows from an edge. Every arrival in the language
  comes *from* somewhere: its source (the island, the pointer, the edge it docks to, the slot it replaces).
- **Replace is the big gap.** Most of the audit's "Swaps with no motion" are content replacements. Build one
  `Replace` part (text, image, number) that both forms use; `RollingDigits` is the model for figures.
- **Lists.** The launcher, island menus, clips and device lists reflow in one frame. One list-motion part.
- **Reduced motion** lands every verb at its endpoint at once; **still at rest** holds everywhere.

Show the owner **two or three directions** of that grammar (say which you'd pick), each rendered on the same five
surfaces at once so cohesion is what's judged: the music widget (track change, play/pause), the desk clock's minute,
the island's track change, the launcher's results while typing, and a notification arriving. Both forms, normal
and reduced, two palettes, set side by side with today's version. Put it on one comparison page (an artifact) with
the renders, and use the design skills on it (frontend-design for the critique, slop-patterns to catch AI-default
motion); the owner wants to see what the skills changed. **Stop and wait for the pick.**

Astra: check `HANDOFF.md` for her pending music-widget motion options (her 29 Nov sign-off). If she has delivered,
her options are inputs to Step 1, credited; if not, tell her in HANDOFF that the language is being set here so she
doesn't design the music widget alone. Everything you choose is "open for Astra to retune" (record it so).

## Step 2 · Roll it out everywhere
After the pick, in this order, one commit per surface:
1. The parts in `view/cues/` (verbs, `Replace`, list motion, the upgraded `Appear` so its 35 sites change at once),
   with `Motion` roles for every number (no new literals; a host profile still overrides).
2. The audit's **Top 10 flattest**, then every row of **Swaps with no motion**, then every row marked *bland*.
3. Then *fine* rows that don't yet speak the language, so nothing is left in an older dialect.
Each commit: a cuetest harness or unit test for reduced endpoint, scope (hidden lands at once), still at rest;
`python3 tools/cuetest.py MotionAuditTest.qml` stays at 0 reduced starts and nothing at rest; the catalogue's
before/after (`tools/catalogue.py OUT --check`) for any part whose settled look changes; the 144 Hz gate.
Suite green apart from the known `test_launcher_view`.

## Hand back
- Update `docs/audits/motion-2026-11-30.md`: each row's new verb and verdict against the bar (or a new dated
  audit that points back to it).
- A before/after page for the owner: the same five surfaces, today vs now, both forms.
- A `HANDOFF.md` entry at the top: the language (verbs, parts, roles), what each surface now does, the frame numbers
  before/after, the suite line, what's open for Astra to retune.
