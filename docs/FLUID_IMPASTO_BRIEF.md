# impasto in ZÆTHERION: licence and credit (Z246)

Z246 (the owner, 30 November 2026: "copy all of IMPASTO") makes the whole impasto shell
(https://github.com/andreumassanet/impasto) the base for Fluid; scope and direction are in
`docs/UI_CREATIVE_HANDOFF.md` § Primary reference for Fluid. This page is only what copying it legally needs.
The owner's resting-desktop reference is `docs/ui/impasto-reference.png`.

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
