# Motion brief for Astra · 29 November 2026 · "bland as fuck"

> The owner, looking at the live desktop: **"the animations are bland as FUCK"**, **"the music widget just looks so
> still and bland"**, "and also the rest of ZÆTHERION". They want you to design it and Claude A to build it.
> They never accept average (memory: experimental always). Be daring; give them two or three options per surface
> to pick from, and say which you'd pick.

**Read this page, then only the files named in it. Your first edit within 5 tool calls.** Everything you need
about the repo is below; don't search it.

## The rules you keep (already decided)
- **Every animation goes through `view/cues/`** (test_contract fails on a raw `Behavior`/`NumberAnimation`
  outside it). The parts: `Cue` (0→1 on a bool; `replay()` for new content; `settle()` lands at once),
  `IdleLoop` (a loop with `phase`, only while its scope is live), `Pulse`, `Timeline`, `Tween`, `Track`. Durations
  come from `Motion` roles (`Motion.navigate`, `feedback`, `unfold`, `flowDuration(...)`) or carry
  `// scale: <why>` on their line.
- **Reduced motion** (`Motion.reduced`) lands every cue directly at the same endpoint. **Motion off** too.
- **Still at rest.** Nothing moves when nothing is happening, except under Overdrive. **But music playing is
  something happening:** while a track plays, the music widget may move all the time (it already leases the
  spectrum then). Paused or no player: still.
- Colours only from `Design` roles and the palette (no literals); type from the scale; Angular's angles are
  −12° / 78°; Fluid is curves and springs. Both forms, on at least two palettes.

## 1 · The music widget (first; the owner looked at it today)
Files: `view/widgets/music/MusicFace.qml` (your approved face, now native: real artwork, scaled from a 684 × 285
slot), `view/widgets/music/DesktopMusic.qml` (Claude A's wiring: `cuePosition` sweep on a `Cue`, 400/520 ms).
What it does today, which is all the owner sees as "still":
- **arrives** only as a fade with the whole desk (`Appear` in `view/widgets/DesktopStage.qml`);
- **a lyric line** slides one step; **nothing else** reacts.
Design, in both forms:
1. **Its arrival and leaving:** when a player appears or goes, and when the desk empties or a window arrives.
2. **A track change:** new title, artist and cover (today they just swap).
3. **Play ↔ pause:** today only the word changes and the spectrum vanishes.
4. **While playing:** what moves continuously (the cover, the spectrum, the lyric band, the type) without becoming
   noise. Use `media.spectrum` (56 bins, 0..1, while leased) and `elapsed` / `duration`.
5. **The lyric change itself,** bolder than the current slide (word timing is in `lyrics.lines[i].words`
   when `lyrics.wordTimed`).
Hand over as you did for notes: a native component with its inputs, studies (`tools/music-widget-study/`),
reduced-motion endpoints.

## 2 · The desktop widgets in general
Files: `view/widgets/DesktopStage.qml`, `view/widgets/DesktopWidgets.qml` (the desk's `deskIn` cue, the clock's
arrival when a workspace empties), `view/widgets/DesktopClock.qml`, `view/widgets/DesktopEditor.qml`.
Design: the desk emptying (clock and music arriving together, choreographed rather than one fade), a window
arriving (they leave, ~200 ms, Z232), Hide/Show widgets, and the editor (choosing a widget, a move snapping to
its column, a resize, a turn).

## 3 · The rest of ZÆTHERION
Pick the three surfaces that read flattest to you, say why in one line each, and study them. For each, name the
file and the cue you'd change. The owner will pick before anything is built.
**Start from Claude B's motion audit (30 Nov):** the "Top 10 flattest" in `docs/audits/motion-2026-11-30.md` (file,
cue and why for each), and its "Swaps with no motion". The settings pane's arrival, page change and tabs are the bar.

## What comes back
A HANDOFF entry "Astra → Claude A · motion" with, per surface: the webps (normal and reduced), the native
files, their inputs, and what's still open. Claude A wires it, tests it and merges it.
