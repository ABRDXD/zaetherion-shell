# Astra brief · Port Impasto to ZÆTHERION Fluid (Z246)

Start the Fluid port in an isolated ZÆTHERION worktree. The owner used Impasto as their daily shell
for a long time and wants its whole UI, down to the small details they noticed every day. Use the
[creative handoff](UI_CREATIVE_HANDOFF.md#primary-reference-for-fluid) and the owner's
[26 October desktop screenshot](ui/impasto-reference.png). The screenshot sets the resting composition.
Use upstream to establish the behaviour of states and transitions the screenshot cannot show.
The reference revision is [Impasto at `311b808`](https://github.com/andreumassanet/impasto/tree/311b808afaef4f5eb729fbbd4df8ed7e1db77bdb).

## First working slice

1. Read `AGENTS.md`, `HANDOFF.md` and Z246 in `docs/DECISIONS.md`. In the pinned Impasto tree, trace
   `home/.config/quickshell/shell.qml` into `bar/Bar.qml`, `bar/widgets/DynamicIsland.qml`,
   `bar/island/IslandRest.qml`, `bar/island/LauncherPanel.qml`, `desktop/Desktop.qml`,
   and `theme/Motion.qml`. Map the rest of the UI as you trace it. For each surface, record the source
   files, visible states, interactions, dependencies and corresponding ZÆTHERION component or service.
   Cover bar, island panels, launcher, notifications, overview, widgets and editor, dock, capture,
   lock, on-screen keyboard, settings, theme and materials. Note any assets whose reuse terms need checking.
2. Build a runnable Fluid slice with the screenshot's top-edge island and widget composition. Start with
   clock and media rest states, a working launcher morph and return to rest, and representative status
   and music widgets using fixture data. Carry across the geometry, typography, icon and baseline
   alignment, padding, meter shapes, status colors, and the order in which content appears and disappears.
   Exercise click and keyboard opening, focus and dismissal, and rapid reversal mid-transition.
3. Bind to ZÆTHERION's existing actions and state through its adapters. Use the established `Design`
   and `Motion` roles for the Fluid presentation and keep Angular on its existing path. Exercise Silent,
   Overdrive and reduced motion with fixtures. Use offscreen or nested Hyprland for the worktree preview.
   Keep package installation, system configuration and live-session changes outside the preview.

## What to hand back

- A branch and commit with the runnable slice, how to launch its fixture, and the inventory for the remaining port.
- Side-by-side captures at 1920×1080 and at a narrower width. Include the resting desktop, open launcher,
  and paused and playing media. Record the morph in both directions and its reduced-motion endpoint.
  Match palette and data across comparisons where possible. Identify details verified against running
  Impasto and details inferred from the source or the reference screenshot.
- The differences still visible, the checks you ran and their results, and the next surface to port.
  Use close views to check the small details as well as full-screen captures to check the composition.

## Licence and credit

- **impasto is GPL-3.0** (Copyright © 2026 Andreu Massanet), the same licence as ZÆTHERION, so its code may be copied.
- **Every copied or adapted file** keeps impasto's header (it carries the repo address) and adds a line
  `Adapted for ZÆTHERION, <date>: <what changed>` (GPL-3.0 §5a, prominent notice of modification).
- **The first port** adds impasto to `NOTICE` (as Caelestia is credited) and its licence text to `licenses/impasto-GPL-3.0.txt`.
  impasto's README also asks for a credit line back to the repo; give it in `NOTICE`.
- **Its own third-party parts** keep their licences: Inter and JetBrains Mono (OFL), Bibata, Papirus, the six bundled
  palettes (Catppuccin, Tokyo Night, Gruvbox, Nord, Rosé Pine), its 33 paintings and video wallpapers: check each
  before copying an asset; don't copy the paintings without their own terms.
- **Layout upstream:** the shell is `home/.config/quickshell/` (`shell.qml`; `theme/` with `Theme.qml`, `Palettes.qml`,
  `Motion.qml`; `components/`, `desktop/`, `bar/`, `deck/`, `dock/`, `lock/`, `settings/`, `services/`). Clone it beside the
  repo for reference (`~/src/impasto-ref`), never into the tree.
