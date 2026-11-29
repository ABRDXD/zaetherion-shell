# Desktop music widget · Z46 / Z85

| Form | Playing, lyric change and pause | Reduced motion | Ice palette |
| --- | --- | --- | --- |
| Angular | [Preview](angular.webp) | [Direct cue change](angular-reduced.webp) | [Still](angular-ice.png) |
| Fluid | [Preview](fluid.webp) | [Direct cue change](fluid-reduced.webp) | [Still](fluid-ice.png) |

**Angular** borrows AngularMedia's CoverDisc and ink artist tag. The radial
spectrum colours the played fraction of the track. The incoming lyric travels
through the clipped accent band over 400 ms. Its letter colour changes exactly
at the band edge. The following line stays visible below.

**Fluid** uses the Media room's separate artwork and lyric columns. The lyric
lines travel up a curved rail over 520 ms. Approaching the reading point, the
incoming line enlarges and takes the palette accent. The marker lifts and
returns to its seat as the outgoing line recedes.

The fixture uses the same invented track, audio bins, words and original sleeve
for both forms. Crimson was the saved shell palette when the previews were
made. All widget chrome reads Design roles, including the island colour. Pause
holds the current lyric and position and rests the spectrum. Reduced motion
switches lines in place. The study keeps time and cue input outside the face.

Run `python tools/music-widget-study/render.py` for the 824 × 398 Qt 6 offscreen
software references. The script checks pause, the direct cue change, no player,
missing lyrics, missing artwork, palette changes, and destruction/recreation
of the widget when workspace occupancy changes. Palette restoration is checked
exactly. The recreation check allows subpixel text antialiasing differences
(up to one level RMS per channel over the frame).

**Design decision.** Keep Angular's cut-band cue and Fluid's curved lyric
column by form, or revise one before component extraction. For visual parity,
compare the cover, artist/title hierarchy, lyric before/during/after the cue,
spectrum and pause state. Claude B owns MPRIS, lyric timing, spectrum leases,
widget layout persistence and native integration after approval.
