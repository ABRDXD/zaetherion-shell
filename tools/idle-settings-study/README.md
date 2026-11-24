# Idle Settings · approved Angular and Fluid panels

Both Timers-based panels are approved. The reusable page is
[IdleSettings.qml](../../view/idle/IdleSettings.qml). The native handoff and
reference renders are under **Approved Idle panels** below.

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

## Approved Idle panels

| Form | Running | Hold and release | Held |
| --- | --- | --- | --- |
| Angular | [Still](angular-panel.png) | [Motion](angular-panel.webp) | [Still](angular-panel-held.png) |
| Fluid | [Still](fluid-panel.png) | [Motion](fluid-panel.webp) | [Still](fluid-panel-held.png) |

Angular uses the native TemporalContours component from AngularTimers and the
same opaque Plane for its countdown. The contour sources follow the time left
until Dim and Lock. On hold the four deadline rows seat along the cut and the
field settles behind the fixed reading. Fluid borrows the composition of
FluidTimers: the reading in open sky, the controls on the planet face and a
curved horizon. Here the horizon carries the four deadlines. Media playback
eclipses the ringed planet; release uncovers it as the countdown resumes.

Both show media playback, application holds and the fixture Stay awake control
together. To reproduce the two loops, both endpoint stills, the reduced-motion
hold and the palette swap, run `python tools/idle-settings-study/render.py --panel`.
The fixture uses the repository's Ice and Crimson palette entries. The
native component reads Design directly, including changes while visible.

### Native handoff to Claude B

Import `qs.view.idle` and load `IdleSettings` as the Idle section, inside
the existing Cutline or Limb navigation. The component owns the Idle heading.
Bind the content width and honour its implicit height in the section's scroll
area. It stacks the Angular countdown above its rows below 660 px and wraps
the inhibitors below 390 px. Destroy the page when the section closes.

| Input or signal | Host contract |
| --- | --- |
| `elapsedSeconds` | Current authoritative idle duration in seconds. A negative value gives an unavailable reading. Supply the held reading during inhibition. |
| `nextStage` | Index of the upcoming Z38 action. Dim, Lock, Screen off and Suspend use 0–3. Supply −1 when no action is pending. |
| `mediaPlaying`, `applicationInhibited`, `stayAwake` | Independent booleans. Each inhibitor remains visible and any active inhibitor holds the panel. |
| `reducedMotion` | Bind the host's motion setting. The page snaps directly to its held or released appearance when true. |
| `stayAwakeRequested(enabled)` | Forward the request to the authoritative control and feed the result back through `stayAwake`. |

Claude B owns the Settings route, idle state and actions, integration tests
and merge. The fixture supplies sample progress for the reference animations.
In native use the component animates its own hold transition.

For visual parity, compare the offscreen results against the six
`*-panel*` assets at `5cd2483`. Verify the two endpoint stills, the countdown
freezing at seven seconds, the reveal on release and the selected palette.
Run `QT_LOGGING_RULES=qml.debug=true python tools/cuetest.py IdleSettingsTest.qml`
for both forms' deadline, inhibitor, compact-layout and request-signal checks.
