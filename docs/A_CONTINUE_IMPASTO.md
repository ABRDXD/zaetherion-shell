# Claude A: continue Astra's Impasto port of Fluid (Z246) · 30 November 2026

Astra started the port and was rate-limited after a few minutes. You (Claude A) carry it on in her worktree and to her brief.
The owner decides the look; the look here is decided already: **Impasto, the owner's daily shell for months, "copy all of
IMPASTO", down to the small details they noticed every day.** Angular stays as it is.

## Read first (only these)
1. `docs/FLUID_IMPASTO_BRIEF.md`: the brief, the first slice, what to hand back, licence and credit rules.
2. `docs/FLUID_IMPASTO_INVENTORY.md`: Astra's surface map of Impasto `311b808` → ZÆTHERION.
3. Z246 in `docs/DECISIONS.md`, and `docs/UI_CREATIVE_HANDOFF.md` § Primary reference for Fluid.
4. The owner's target for the resting desktop: `docs/ui/impasto-reference.png`.
5. The top of `HANDOFF.md`, for what else is moving (Claude B's motion language, see below).

## Where Astra stopped (commit `a36c357` on `codex/fluid-impasto`, worktree `~/src/zaetherion-fluid-impasto`)
- `view/fluid/impasto/`: 17 components adapted from Impasto (Island, RestBand, Glance, LauncherList, Desktop, WidgetFace,
  MusicCard, Record, Instrument, Bands, UsageBar, RingIndicator, TransportKey, NotchFillet, ScreenCorner, Mark).
- `view/shell/LauncherSession.qml`: the launcher's query/merge logic lifted out of `LauncherFace.qml`, so an Impasto face
  can sit on the same session.
- `view/fluid/FluidTokens.qml` (Impasto's widget sizes, radius 22, fillet 12, bar 40, street 18) and `view/cues/Motion.qml`
  (Impasto's Smooth preset: morph 380, medium 200, fast 140, rest fade 110, OutCubic).
- `tools/fluid-impasto/`: a fixture preview (`preview --mode check|capture --output <dir>`) and `upstream.py`, which renders
  the **unmodified** upstream faces from `~/src/impasto-ref` at `311b808` for side-by-side comparison.
- `tests/test_fluid_impasto.py`: the island reverses in place without stranding focus or a media lease. **Passes.**
- `licenses/impasto-GPL-3.0.txt` added. **Not done yet:** the `NOTICE` credit, and the per-file headers plus
  `Adapted for ZÆTHERION, <date>: …` lines (GPL §5a); check every file in `view/fluid/impasto/` for both.
- Nothing is wired into the live shell yet, and there are no captures.

## Do next, in order
1. **Audit what's there.** Run the preview and the full suite (`tools/suite`; only `test_launcher_view` fails, a known
   Quickshell/Qt mismatch). Fix the licence gaps above. Check the new QML against the repo's rules: motion only through
   `view/cues/` (test_contract), `// scale:` reasons on pixel literals, `tools/ratchet.py --update` for the new folder,
   `tools/make_qmldirs.py`, colours from `Design` and the palette.
2. **Finish the brief's first slice.** The top-edge island with clock and media at rest, the launcher morph and its return
   (click and keyboard, focus, dismissal, a rapid reversal mid-morph), the status and music widgets from fixtures.
   Compare each one with upstream through `upstream.py` **up close**: geometry, type, icon baselines, padding, meter
   shapes and the order things appear and disappear. Copy Impasto's code where it fits (GPL-3.0 both); don't re-invent.
3. **Captures** at 1920×1080 and a narrower width: the resting desktop, the open launcher, paused and playing media, the
   morph both ways and its reduced-motion endpoint. Mark which details you verified against upstream and which you inferred.
4. **Wire it behind Fluid only**, through the existing adapters and the `Design`/`Motion` roles. Angular must stay
   pixel-identical (run its catalogue before and after).
5. **Hand back**: a `HANDOFF.md` entry "Claude A (for Astra) → owner · Impasto Fluid slice": the captures, how to launch
   the fixture, what still differs, the next surface from the inventory. **The owner looks before it goes live.**

## Rules that still hold
- Work only in `~/src/zaetherion-fluid-impasto`. Never commit in `~/src/zaetherion-shell`: the owner's uncommitted
  `session/hypr/zaetherion.lua` lives there. Never `git commit -a` anywhere.
- Live restarts are the owner's. Previews are offscreen or on `tools/hidden_desktop.sh`.
- **Claude B is writing one motion language for every surface** (`b-motion-language`, prompt in its HANDOFF). Impasto's
  timings are Fluid's source; if B's roles and Impasto's presets disagree, keep Impasto for Fluid and note it for B.
- Leave the black hole and the head tracking alone; they work (owner, 30 Nov).
- Look for existing code before writing your own: Impasto first, then its credits (Tide-island, ChillPill-Shell).
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
