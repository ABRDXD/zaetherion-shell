# Unique interfaces to learn from · 25 November 2026 · Claude B, for the owner and Astra

The owner asked for interfaces that are unique, not mainstream, to take inspiration from. This list adds to
`docs/UI_INSPIRATION.md` (which covers Persona, NieR, astrophysics and the web libraries already ported).

**Rule Z61 still holds: take principles only.** No names, logos, fonts, art, sound or copied layouts. Every entry
below says *what to take*, never *what it looks like*.

**The owner's taste is the filter** (from the decisions and memory): cold, mature, vast; astrophysics everywhere;
symmetry; dense HUD type woven into real texture; monochrome or steel with one accent; never average.

**Freeze (Z232):** until P1–P4 are done, only ideas marked **polish** can be used, and only to make an existing
surface behave better. Ideas marked **later** wait for the unfreeze, and each must still meet the definition of
done in `AGENTS.md`.

---

## The ten that fit ZÆTHERION best

| # | Source | The principle | Where it lands | When |
|---|---|---|---|---|
| 1 | Swiss railway clock | One deliberate beat a minute: the second hand sweeps, pauses at 12, then the minute moves | Island and desktop clock: a slow sweep that rests, then the minute rolls | later |
| 2 | Outer Wilds, ship log | What you know is a web of linked cards; bigger means more important | Codex, Inbox threads, Clips: a map of related things | later |
| 3 | Homeworld, sensors manager | Zoom out from the scene to a tactical overview and act from there | The orbit: plot window moves between desks on the overview | later |
| 4 | NASA's Eyes | The real sky, with time you can scrub forwards and back | One time-scrub gesture for every room that has a history | later |
| 5 | Wim Crouwel, New Alphabet | An alphabet built only from the lines the screen draws well | A display alphabet from the house angles (0°, −12°, 78°) alone | later |
| 6 | Oblivion's light table | Four mirrored panels around one central map | A symmetric layout for Performance or Devices | later |
| 7 | Solari split-flap boards | Characters cascade through the set to their target | The system voice's status words flap into place | later |
| 8 | Nothing's dot matrix | Status as a strip of dots, readable without words | Island progress (timers, transfers) as a dot strip | later |
| 9 | Evangelion's alert screens | Emergencies change the typographic register entirely | A separate "emergency voice" for critical notices | later |
| 10 | SpaceX Dragon displays | Flight-deck clarity when the stakes are high | Polkit, power and destructive prompts | **polish** |

---

## Games

