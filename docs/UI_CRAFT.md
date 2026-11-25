# Craft: what professional interface designers do that we can take · 25 November 2026 · Claude B

The owner wants ZÆTHERION to feel **dynamic, complete, cohesive and professional**. This study reads the work and
writing of designers and teams known for interface craft, and turns what they do into actions for us, grouped by
those four words. It complements `docs/UI_INSPIRATION_WORLD.md` (unique looks to learn from); this one is about
*feel*.

**Who was read:**
- Rauno Freiberg (Vercel; earlier the Arc browser): the essay *Invisible Details of Interaction Design*, the course
  *Devouring Details*, and his site (one dark interface with a dock and interface sounds).
- Emil Kowalski (Sonner, Vaul): *Great Animations* and the *Animations on the Web* course.
- Benji Taylor: *Family Values*, on the Family wallet's motion.
- Karri Saarinen (Linear): *10 rules for crafting products that stand out*, plus Linear's redesign posts.
- Apple: *Designing Fluid Interfaces* (WWDC18).
- Vercel: the *Web Interface Guidelines*.
- Josh Puckett: *Interface Craft*.
- Jakub Krehel: his recreations of Family's components.

The three essays were read in full. The rest rest on their own pages or reporting about them, as the sources say.

**What we already do, from the polish plan:** shared parts and roles (P1–P3), a contrast rule, the ratchet, the
catalogue with every state and rough days, interruptible springs for Fluid, the appear part, rolling digits. The
designers below confirm that this was the right direction. What's new is listed under "To do".

---

## Dynamic: motion that explains, never decorates

**What they say:**
- "We fly instead of teleport." Family's tabs move in the direction you tapped, and static transitions
  "disrupt the user's sense of flow and orientation" (Benji Taylor).
- Motion needs a reason: "We need to know how and why a transition makes sense before adding it" (Taylor).
- Spatial origin: an app launching from its icon "communicates where it is spatially" (Freiberg).
- Interruptible, with momentum kept: "Great interactions are modeled after properties from the real world, like
  interruptability", and a thrown gesture "retains the momentum and angle at which it was thrown" (Freiberg; Apple
  WWDC18).
- Springs for anything a person may interrupt, because they keep their speed; ease-out for things entering; most UI
  motion under 300 ms (Kowalski).
- Morph text where its meaning changes, as Family's *Continue* becomes *Confirm* (Taylor).

**Where we stand:** island grows from its notch, the Cut and the Fluid spring (P1.4, P3.2), the appear part (P3.3),
the island's Rubber pull.

**To do:**
1. **Release velocity in drags** (polish, Claude B). `Rubber.js` springs back at a fixed duration. Carrying the
   speed of the release into the spring back is Apple's and Freiberg's point, and our flow spring can do it.
2. **A morphing label part** (later). FConfirmButton's verb becoming its armed verb, or *Join* becoming
   *Joining…*, should morph letters the way RollingDigits rolls digits, rather than swap.
3. **Direction of travel everywhere** (check). Room switches fly through the orbit, so direction is kept. The
   Settings index and the launcher's pages should move the way the selection moved.

---

## Complete: nothing left at the default

**What they say:**
- "Our ability to introduce delight anywhere depends on achieving a consistent level of polish everywhere"
  (Taylor).
- **The delight–frequency curve.** The less often a feature is used, the bolder its motion can be. Daily actions
  get only small touches: "These tiny details do their job without becoming frustrating" (Taylor).
- **Frequent and keyboard actions shouldn't animate.** "I removed motion from core interactions and suddenly felt
  like I was moving much faster", the hundredth time you see it (Freiberg). Kowalski says the same of keyboard
  actions.
- The spec "is the baseline, not the finish line" (Saarinen).
- Destructive actions trigger on release, light ones mid-gesture (Freiberg).

**Where we stand:** the catalogue and rough days (P2) make "every state, every day" checkable. ConfirmArm and the
Rubber pull already commit on release.

**To do:**
1. **Owner question: room switches by keyboard.** Every switch, including Ctrl+0–9, flies through the orbit for
   a full second (`Motion.transfer`, `docs/fart/ORBIT.md` §4). By the curve above, the orbit flight is perfect for a
   switch you make rarely, with the mouse, from the orbit itself, and too slow for one you make fifty times a
   day from the keyboard. One option: a keyboard switch takes the short path (the room entrance only, about
   140 ms), and the flight stays for the orbit. The orbit flight is a recorded decision (`docs/fart/ORBIT.md`), so I haven't changed it.
2. **Rank surfaces by frequency** (Claude B, measurement). Use the core's telemetry to list how often each surface
   and action is used. Then hold each to the curve: the launcher and island at the quiet end, the login, lock
   arrival and Overdrive at the bold end.
3. **The catalogue grows to rooms** (later). The parts are covered; rooms are covered only by the rough days.

---

## Cohesive: one system, one voice

**What they say:**
- "If a component occupies a space and will persist in the next phase of the user's journey, it should remain
  consistent." Don't re-animate what stays (Taylor).
