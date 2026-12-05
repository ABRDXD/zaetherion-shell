# The motion language · Z247 · 1 December 2026

One grammar that every surface of ZÆTHERION speaks, in both forms. The owner picked **carry, with all four of its
traits** (1 Dec 2026), then **all five second traits** too (2 Dec 2026, below); the parts in `view/cues/` speak it everywhere (Step 2 of `docs/B_MOTION_BUILD.md`). **Every number on
this page is open for Astra to retune.** The pure poses live in `view/cues/Grammar.js` (tested under Node by
`tests/test_grammar.py`), so the comparison renders and the shipped parts draw the same thing.

Comparison: `tools/motion-language-study/` (`render.py` records five real surfaces on a hidden desktop) and the
comparison page linked from `HANDOFF.md`.

## Six verbs

| Verb | What it is | Part |
|---|---|---|
| **arrive** | Something comes, from its source: the island, an edge, the pointer, the slot it fills. | `Arrive` |
| **leave** | The same path back, quicker (0.72 of arriving), never overshooting. | `Arrive` (shown → false) |
| **replace** | New content where old was: a title, a cover, a digit, a status word. The old one stays and leaves while the new one arrives. | `Replace`, `Figures` (one `Replace` per character) |
| **respond** | The person's own press, drag or key: held while pressed, back on release. Never delays what the key does. | `Grammar.respond` (wired in Step 2) |
| **emphasise** | Something wants attention, once, after it has arrived (a notification). | `Arrive.emphasise()`, `stressOnArrival` |
| **live** | Continuous motion only while its source is live (music playing, Overdrive). Pausing stops it; at rest nothing moves. | the spectrum's `Arrive`; record and spectrum loops in Step 2 |

