# Astra · the lock's two missing transitions: desktop → lock, and unlock → desktop · 5 Dec 2026

> Owner, 5 Dec, after using the new lock for real: **"when i open the lock screen there isnt any animation connecting
> the normal desktop and the lockscreen, and also the animation after i type the right password is just zoom in.
> TOO SHIT."**

You design both transitions as playable motion studies. The owner picks one; Claude A builds it in QML. **Don't
write QML** and don't touch `view/`.

**Read only:** this page, then `docs/design/lock-deck/README.md` (the lock's spec; skim "Rejected" and "The wake
transition") and the two boards you build on, `docs/design/lock-deck/no-music.dc.html` and
`docs/design/lock-deck/music-awake.dc.html`. **Your first edit within 5 tool calls.** Everything else you need is
below.

## Where you work

- `git worktree add -b codex/lock-transitions ../zaetherion-lock-transitions s0-seed`
- Write only in `docs/design/lock-transitions/` (new). Copy the assets you need from `docs/design/lock-deck/`.
- Desktop stand-in: `docs/captures/fluid-impasto/1920x1080-dock.png` (the Fluid desktop with the dock).
- Commit as the repo's author (`ABRSDXD`, the noreply address already in git config). **No `Co-Authored-By:` line.**
  Don't push. No personal details anywhere: the user name on the boards is a placeholder.
- When done, add a HANDOFF entry: "Astra → Claude A · codex/lock-transitions ready for the owner's pick".

## What's there now (and why it's bad)

1. **Locking is a hard cut.** The desktop is there, then the poster is there. Nothing connects them. The session lock
   (Wayland `ext-session-lock`) puts the lock surface up at once, so the lock's first frame simply replaces the
   desktop.
2. **Unlocking is "just zoom in".** The whole poster scales to 1.12 and fades to black over 0.8 s, then the real
   desktop cuts in. That's the cheapest transition any OS or app has, and it ends on black, so it's a cut twice over.

The wake (poster → password, the brushed 鍵, the rule drawing across, the strip rising out of it) **stays as it is**.
The owner **loves** it, and said why (5 Dec): **"everything should come from somewhere, they should have space and
feel like they aren't just stuff on a screen that appears and disappears."** That sentence is the rule for both new
transitions. Look at what the wake does: the strip rises *out of* the rule, the rule is drawn *from* the margin, the
hours *travel* to their corner, 鍵 is *brushed* in from the top. Nothing pops into existence and nothing just fades
out. Every part has an origin, a path through real space (depth, distance, a surface it slides on or out of) and a
destination. The new transitions must feel like the same machine as that wake.

## Everything the owner doesn't like: never do these

These are the owner's own reactions on this project, not guesses.

**"Modern" is an insult here.** A Swiss/Japanese "lyric booklet" rebuild of this lock (Bodoni time printed as 21時30分,
vertical lyric columns, controls hidden) was rejected as **"worse and more modern"**. A tidy "unslop" clean-up was
rejected for the same reason. Modern means: clean, polished, restrained, what Apple, Google or Microsoft would ship.
The owner reads that as generic, as if nobody designed it. ZÆTHERION is meant to be the most unusual shell there is,
so a transition you've seen on a phone or another OS is a failure even if it's executed perfectly.

So, no:

- **Zoom + fade** (what's there now), zoom-blur, or a "camera pushes through the screen" move.
- **Fade to black or crossfade.** Neither is a transition: a crossfade only blends two pictures.
- **A blur crossfade into frosted glass**, glassmorphism, or a bloom/glow.
- **iOS/Android-style moves:** a curtain sliding up, swipe-up-to-unlock, a springy bounce, the wallpaper's parallax
  zoom.
- **Windows/macOS-style moves:** a lock slide-down, a dissolve, a genie effect.
- **Anything round:** no discs, rings, pills, circular wipes or iris openings, no spinning record, no ripple from the
  click point. The owner asked for "fewer round objects" **twice**.
- **Colour.** The lock is monochrome. Any colour from the desktop goes grey as the transition starts.
- **Bland, timid or "acceptable".** The owner on the shell's motion: **"the animations are bland as FUCK"**. The
  owner's standing rule: **"i NEVER accept average or acceptable stuff, i always want experimental"**. A 300 ms
  fade that's hard to notice counts as nothing.
- **Things that "just appear" or "just disappear".** The owner was angry when a widget appeared with no motion, and
  on 5 Dec said things must not feel like "just stuff on a screen that appears and disappears". Every part arrives
  from somewhere and leaves to somewhere, by a visible, physical move. That includes the desktop's own windows and
  dock on the way in and out: they go *somewhere* (under, behind, into the poster), not off.
- **Over-polished and too clean.** Grain, registration error, ink weight and mechanical stiffness are welcome. A
  glossy, frictionless glide is not.
- **App UI anywhere in the motion:** progress spinners, checkmarks, a "Welcome back" toast, a success bounce.

## What it should feel like

The lock is a **printed poster** (huge hours cut out of a sharp image, thin minutes, crop marks and a centre cross,
grain, Mincho type) bolted to a **Japanese hi-fi deck** (joined square piano keys printed 前曲 / 再生 / 次曲, a
radio-tuning scale with a needle, a tape counter in recessed digit windows, an obi strip on a sleeve). The owner's
reaction to that deck: **"THAT IS FIRE"**. The wake you are joining onto brushes 鍵 ("key") in like ink and draws
a rule like a ruling pen.

So the motion comes from **physical, mechanical, printed things**: presses, plates, paper, ink, blades, shutters,
transports, keys and bolts. It has weight, a hard start and a long settle (the lock's one curve is
`cubic-bezier(.76, 0, .18, 1)`; use it or argue for a second one). Editorial and experimental, not app-like. Bold
enough that the owner notices it every single time, and still not tiring on the twentieth unlock of the day.

**The connection is the point.** On locking, the owner must *see the desktop become the poster*: the same pixels
are taken over, not replaced. On unlocking, the poster must *give way to the desktop*, so the last frame of the
lock is the desktop and the hand-over to the real one is invisible.

### Seeds, not specs. Beat them if you can.

- **The hours as windows.** Locking: the desktop freezes and goes grey, and the huge hour numerals are cut out of it
  first. The desktop shows *through* the numerals while the poster prints in around them. Unlocking: the numerals
  open wider and wider until they're the whole screen, and the desktop is what's left.
- **Printed in passes.** Locking: the frozen desktop desaturates and gets grain and a halftone, the crop marks slam
  into the corners, and the poster is pulled over it in registration passes (black plate, then type, slightly off
  register, then snapping true). Unlocking: the sheet is pulled off the bed, cut along the rule, or peeled from one
  edge, and the desktop is the bed underneath.
- **The key turns.** 鍵 is already the wake's mark. Unlocking: the bolt draws back. The poster splits along vertical
  seams (shōji panels or tate columns) and slides apart in a mechanical, stepped motion. Locking: the panels slide
  shut over the desktop.
- **The deck's transport.** Locking: a focal-plane shutter or a deck lid comes down over the desktop in two
  mechanical curtains. Unlocking: eject. The poster lifts and slides out like a tape from the transport.

## Behaviour (Claude A's rules: design inside these)

- **What the lock can draw.** Just before the lock goes up, the shell can freeze each screen's desktop into an image
  (Quickshell's `ScreencopyView`, already used in `view/overdrive/ContactSheet.qml:308`). The lock's first frame is
  that image, so the entry starts from the exact desktop. Unlocking ends on the same frozen image; then the real
  desktop replaces it with no visible change. (Windows that changed while locked will update in that instant. Design
  so the last frame is mostly the desktop, not something that needs to match it exactly.)
- **Timing.** Locking: ≤ 1.4 s, and the lock is safe from its first frame. Clicking or typing during the entry jumps
  straight into the wake. Unlocking: ≤ 1.1 s from the right password. The session opens when it ends, so the owner
  waits for every millisecond of it. Today's leave is 0.8 s; longer must earn it.
- **Both states.** The no-music poster (wallpaper with the hours as a lens) and the music poster (the deck at the
  bottom) each need both transitions. The music deck may play its own part (for example the keys springing up, the
  needle dropping to zero).
- **From where.** Unlock starts from the *awake* screen (password strip, 鍵, rule). Lock starts from the desktop and
  ends on the *resting* poster (not awake). It can also lock by itself after idle, so the entry mustn't assume the
  owner is watching or touching anything.
- **Reversal.** If the owner clicks during the entry, the entry hands over to the wake without a jump. Show that
  hand-over on the board.
- **Both forms.** Since Z255 this lock is the lock in Angular and Fluid alike, so the transitions must work from either desktop (Angular's sharp, navy-islanded one and Fluid's rounded one).
- **Several screens.** Each screen plays its own copy at once. No cross-screen choreography.
- **Reduced motion.** Both become instant (one frame). No shake, no drift.
- **What can be built.** QML on the GPU: transforms, clipping, masks (`MultiEffect` with a mask source), blur,
  brightness/saturation, and shader effects for anything per-pixel (halftone, grain, displacement). Per-pixel
  physics or a 3D page curl in a shader is buildable, but say so on the board so Claude A can price it.

## What to deliver

`docs/design/lock-transitions/`:

1. **Three or four directions,** each a playable HTML board in the same style as the lock-deck boards (`*.dc.html`,
   1920×1080 frame scaled to fit). Each board plays **lock** (desktop stand-in → resting poster) and **unlock**
   (awake poster → desktop), for **no music** and **music**. Each has a replay button per transition, a 0.25×
   slow-motion toggle and a scrubber, and loops on request. Build on the real poster from `no-music.dc.html` and
   `music-awake.dc.html` (copy them; don't redraw the poster).
2. **Per direction, a timing table** in the wake table's form (from, over, what happens, curve), so Claude A can
   build it straight onto the shell's Timeline/Track. Mark anything that needs a shader.
3. **`README.md`:** one paragraph per direction on what it is and why it isn't "modern", then the tables. Put the
   one you'd pick first.

The owner picks the look; Claude A builds it and decides the plumbing. Don't trim a direction to make it easier to
build: bold first, and Claude A will say if something can't be done.
