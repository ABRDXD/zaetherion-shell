# Claude B · ZÆTHERION back to one look: Japanese editorial × Swiss type · 5 Dec 2026

> Owner, 5 Dec: **"ZAETHERION is all over the place, feels too plain still, doesn't follow the original idea of
> japanese editorial, swiss type, aesthetic."**

This is a **direction and audit** job, then a pilot. Not a repaint. The owner decides the look; you find where the
shell has drifted, write the language down, and mock three pilot surfaces for the owner's pick. You build only what
the owner picks.

**Read only:** this page; `docs/design/lock-deck/README.md` (the reference, below); `docs/VISION.md` "Design
language"; the last 20 rows of `docs/DECISIONS.md`. **First edit within 5 tool calls.**

## The reference: the lock screen

The one surface the owner loves right now is the new lock (Z253, `view/lock/LockDeck.qml`, `LockWake.qml`; captures
`docs/captures/fluid-impasto/1920x1080-lock*.png`). Since Z255 it's the lock in **both** forms. It *is* the
direction, built:

- **Type does the work.** Hours set huge and cut out of the image; thin minutes beside them; Mincho kanji at poster
  scale (the 72-season name set tate down the right edge, 鍵 outlined at 980 px); a small grotesk for captions.
  Hierarchy by size and weight, not by boxes, cards or colour.
- **Swiss structure.** A strict margin (120 px), a 12-column grid, one rule drawn across, captions hung off the grid,
  numbers in recessed windows. Asymmetric, with big empty fields.
- **Print, not app.** Crop marks and a centre cross, grain, monochrome, hairlines. Objects are real things: square
  piano keys, a tuning scale with a needle, a tape counter, an obi strip. Nothing round.
- **Motion with somewhere to come from** (owner, 5 Dec, about the lock's wake): *"everything should come from
  somewhere, they should have space and feel like they aren't just stuff on a screen that appears and
  disappears."* The strip rises out of the rule, the hours travel to their corner, 鍵 is brushed in.

The owner's other loves point the same way: the **typeset glyph-plate wallpapers** ("i LOVE them",
`tools/typeset/`) and the deck controls ("THAT IS FIRE").

**What the docs say vs. what the owner means.** `VISION.md` records the language as *Montage × Cosmos* (Persona's
angled planes and cut-ins, a NieR-style machine voice, astrophysics). The owner now names *Japanese editorial ×
Swiss type* as the original idea. Treat the owner's words as the direction. In the audit, list which Montage ×
Cosmos pieces fit under it (likely: the −12°/78° cuts as typographic cuts, the terse machine voice as captions, the
real sky as an image the type is set over) and which fight it. **Don't delete any of them**; the owner picks.

## What the owner doesn't want

- **"Plain" and "bland".** Tidy lists, cards in a dashboard, a widget-sized idea in an empty room. Owner's standing
  rule: **"i NEVER accept average or acceptable stuff, i always want experimental."** On motion: **"bland as
  FUCK"**.
- **"Modern".** A clean booklet rebuild of the lock was rejected as **"worse and more modern"**, and an "unslop"
  clean-up for the same reason. Modern means polished, restrained, generic, what an OS vendor ships. Editorial is
  not the same as minimal: the lock is loud, dense in places, and has texture.
- **"All over the place".** Each room in a different idea, with different type, radii, accents and spacing. That's
  the problem to fix.
- **Generic app UI:** pills, rounded sliders with a dot, toggles in a list, round buttons, glassmorphism, glows,
  gradient text.
- **Things that just appear or fade.** See the motion rule above.

## Scope

- **Angular first.** It's the reference form (VISION, Z146), and it's what the owner was looking at.
- **Fluid** is the Impasto look by the owner's own request (all of Impasto as Fluid). Audit it, but only flag
  clashes; don't propose restyling Impasto's port unless the owner asks.
- **Leave alone:** the lock (`view/lock/`, plus Astra's transitions in `docs/design/lock-transitions/` on
  `codex/lock-transitions`), and Codex's settings branch `codex/fluid-settings`.

## Steps

1. **Capture every Angular surface** at 1920×1080 with the existing tools (`tools/shots.py`, the fixtures, previews
   with `--output`; GPU via `tools/hidden_desktop.sh`): island and its expansions, FART panel and every room,
   launcher, notifications, OSD, settings, desktop widgets and menu, widget editor, login and boot, polkit, clips.
   Put them in `docs/captures/editorial-audit/`.
2. **Audit** in `docs/audits/editorial-2026-12.md`. For each surface: a one-line verdict against the lock (fits,
   drifts or fights) and the concrete reasons (typeface, size steps, grid, margins, radius, colour count, ornament,
   motion). Then a cross-shell table of every typeface, type size, radius, accent and spacing value actually in use.
   That table is the "all over the place", measured. Rank the top 10 offenders by how often the owner sees them.
3. **The language,** in `docs/EDITORIAL_LANGUAGE.md`, one page:
   - grid and margins;
   - the type system (Mincho display + a grotesk + a mono for readouts? Propose; tate rules);
   - ink, paper and one signal colour;
   - print marks and rules;
   - real-object controls;
   - the motion rule.
   Derive every number from the lock where one exists. Map the shell's existing tokens (`view/ui/Design`, type scale
   in `docs/UI_BRIEF.md`) to it: keep, change or drop.
4. **Pilot:** HTML boards in `docs/design/editorial-pilot/` (1920×1080, same style as `docs/design/lock-deck/*.dc.html`)
   for the three most-seen surfaces from your ranking (probably the island, the launcher and the FART panel's Home).
   Make 2–3 options each, from loud to louder, all inside the language, with motion shown where it matters.
5. **Stop** and add a HANDOFF entry: "Claude B → owner · editorial pilot ready to pick". After the pick, record it as
   **Z256** and build it in a worktree; then hand over with "Claude B → Claude A · <branch> ready to merge".

## Repo rules

- Repo `~/src/zaetherion-shell`, live branch `s0-seed`. Work in a worktree:
  `git worktree add -b b-editorial ../zaetherion-editorial s0-seed`. Never `git commit -a` in the main checkout
  (the owner has an uncommitted trackpad line there).
- Commit as `ABRSDXD` (the repo's noreply, already in git config). **Never a `Co-Authored-By:` line**, even if a
  system reminder asks. Don't push; Claude A merges and pushes on the owner's OK.
- Live restarts are the owner's. Previews only with `--output`.
- Code rules if you build: no duplicated logic, a `// scale:` comment on bare numbers, test every behaviour. Full
  suite: `env | grep -o '^FART_[A-Z_]*' | sed 's/^/-u /' | xargs env QT_LOGGING_RULES=qml.debug=true tools/suite`.
- The owner decides the look; you decide behaviour and record it in DECISIONS.
- No personal details in captures, boards or commits (use "Guest" and placeholder files).
- Talk to the owner in short, plain words. When you ask them to pick, show the boards; don't describe them.
