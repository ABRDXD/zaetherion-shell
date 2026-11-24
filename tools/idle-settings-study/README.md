# Idle Settings · visual review

| Form | Playback holds and releases idle | Ice | Crimson |
| --- | --- | --- | --- |
| Angular | [Motion](angular-hold.webp) | [Still](angular-ice.png) | [Still](angular-crimson.png) |
| Fluid | [Motion](fluid-hold.webp) | [Still](fluid-ice.png) | [Still](fluid-crimson.png) |

Angular uses the existing Cutline index and its 78° angle. Four stepped blades
carry the time and action together. A media hold pulls a latch across the
schedule and seats the blades at a common level, in order. Release restores
the staircase. Fluid uses the existing Limb index. The four times follow its
curve into the page. A hold draws the lit arc back past each stop, empties its
marker and lowers the contour. Release traces the path forward. Status text
names the inhibitor throughout. At rest the diagram holds its position.

IdlePage.qml reads shell Design roles. Schedule.qml watches those roles when
painting, including changes while the page is open. The render host supplies
Ice and Crimson from the repository's palette catalogue as fixture selections.
The saved selection when the references were made was Ice. The selected
palette, including the background and ink, belongs to the shell. Each form
keeps its composition as colours change.

Run `python tools/idle-settings-study/render.py` to reproduce the Qt 6
offscreen references. The fixture loads the actual navigation components in
a private Quickshell instance. The WebPs sample the 400 ms Angular and 510 ms
Fluid hold and release paths. The renderer also switches the mounted page to
Crimson and back to Ice, verifies the restored pixels, and compares direct
reduced-motion entry into the held state with the settled hold frame. Separate
application and Stay awake fixtures exercise the status line.

The four readings are elapsed idle thresholds under Z38. The study does not
write timeouts. Claude B supplies inhibition and Stay awake state after review.

## Next action reading · review variation

[Angular motion](angular-reading.webp) · [Fluid motion](fluid-reading.webp).
Compare the original pause gestures above with the version that places live
time beneath the four thresholds. The fixture starts at 02:21 of inactivity.
The scale advances under a fixed index; the flag marks Dim at 02:30. Playback
holds the reading at 00:07 remaining. Release advances the fixture clock
again. The elapsed value comes from the host. The study makes no change to
idle timing or inhibitor policy.

Run `python tools/idle-settings-study/render.py --reading` for these two
animations and their held-state stills. Both read the palette through Design.
The reduced-motion hold goes directly to the same state. This variation
awaits the owner's review before native extraction.
