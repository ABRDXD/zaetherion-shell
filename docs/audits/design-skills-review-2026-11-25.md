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
| D2 | Settings sets whole sentences in tracked caps ("CRITICAL: UNTIL DISMISSED", "EVEN IN DO-NOT-DISTURB"). Keep caps for short labels and set explanations in sentence case. | A23, A54 | Astra | Queued |
| D3 | Notifications uses two layouts on one page: Quiet is centred in two columns, the rest are left-aligned label/value rows. | A83 | Astra | Queued |
| D4 | FluidChoice's focus ring boxed the control's full width, empty space included. It now hugs the choices (`view/fluid/FluidChoice.qml`). | B32 | Claude B | **Done** |
| D5 | The launcher overshoots when it opens (`LauncherBody.qml:41`, `LauncherOrbit.qml:58`, `Easing.OutBack`). The island stays as it is (it's the model). | A62 | Astra | Queued |
| D6 | 220 strings use "·" and 18 contain an arrow. Most "·" separate real data. Where one joins a label to an explanation ("PRIVATE APPS · NO PICTURES KEPT"), put the explanation on its own line. "↗" (opens elsewhere) tells the reader something; "Open →" doesn't. | A76, meta strings | Astra | Queued |
| D7 | 16 figures are set at 9 px, below the 12 px caption. Each has a `// scale:` reason, but they are the hardest text to read on the desktop (DayRuler, AttentionBand, ThermalStrata, Wanderer, …). | A57 | Astra | Queued |
| D8 | The catalogue drew FMeter's "disabled" column as *muted*, so a disabled FMeter was never shown. Fixed: the column is now really disabled, and muted has its own row. | Catalogue gap | Claude B | **Done** |
| D9 | Revealed by D8: a disabled FMeter dims only its icon. The label, figure and slider stay full ink. On Latte, muted (`Design.faint`) is barely distinguishable from ink. Part of P3.1's state rule. | B32/F5 family | Astra | Queued |

The new sheets also confirm F5 (P3.1): hover and pressed look the same on FButton, FChoice and FMenuItem, and
FMenuItem's focus looks the same as its hover. It stays in P3.1.

## Not used yet
- **dataviz** fits the chart rooms (Performance, BatteryLedger, DiskTide, AttentionBand) and is the next pass worth
  running.
- **Figma** could hold a copy of the catalogue for Astra, if the owner wants one.
