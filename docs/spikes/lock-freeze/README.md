# Spike: can the lock's first frame be a freeze of the desktop? (6 Dec 2026, Claude A)

**Yes, if each output is captured before `WlSessionLock.locked` goes true.** Quickshell 0.3.2, Hyprland 0.57.2,
the nested Hyprland of `tools/nested_hypr.py` (headless output ZTEST, 60 Hz, recorded with wf-recorder).

## What works

1. Per output, a `ScreencopyView { captureSource: screen; live: false }` with `opacity: 0` in a window the shell
   already has on that output. Capture arrives **35–52 ms** after it is asked for (5 runs).
2. When every output has `hasContent`, set `locked: true`. In each `WlSessionLockSurface`, on `onScreenChanged`
   (its `screen` is still null in `Component.onCompleted`), move that output's ScreencopyView into the surface
   (`parent = slot; opacity = 1`). Moving the item to another window keeps its picture.
3. Result in **4 of 4 runs**: the frame after the last live desktop frame is the lock showing the freeze. No black
   or blank frame at the join, and the freeze holds still for the whole lock (200+ frames checked). On unlock the
   live desktop returns the next frame.

## Limits found

- **The freeze is 2 frames (~33 ms) behind the last live frame.** Moving content (a video, the moving bar here) steps
  back by two frames at the cut. A still desktop shows no step.
- **An output that isn't drawing never answers** (here the nested window's own hidden output; on hardware, a screen
  that is off). Without a deadline the lock never goes up. With a 150 ms deadline it goes up anyway, and that output
  shows no freeze. The owner's answer for an output with no visible clock is "go straight to the lock poster", and
  the same fits here. While waiting, the desktop is still live for up to that deadline.
- **Capturing from inside the lock surface is a race.** Of 2 runs, one showed only black for the whole lock. The other
  showed one black frame, then the desktop. Don't use it.

## For the build

`grabToImage` on the shell's own items (the draft in `~/src/zaetherion-clock-pull-lock`) is also asynchronous: it
needs the source window to draw again. Then the same rule holds: wait for every grab (with a deadline) before
`session.locked = true`, or the first lock frame comes up without the board. That draft isn't measured here.
`grabToImage` only sees ZÆTHERION's own layers, not app windows over them. ScreencopyView sees the whole screen.

Not checked: real GPU outputs, two physical monitors, fractional scale, a locker started by logind's
`lock-session` through the core, suspend on lid close. The draft already skips the freeze for `reason: "sleep"`,
which keeps lock-before-suspend fast.

## Rerun

    tools/nested_hypr.py start
    NEED=1 docs/spikes/lock-freeze/run.sh before   # prints the recording's folder
    python3 -I docs/spikes/lock-freeze/frames.py "$XDG_RUNTIME_DIR/lock-freeze/before"
    docs/spikes/lock-freeze/run.sh inside; python3 -I docs/spikes/lock-freeze/frames.py "$XDG_RUNTIME_DIR/lock-freeze/inside"
    tools/nested_hypr.py stop

`NEED=1` locks once one output has answered, skipping the hidden one. Without it you see the 150 ms deadline at work.
`frames.py` prints runs of like frames and the join: the white bar's x in the last six live frames, then in the first lock frame.