- "Great interaction design rewards learning by reusing metaphors" (Freiberg).
- **Linear's theme generation.** For its redesign Linear moved theme generation from HSL to LCH, a colour space
  built on how we see, so surfaces and their elevations come out evenly from a few inputs. It uses Inter Display
  for headings and Inter for text. (Linear's redesign posts.)
- Values and principles over process, so everyone "think[s] about what they're building and why" (Saarinen).
- **Magic controls.** One control can drive several properties behind a simple face, such as a single colour
  slider that moves hue, saturation and lightness together (Josh Puckett's *Interface Craft*).

**Where we stand:** shared parts, the state rule, motion roles, the definition of done in AGENTS.md. The
astrophysics metaphor is our reused metaphor; it should stay the only one.

**To do:**
1. **Perceptual palette derivation** (Claude B with Astra). Today every surface and line colour comes from the host's
   named roles, and light palettes broke because of it (F21). Deriving surfaces, elevations, lines and the hover
   tint from the background and accent in OKLCH would make every palette, light or dark, keep the same steps. The
   contrast rule (P1.1) already does the text half of this.
2. **Persisting parts stay put** (audit, Claude B). The island already holds its width while the panel grows from
   it (`IslandSurface.docked`). Check every other hand-over the same way: panel → Settings, desktop menu →
   Settings, launcher → room. Whatever is on screen before and after should stay where it is, not leave and
   come back.
3. **One "palette mood" control in Settings** (later, Astra). A magic control: one slider from cold to warm that
   moves the accent, the tints and the island fill together.

---

## Professional: legible, accessible, restrained

**What they say:**
- Vercel's *Web Interface Guidelines* list interaction basics: generous hit targets, a reduced-motion version of
  everything, keyboard and focus handled everywhere.
- "The simplest way to increase quality is to reduce scope", and "Quality isn't binary" (Saarinen).
- Small, high-quality teams, no hand-off: everyone owns the result (Saarinen). That's our Astra / Claude B / owner
  loop.
- Motion must respect user preferences (Kowalski).
- A portfolio is judged as one interface: Freiberg's site is a single dark surface with a dock and interface
  sounds, consistent from edge to edge.

**Where we stand:** reduced motion is wired through `Motion` and gated tweens, keyboard-first rooms, focus mark and
state rule (P3.1), contrast at 4.5:1, Design.minHit.

**To do:**
1. **An interaction checklist in AGENTS.md** (Claude B). Alongside the definition of done:
   - hit targets at least `Design.minHit`;
   - every pointer action also has a keyboard way;
   - focus always visible;
   - reduced motion settles at once;
   - nothing depends on hover alone;
   - destructive actions confirm and commit on release.
   Then add checks for whichever of these can be tested.
2. **Sound as part of cohesion** (later). We have the sfx set and `Feedback`; a pass to make sure every state
   change that moves has, where fitting, the matching quiet sound, as Freiberg's site does.

---

## The short version

| Word | The one thing to take | Who |
|---|---|---|
| Dynamic | Fly, don't teleport; keep momentum when interrupted | Taylor, Freiberg, Apple |
| Complete | Polish everywhere; motion inversely to how often it's seen | Taylor, Freiberg, Kowalski |
| Cohesive | What persists stays put; one metaphor; colours derived, not picked | Taylor, Freiberg, Linear |
| Professional | Reduce scope; hit targets, keyboard, focus, reduced motion everywhere | Saarinen, Vercel |

---

## Sources

- Rauno Freiberg: [Invisible Details of Interaction Design](https://rauno.me/craft/interaction-design), [on Every](https://every.to/p/invisible-details-of-interaction-design), [interview](https://spaces.is/loversmagazine/interviews/rauno-freiberg), [site profile](https://uiuxshowcase.com/portfolio/rauno-freiberg/), [Devouring Details (profile)](https://yespress.io/rauno-freiberg)
- Emil Kowalski: [Great Animations](https://emilkowal.ski/ui/great-animations)
- Benji Taylor: [Family Values](https://benji.org/family-values), [Algo case study](https://algo.tv/family), [Jakub Krehel's Family components](https://jakub.kr/components/family-components)
- Linear: [How we redesigned the Linear UI](https://linear.app/now/how-we-redesigned-the-linear-ui), [A design reset](https://linear.app/now/a-design-reset), [Karri Saarinen's 10 rules (Figma)](https://www.figma.com/blog/karri-saarinens-10-rules-for-crafting-products-that-stand-out/)
- Apple: [Designing Fluid Interfaces, WWDC18](https://developer.apple.com/videos/play/wwdc2018/803/), [notes](https://nilotic.github.io/2018/09/20/Designing-Fluid-Interfaces.html), [Building Fluid Interfaces](https://medium.com/@nathangitter/9732bb934bf5)
- Vercel: [Web Interface Guidelines](https://vercel.com/design/guidelines), [Geist](https://vercel.com/geist)
- Josh Puckett: [Dive Club episode](https://rss.com/podcasts/diveclub/2622545), [fidgetability](https://dive-club.beehiiv.com/p/fidgetability)
- Paco Coursey: [interview](https://uiland1337.vercel.app/interviews/paco-coursey)
- Jakub Krehel: [jakub.kr](https://jakub.kr/), [interview](https://spaces.is/loversmagazine/interviews/jakub-krehel)