Lists: `Roster` keeps leaving rows for their exit; `Glide` moves each row to its new place along the path it lives on
(the launcher's orbit), with the duration taken from the distance.

## Two forms

- **Angular** cuts on the house angle: an upright edge leans 12° (to 78°); vertical travel drifts along it.
  Arriving eases OutQuart, leaving InCubic.
- **Fluid** rides a spring (ζ 0.8, ω 6.6, normalised to settle at t = 1, about 1.5% overshoot); leaving eases
  OutCubic and never overshoots.

## Durations from distance

`Grammar.duration(fluid, travel, sizeChange, departing)`, through `Motion.verbDuration` (which applies the time
scale, and gives 0 under reduced motion). The distance is travel in px plus 240 px per unit of size change.

| Form | Rule | Range |
|---|---|---|
| Angular | 160 + 12·√distance ms | 200–460 ms |
| Fluid | 190 + 13·√distance ms | 220–520 ms |

Leaving takes 0.72 of arriving. Near is quick, far travels: a 40 px title replaces in about 240 ms (Angular), and a
launcher body crossing half the orbit takes the full range.

## Three directions (the owner picks one)

| Direction | replace | arrive / leave | emphasise |
|---|---|---|---|
| **cut** | A seam crosses the slot from the side of the change, leaning 12° in Angular and upright in Fluid. The new content is behind it. | Revealed from the source's edge, the window growing away from it. | One bright seam sweeps across. |
| **turn** | A split-flap. Angular: the old half-turns away, then the new lands, each half on its own curve. Fluid: the two overlap, softer. | Unfolds on a hinge at the source's edge. | One rattle on its hinge. |
| **carry** | The new content pushes the old out of its slot, from the side the change comes from (next track from the right, a rising figure from below). | Travels from its source; a notification comes down out of the island. | A knock towards the person, then it settles. |

`""` is today's shell: replacements swap in one frame, and arrivals use `Appear`'s fade.

**Recommendation: carry.** It is the only direction that says *where things come from* on every surface: the next
track comes from the right, a rising minute from below, a notice out of the island, and a launcher result travels
along its orbit to its new place. It reads at a glance at 144 Hz and in both forms. Cut is the most Angular, but it
slices words mid-letter on a text change. Turn suits figures, but it is heavy on titles and lists.

## The pick: carry, with weight and impact (owner, 1 Dec 2026)

"carry seems the best but also lacks some things that i cant really explain, but i love that one", then, shown
carry's variants: "no sense of actual weight, that's what I wanted to say. I want them to feel as if they are
physically there, and have effects on the rest of the desktop", and "YES. ALL OF IT". So `Motion.language` is
`"carry"` and its four traits are on (each a `Motion` switch, so a study can turn one off):

| Trait | What it does | Where |
|---|---|---|
| **weight** | Arrivals land a little past rest and settle back: Angular OutBack held to ~4 % (`Grammar.land`), Fluid a heavier spring (ζ 0.7, ω 7.4, ~4.6 %). The outgoing content shrinks to 0.92 and dims as it is pushed. | `Grammar.ease(…, weight)`, `replace`, `arrive` |
| **impact** | A landing jolts what is near it. `Motion.strike(item, strength, dx, dy)` sends a `jolt` from the item's centre; every `Felt` within reach (700 px) is pushed by strength·e^(−d/700), reached at 2 400 px/s, and settles back exactly at rest (Angular one knock in 420 ms, Fluid a dip and a rebound in 640 ms). Strength is `Motion.mass(item)` = min(10, √(w·h)/28) px. | `Motion.strike`, `Felt` (the desk clock and music widget feel it) |
| **follow-through** | Parts of one change start a step apart (`Motion.followStep`, 40 px of travel): title, then artist; a figure's digits from the right, like an odometer; the desk menu's rows from the top. | `Replace.order`, `Figures`, `DesktopMenu.unfold` |
| **edge** | A thin line in the palette's accent leads the incoming content across its slot (leaning 12° in Angular), brightest mid-change. | `Replace` |

## The second pick: what was still missing (owner, 2 Dec 2026)

After the rollout: "its still missing something". Asked with named options, the owner chose a wind-up, squash and
stretch, depth, sound, and "too slow / floaty". Shown each alone and together on the study (with sound), the owner
picked: "all of them looks the best". So these five are on too, each a `Motion` switch, all carry only:

| Trait | What it does | Where |
|---|---|---|
| **wind** | Before it goes, a thing pulls back 8 % of its travel against its way over the first fifth of the run, then is released along its curve. | `Grammar.ease(…, ch)` |
| **squash** | It crouches 6 % while it winds up, stretches up to 12 % along its way with its speed, and squashes 7 % as it lands past rest (weight on). Volume roughly kept. Exactly 1 × 1 at rest. | `Grammar.deform`, `Seam` |
| **depth** | Arrivals start at 86 % size, swell 5 % past full mid-flight and settle; a replacement lifts as it crosses and the old falls away to 0.86. Cards (`Arrive` with `solid: true`) cast a shadow only while lifted. | `Grammar.lift`, `arrive`, `replace`, `Seam` |
| **snap** | About 30 % quicker: Angular 110 + 9·√d (140–330 ms), Fluid 130 + 10·√d (160–380 ms). | `Grammar.duration(…, snap)` |
| **sound** | A landing you can feel (a jolt of 3 px or more) plays `motion.land`; each clock digit plays `motion.tick`. Through the core's sound gate, so mute and do-not-disturb still win; none under reduced motion or from a hidden window. Files: `assets/sounds/motion-land.wav`, `motion-tick.wav` (`tools/sounds/make_ui.py`). | `Motion.sound_` → `sounded` → `Feedback` |

`Appear` takes only the wind-up and snap: it has no shape transform for squash or depth.

## Rules every part keeps

- **Reduced motion** lands every verb at its endpoint in the same frame (`Motion.verbDuration` → 0).
- **Hidden scope** (`Motion.live(scope)` false) lands at once.
- **Still at rest:** nothing animates once a change has landed. `Replace` keeps two layers that take turns, so an old
  image never reloads mid-change.
- **Interruption:** a new value during a change restarts from the displayed one; a second key supersedes the first
  result set.
- Launcher selection and focus stay synchronous whatever the list motion does (Astra's Impasto trace).
- The bar, `settings.arrival`, `settings.page` and the settings tab colour Tweens stay as they are.

## Astra's inputs (credited)

From `codex/motion-inputs` (c55d41f), `docs/audits/impasto-motion-2026-12.md`:
- The Impasto table: which verb each of the October desktop's motions is, and its clocks. The 380 ms outline, the
  ±1 digit roll at 200 ms OutCubic, and the FlipCard (InQuad then OutBounce) are the models for carry's figures and
  turn's split-flap.
- **No per-keystroke stagger** in the launcher, and selection that never waits on motion. `Roster` and `Glide` keep both.
- The island arrivals come out of the island, not as a toast travelling down the desk: `Arrive` in the island card
  uses `fromY` from the island's edge.
- The music widget options **Sleeve** (her pick) and **Record** (`tools/motion-inputs-study/`): their metadata
  transition is what `Replace` now gives every surface. Sleeve's layout is hers to land on top of the chosen
  direction.

## Surfaces and the verb each speaks (Step 2)

The rollout, row by row against the audit, is in `docs/audits/motion-2026-12-01.md`.

Open for Astra to retune: the traits' sizes (weight's ~4 %, impact's reach, 2 400 px/s and run lengths, mass's
divisor, follow's 40 px step, the edge's opacity), the palette blend's 240 px-equivalent duration, the ranges above, the spring, the 12° drift, the cut's 8 px nudge, the seam glint's
opacity, the emphasis sizes (turn 16°/10°, carry 10 px), the Fluid carry's opacity floor, and leaving's 0.72.
