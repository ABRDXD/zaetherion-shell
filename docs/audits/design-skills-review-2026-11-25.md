# ZÆTHERION against the design skills · 25 November 2026

The owner added UI design skills and asked for them to be used on ZÆTHERION. Two were applied:
- **frontend-design**, as a critique: does each visual device carry information? Is the type hierarchy clear? Is
  ambient motion held back?
- **slop-patterns**, a library of 562 known AI-design tells. All 562 were read. Its automatic checker reads only
  CSS, HTML and JSX, so the QML was matched by hand, and no code left the machine.

The evidence is the code (`view/`), the catalogue sheets (Mocha and Latte) and the Settings capture. Baseline:
`s0-seed` at `682eb3f`. Findings are **D1–D9**, so they don't clash with F1–F21 and G1–G10. Tags: **Astra** (looks),
**Claude B** (behaviour, wiring).

The owner's taste picks HUD type, monochrome and texture (17 Nov), and those choices win over the skills' defaults.
So the findings below don't ask to drop caps, mono or hairlines. They ask that each one earns its place.

## Already holding up well
- **Type sizes:** one 7-step scale (`Design.caption` … `display`), enforced by `test_layout`.
- **Angle:** one angle, −12°.
- **Ambient motion:** no endlessly looping animations anywhere in `view/`, so no pulsing dots.
- **Effects:** no blur or frosted glass.
- **Status:** toggles say ON/OFF in words, not by colour alone.
- **Screen readers:** 78 screen-reader names on controls.

## Findings

| # | Finding | Pattern | Who | State |
|---|---|---|---|---|
| D1 | Settings' index numbers 01–08 were the loudest thing in the navigation (`Design.figure`) but did nothing. Now pressing 1–8 opens that section while Settings is open. | A77 Decorative 01 02 03 | Claude B | **Done** |
| D2 | Settings sets whole sentences in tracked caps ("CRITICAL: UNTIL DISMISSED", "EVEN IN DO-NOT-DISTURB"). Keep caps for short labels and set explanations in sentence case. | A23, A54 | Claude B (owner's ask) | **Done**, open to Astra |
| D3 | Notifications uses two layouts on one page: Quiet is centred in two columns, the rest are left-aligned label/value rows. | A83 | Claude B (owner's ask) | **Done**, open to Astra |
| D4 | FluidChoice's focus ring boxed the control's full width, empty space included. It now hugs the choices (`view/fluid/FluidChoice.qml`). | B32 | Claude B | **Done** |
| D5 | The launcher overshoots when it opens (`LauncherBody.qml:41`, `LauncherOrbit.qml:58`, `Easing.OutBack`). The island stays as it is (it's the model). | A62 | Claude B (owner's ask) | **Done**, open to Astra |
| D6 | 220 strings use "·" and 18 contain an arrow. Most "·" separate real data. Where one joins a label to an explanation ("PRIVATE APPS · NO PICTURES KEPT"), put the explanation on its own line. "↗" (opens elsewhere) tells the reader something; "Open →" doesn't. | A76, meta strings | Claude B (owner's ask) | **Done**, open to Astra |
| D7 | 16 figures are set at 9 px, below the 12 px caption. Each has a `// scale:` reason, but they are the hardest text to read on the desktop (DayRuler, AttentionBand, ThermalStrata, Wanderer, …). | A57 | Claude B (owner's ask) | **Done**, open to Astra |
| D8 | The catalogue drew FMeter's "disabled" column as *muted*, so a disabled FMeter was never shown. Fixed: the column is now really disabled, and muted has its own row. | Catalogue gap | Claude B | **Done** |
| D9 | Revealed by D8: a disabled FMeter dims only its icon. The label, figure and slider stay full ink. On Latte, muted (`Design.faint`) is barely distinguishable from ink. Part of P3.1's state rule. | B32/F5 family | Claude B (owner's ask) | **Done**, open to Astra |

The new sheets also confirm F5 (P3.1): hover and pressed look the same on FButton, FChoice and FMenuItem, and
FMenuItem's focus looks the same as its hover. It stays in P3.1.

## Not used yet
- **dataviz** fits the chart rooms (Performance, BatteryLedger, DiskTide, AttentionBand) and is the next pass worth
  running.
- **Figma** could hold a copy of the catalogue for Astra, if the owner wants one.

## Second pass, same day: the look items, at the owner's ask

The owner, 25 Nov: "do the rest too, just make sure to document those". Then: "use the skills … as much [as you can]
and i wanna see the difference between using them and not using them". So D2–D9 were done by Claude B rather than
queued for Astra. **Every value below is open for Astra to retune on 28 Nov.** Branch `b-design-looks`.

- **D2** (A23, A54): `SettingChoices` notes use the aside voice (`aside: true`, sentence case, first letter
  capitalised by the part). The sentences in Notifications, Clips and Island explain in that voice too.
- **D3** (A83): `SettingChoices` sets its label, readout and note on one left edge in Angular (before: centred unless
  compact). One left edge per column on every Settings page.
- **D5** (A62): `LauncherBody` (birth) and `LauncherOrbit` (swing) use `Motion.roles.arrival.easing` (OutQuart)
  instead of OutBack with `Motion.overshoot` (0.55, about 1% past). The island and `Workspaces` are unchanged.
- **D6** (A76): `SettingsAction`'s default glyph goes from "↗" to none, since every Settings action acts in place.
  Explicit "×" and "+" stay. "PRIVATE APPS · NO PICTURES KEPT", "HISTORY · KEPT BY DMS" and "AT REST · HOVER
  SHOWS EVERYTHING" split into a label and a sentence. "QUICK PASTE · SUPER+V" stays, since the shortcut is data.
- **D7** (A57, A122; dataviz: chart text wears the text roles): the 16 × 9 px figures move to `Design.caption`.
  No new size step. Hover labels pinned at fixed offsets (`y: -12`, `lineY - 14`, `y: -11`) sit by their own
  `implicitHeight`. Rough-day renders show no collisions (Inbox band, Home ruler).
- **D9**: `FMeter` fades as a whole when disabled (0.45, as `FButton` and `SettingsAction` do; the inner icon button
  keeps opacity 1 so the two fades don't compound). Muted, the handle and label go faint along with the fill.
- **A23 on Island**, found while comparing: the "AT REST" heading sat over a field also labelled "AT REST". The field
  now reads **PRESET** in Angular, as Fluid already did.
- **Empty-state copy** (frontend-design: "emptiness is a moment for direction, not mood"): "wi-fi is off. nothing to
  hear." → "Wi-Fi is off. Turn it on to see networks."; "no one paired. yet." → "No devices paired yet. Scan to find
  one."; "bluetooth is off." → "Bluetooth is off. Turn it on to pair a device."; "nothing saved." → "No saved
  networks yet."; "listening for networks…" → "Looking for networks…".

The comparison (without / with, from the same fixture data) is a private page for the owner:
https://claude.ai/artifact/KrXLZAAqCKTqDwqfqtPZoN