**Outer Wilds (Mobius Digital), the ship log's Rumor Mode.** Knowledge is stored as an ever-growing web of
"rumours": each entry is a card, important ones (curiosities) are drawn bigger, and child entries smaller and
indented. A second mode shows the same knowledge as a map. *Take:* one body of facts, two views (web and map), size
for importance. *For us:* Codex (the creature's archive), threaded notices in the Inbox, related clips. A natural
fit for "planetary systems": clusters orbit their curiosity.

**Homeworld, the Sensors Manager.** One key pulls the camera out to a tactical overview with fog of war removed, and
a movement disk lets you order long moves from there. *Take:* the overview is where you act, not only where you
look. *For us:* the orbit already zooms out; let it also be where windows are moved between desks by drawing a path.

**Signalis (rose-engine).** The menus are part of the fiction (the player is an android), and the map marks doors as
locked, barred or open by itself. *Take:* the map tells you the state without a legend. *Caution:* reviewers found its
low-resolution text tiring to read. Style must never cost legibility.

**Alien: Isolation (Creative Assembly).** The UI was recorded onto worn VHS tapes and played back through damaged
equipment, so the flicker and distortion are real, not shaders. The motion tracker is a device you hold, not a HUD.
*Take:* degradation that's sampled from something real reads as real. *For us:* OFFLINE and failure states, boot,
and Overdrive textures. Capture a real artefact once, ship it as a texture, and keep Silent still.

**Death Stranding (Kojima Productions).** Most menus share one look, but everything in play is styled as the
character's wrist device. *Take:* one device, one voice. *Caution:* critics found it hard to read moment to moment.

**Control (Remedy).** The Federal Bureau of Control's bureaucracy shows in its UI: Interstate and Basic Commercial in
both the world and the HUD, brutalist forms, institutional labels. *Take:* the interface as the institution's own
paperwork. *For us:* Codex entries as declassified forms, with redaction bars that lift as the creature learns.

**Hades (Supergiant).** "Opening a menu is an opportunity to draw you into the world": each menu is themed to what it
presents, and the opening animations are part of the worldbuilding. *Take:* every room's entrance belongs to its
content. *For us:* P4.4 (Settings pages replay the entrance) could go further later, with each room arriving its own
way under one shared timing.

**Wipeout (The Designers Republic).** Team identities, corporate marks and a unicase display face (Amalgamation) made
the menus feel like rave posters from a real future. *Take:* a whole ident system: marks, code names, liveries. *For
us:* each room could carry its own mark and code name inside one family, like the team liveries.

**Marathon (Bungie, 2026).** "Graphic realism": acid colours, dithering, dense poster type. Players called the UI
"fontslop", and Bungie has said it will revisit the UI after launch. *Take, as a warning:* density belongs in
Overdrive and in moments; at rest it tires people. Our Silent/Overdrive split already protects this. Keep it.

**Arknights: Endfield (Hypergryph).** Industrial, angular, and closer to a helmet HUD than a poster. Graphics derived
from the logo appear in terminals and stations. *Take:* derive the system's secondary graphics from its own mark.

---

## Film and TV screen graphics

**Blade Runner 2049 (Territory Studio).** Over 100 screens, organic and worn rather than slick. Each one serves a plot
point and reveals character and place. *Take:* a screen should tell you who owns it. *For us:* rooms that show whose
they are (the resident's name, the host, the hour), not generic panels.

**Oblivion (GMUNK and team).** The light table is four screens: a central map tracking the ship and drones, with
monitors for vitals and fuel around it. White on black, calm, symmetric. *Take:* symmetry as authority, and one map
that everything else reports to. *For us:* the owner said symmetry is essential. A light-table Performance or
Devices room (the map in the middle, mirrored readouts each side) is a strong study.

**The Expanse (screen graphics by several designers, e.g. Rhys Yorke, Timothy Peel).** Each faction's ships have their
own UI grammar (the UN flagship's was drawn from WWII battleships), and the hand terminals are layered translucent
panels. *Take:* forms as factions, systematic within themselves. *For us:* this is the right way to think about
Angular and Fluid in P5: two fleets, two grammars, one navy.

**Ghost in the Shell (1995).** Translucent, monochrome, screen-green wireframes of real things: a brain, Section 9's
headquarters. *Take:* a wireframe of the actual object, not an icon. *For us:* in Overdrive, Devices could show the
real laptop as a translucent wireframe planet.

**Neon Genesis Evangelion (monitor design: Ichifuru).** A heavy Mincho serif (Matisse EB) with all-caps Helvetica set
the identity, and it carried into the NERV HUDs. Alerts take over the whole screen. *Take:* an emergency speaks in a
different register: another family, another layout, not just red. *For us:* critical notices and the power hold.
Fan libraries copy this look literally; we must not (Z61).

---

## Hardware and operating systems

**SpaceX Crew Dragon.** Touchscreens replaced most switches. The interface is dark, with large targets and a few
guarded physical controls for what can't wait. *Take:* calm, big, guarded where it matters. *For us, polish:* polkit,
power and destructive confirmations (`ConfirmArm`) should read like a flight deck: one action, large, clearly armed.

**Nothing OS (Ndot, the Glyph Interface and Glyph Matrix).** A dot-matrix display face, and status shown as light
patterns on the back of the phone (now a dot matrix). *Take:* status without words, readable at a glance. *For us:*
timer and transfer progress in the island as a strip of dots. We draw our own dot grid, never Ndot.

**Teenage Engineering OP-1 Field.** Every screen was redrawn by hand. Each parameter is drawn as a little diagram of
what it does, and the four encoders each have a colour (blue, ochre, grey, orange) that the screen reuses. *Take:* one
colour per control, consistent between the hand and the screen. *For us:* Settings values drawn as their own
diagrams, with the keyboard's directions colour-keyed.

**Playdate (Panic, crank by Teenage Engineering).** A 1-bit screen, a crank as continuous analog input, and a system
menu that slides in at an angle at a high frame rate. *Take:* a continuous input for continuous values, and 1-bit
dithering as a style. *For us:* the scroll wheel as a "crank" to scrub any timeline; dithered static plates for Silent.

**Mercury OS (Jason Yuan, 2019 concept).** No apps or folders: modules, gathered into flows (intentions) and spaces,
driven by a command bar (Locus) that mixes command line and natural language. *Take:* group by intention, not app.
*For us:* sessions as spaces of intention ("Write" gathers its windows, a timer, quiet mode).

**Zune and Windows Phone (Metro).** "Content before chrome": type is the interface. Panorama headers ran past the edge
of the screen and slid with the content. *Take:* oversized type that runs off the edge and moves at its own speed.
*For us:* room titles that parallax across a room switch.

**Daylight DC-1.** A 60 fps paper-like display, readable in sunlight; "analog-looking objects that are beautiful and
unobtrusive when not in use". *Take:* at rest, look like paper. *For us:* an ink-on-paper Silent palette study.

**Kando (pie menu, works on Hyprland).** Radial menus opened anywhere, with marking gestures. *Take:* a radial menu is
symmetric, and a flick in a known direction works without looking. *For us:* an alternative for P3.4's desktop menu.

**caelestia shell (Quickshell, Hyprland).** A fluid, morphing shell built on the same tools as ours. Listed so we know
the neighbourhood: ZÆTHERION should stay recognisably different from it, not converge on it.

---

## Type, signage and the motion of time

**Swiss railway clock (Hans Hilfiker, SBB).** The red second hand (shaped like the dispatcher's baton) sweeps the dial
in about 58 seconds, pauses at 12 while the clocks synchronise, and then the minute hand jumps. The pause began as
an engineering need and became the clock's signature. *Take:* one deliberate beat a minute. *For us:* this fits
"Silent is still" (Z146) and BUDGETS' "0 frames between minute ticks" exactly: still most of the time, one event each
minute. The island's rolling minute could land after a short rest. A beautiful, cheap signature.

**Solari split-flap boards (Remigio Solari and Gino Valle; Cifra 3 lettering by Massimo Vignelli).** Each character is
a stack of flaps that turns through the alphabet to its target, with the familiar clack. *Take:* change as a mechanical
cascade, staggered per character, with sound. *For us:* the system voice (`> WIFI · ONLINE`) could flap into place in
Overdrive, with a matching sound from the sfx set.

**Wim Crouwel, New Alphabet (1967).** Letters redrawn from horizontal and vertical strokes only, because early CRTs
couldn't draw curves well. Crouwel said it was "never meant to be really used"; it's a thesis, not a typeface. *Take:*
an alphabet made of the medium's own lines. *For us:* a display alphabet made only of our house angles (0°, −12°, 78°),
drawn with Shapes, for boot and Overdrive titles. It would be ours alone.

---

## Space and science

**NASA's Eyes on the Solar System (JPL).** A real-time 3D model in the browser: hundreds of planets and moons and
over 170 missions, with time you can run forwards or back between 1950 and 2050. *Take:* real data, real positions,
and time as a control. *For us:* HomeSky already runs a ±12 h lapse. One shared time-scrub gesture for every room
with a history (the Inbox's comets, Performance, the sky) would make that a system, not a trick.

---

## The web

**Bruno Simon's portfolio (Three.js).** You drive a small car around a 3D world to reach his projects, from the
keyboard; it's the most cited example of a site you navigate as a place. *Take:* navigation as play, with physics.
*For us:* the orbit and the launcher already lean this way; in Overdrive, moving between rooms could carry momentum.

---

## Cautions the research turned up

- **Style that costs legibility gets called out:** Marathon's "fontslop", Signalis's fuzzy text, Death Stranding's
  moment-to-moment reading. Our ratchet and contrast rule (P1, P2) are the guard. Keep them strict.
- **Menu nests tire people.** Zenless Zone Zero's reviews praise its style but complain of tabs inside tabs. Keep
  FART's rooms flat, with one level of pages.
- **Don't copy the famous look.** NERV and Wipeout both have fan kits that copy the surface. Z61 means we take the
  principle (a register change for emergencies; a full ident system) and draw our own.

---

## Sources

- Marathon: [PC Gamer](https://www.pcgamer.com/games/fps/marathon-ui-designer-declares-himself-the-fontslop-merchant-and-promises-bungie-will-never-remove-the-sauce-from-the-ui), [Creative Bloq](https://www.creativebloq.com/3d/video-game-design/bungies-art-director-explains-marathons-controversial-art-style), [Space.com](https://space.com/entertainment/space-games/bungie-explains-marathons-graphic-retro-futurism-aesthetic-and-the-live-narrative-lessons-it-learned-from-destiny-interview), [GamesRadar](https://www.gamesradar.com/games/fps/marathons-ui-is-a-headache-that-i-fear-will-send-me-right-back-to-arc-raiders-tedious-even-for-bungie-grandmaster-of-ridiculous-destiny-currencies)
- Zenless Zone Zero: [Siliconera review](https://siliconera.com/review-zenless-zone-zero-forced-me-to-fix-my-posture), [Pocket Tactics interview](https://pockettactics.com/zenless-zone-zero/interview-2)
- Outer Wilds: [ship log guide](https://nh.outerwildsmods.com/guides/ship-log), [Custom Ship Log Modes](https://outerwildsmods.com/mods/customshiplogmodes/), [Edge review](https://www.pressreader.com/australia/edge/20190620/282278141843961)
- Death Stranding: [Fonts in Use](https://www.fontsinuse.com/uses/67648/death-stranding-video-game), [The Gamer](https://www.thegamer.com/games-with-stylish-great-user-interfaces-ui-hud-menus/), [Game Developer](https://www.gamedeveloper.com/design/a-design-discussion-on-death-stranding)
- Blade Runner 2049: [Territory Studio](https://territorystudio.com/project/blade-runner-2049/), [AWN](https://awn.com/vfxworld/communicating-abstract-user-interfaces-blade-runner-2049), [Adobe](https://blog.adobe.com/en/publish/2017/12/11/screens-help-define-the-world-of-blade-runner-2049), [Design Museum](https://designmuseum.org/exhibitions/past-exhibitions/beazley-designs-of-the-year-2018/qa-with-david-sheldon-hicks-founder-of-territory-studio)
- Wipeout / The Designers Republic: [Fonts in Use, Amalgamation](https://fontsinuse.com/typefaces/246221/amalgamation), [typeface.agency](https://typeface.agency/?p=383), [feedme.design](https://feedme.design/wipeout-font-triakis-extended-font-now-available-for-your-projects)
- Nothing: [Fonts in Use, Ndot](https://www.fontsinuse.com/typefaces/233367/ndot), [Glyph Interface](https://support.nothing.tech/hc/en-us/articles/7456213120273-What-is-the-Glyph-Interface), [Android Authority](https://www.androidauthority.com/nothing-glyph-matrix-gimmick-3602057)
- Teenage Engineering OP-1: [product page](https://teenage.engineering/products/op-1), [Sound on Sound](https://www.soundonsound.com/reviews/teenage-engineering-op-1-field), [Mehatronika](https://magazinmehatronika.com/en/op-1-field-review)
- Mercury OS: [UX Collective](https://uxdesign.cc/introducing-mercury-os-f4de45a04289), [study](https://robenkleene.github.io/2019/06/02/mercury-os-study/)
- Metro / Zune: [Wikipedia](https://en.wikipedia.org/wiki/Metro_(design_language)), [Windows Blog](https://blogs.windows.com/windowsdeveloper/2011/02/17/from-transportation-to-pixels/), [Smashing Magazine](https://www.smashingmagazine.com/2011/12/20/introduction-designing-windows-phone-7-metro/)
- Kando: [project README](https://raw.githubusercontent.com/kando-menu/kando/main/README.md), [Flathub](https://flathub.org/ms/apps/menu.kando.Kando)
- Oblivion: [GMUNK](https://gmunk.com/OBLIVION-GFX), [Behance](https://www.behance.net/gallery/49675041/oblivion-gfx)
- Signalis: [PC Gamer](https://pcgamer.com/signalis-review), [Glancing Signalis](https://steventus.substack.com/p/glancing-signalis-part-1-immersion), [TechRadar](https://techradar.com/features/signalis-turns-a-divisive-survival-horror-trope-into-its-best-feature)
- Arknights: [Tencent Game Academy via 163.com](https://m.163.com/dy/article/EL89O4QK0526DPBA.html), [Apple Developer](https://developer.apple.com/news/?id=cpt08xv8)
- Homeworld: [Deserts of Kharak guide](https://www.gamepressure.com/homeworlddesertsofkharak/the-interface/z48f3c), [Remastered reference card](https://homeworldremastered.neocities.org/download/pdf/referenc.pdf), [Stardock forum](https://forums.stardock.com/154788/command-screens)
- caelestia: [NixOS wiki](https://wiki.nixos.org/wiki/Caelestia_Shell), [GitHub topic](https://github.com/topics/caelestia)
- Playdate: [Wikipedia](https://en.wikipedia.org/wiki/Playdate_(console)), [Clip Content](https://clipcontent.substack.com/p/the-playful-design-details-of-the), [Gizmodo](https://gizmodo.com/panic-playdate-crank-handheld-gaming-console-review-1848699864)
- Alien: Isolation: [Engadget](https://www.engadget.com/2014-10-07-alien-isolation-launch-interview.html), [PC Gamer](https://www.pcgamer.com/why-i-love-the-low-fi-tech-of-alien-isolation), [Game Informer](https://www.gameinformer.com/games/alien_isolation/b/pc/archive/2014/04/19/alien-isolation-developer-diary-details-the-retro-future-aesthetic.aspx)
- Evangelion: [Fonts in Use](https://www.fontsinuse.com/uses/28760/neon-genesis-evangelion), [Ichifuru interview](https://route2015.otakumode.com/interview/04/5/), [Medium](https://medium.com/astromono/the-amazing-ui-design-of-evangelion-de1126a7a85d)
- NASA's Eyes: [NASA](https://science.nasa.gov/eyes/), [JPL](https://www.jpl.nasa.gov/news/explore-the-solar-system-with-nasas-new-and-improved-3d-eyes/)
- SpaceX Dragon: [Space.com](https://www.space.com/spacex-crew-dragon-touchscreen-astronaut-thoughts.html), [InfoQ](https://www.infoq.com/news/2020/06/javascript-spacex-dragon/)
- Wim Crouwel: [MoMA](https://www.moma.org/collection/works/139322), [Wikipedia](https://en.wikipedia.org/wiki/New_Alphabet), [Production Type](https://productiontype.com/article/the-specimen-of-new-alphabet-wim-crouwel-1967)
- Control: [Fonts in Use](https://www.fontsinuse.com/uses/48689/control-video-game), [Kotaku](https://kotaku.com/the-fonts-in-control-make-its-world-feel-way-creepier-1837714580), [Game Developer](https://gamedeveloper.com/design/how-remedy-harnessed-the-ethereal-beauty-of-brutalism-to-shape-i-control-i-)
- Hades: [Kotaku, The Art of Hades](https://kotaku.com/the-art-of-hades-1845443438), [MCV](https://mcvuk.com/business-news/behind-the-art-of-hades-we-value-artistic-integrity-and-excellence-in-artistic-craft-at-supergiant-however-were-first-and-foremost-a-game-design-lead-team/)
- Solari: [Core77](https://www.core77.com/posts/138912), [Wikipedia](https://en.wikipedia.org/wiki/Split-flap_display), [Hackaday](https://hackaday.com/2012/10/17/reverse-engineering-solari-soft-flap-displays)
- The Expanse: [HUDs+GUIs](https://www.hudsandguis.com/home/2021/theexpanse), [Pushing Pixels, Rhys Yorke](https://www.pushing-pixels.org/?p=18324), [Pushing Pixels, Timothy Peel](https://pushing-pixels.org/?p=11393)
- Bruno Simon: [case study](https://medium.com/@bruno_simon/bruno-simon-portfolio-case-study-960402cc259b), [Awwwards](https://www.awwwards.com/sites/brunos-portfolio)
- Swiss railway clock: [Wikipedia](https://wikipedia.com/wiki/SBB_Clock), [Hans Hilfiker](https://en.wikipedia.org/wiki/Hans_Hilfiker), [Mondaine stop2go](https://mondaine.com/pages/stop2go), [Galaxus](https://www.galaxus.ch/en/page/come-to-think-of-it-why-does-the-second-hand-of-the-swiss-railway-clock-pause-at-12-21628)
- Ghost in the Shell: [Sci-Fi Interfaces](https://scifiinterfaces.com/2013/07/01/ghost-in-the-shell-overview/), [grafik.net](https://grafik.net/digital-rain)
- Daylight: [Daylight](https://daylightcomputer.com/), [Gear Patrol](https://www.gearpatrol.com/tech/daylight-computer-dc01-revealed/)
