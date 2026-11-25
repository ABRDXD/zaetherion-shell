# Palette derivation study · 25 November 2026 · Claude C (audit F21)

**Now an option, ATGCL (auto-generated colours; owner, 25 Nov):** Settings › Palette, off by default. While it's
on, `Design` takes the derived roles below instead of the host's. The values are still Astra's to tune (`STEPS`).

Today every surface, line and text colour comes from the host's named roles (`tools/shots.py`'s mapping:
`surface0`, `overlay0`, `overlay2`…). Those names mean different things in different themes, and light palettes
break. This study derives them instead, in OKLCH, from just the **background** and the **accent**, the way Linear
builds its themes. Status colours (warm, danger, success) stay the host's, because their hue carries meaning.

- Derivation: `view/ui/Derive.js` (a QML library over `view/ui/Contrast.js`; Node runs it too). Every knob is in
  its `STEPS` table at the top.
- Tests: `tests/test_palette_derive.py` (Node), on nine grounds: seven published themes plus black and white.
- Renders: `python3 tools/palette_study/render.py` rebuilds this folder. It reads presets from the host's theme
  folder at run time. `derived.json` holds every role and contrast figure.

## How each role is made

| Role | Rule |
|---|---|
| direction | A background with OKLCH L < 0.6 is dark: surfaces step toward white. Otherwise they step toward black. |
| neutral hue | The background's own hue and chroma. A ground with little hue leans toward the accent (a straight line in OKLab's a–b plane, so a cream ground greys toward blue instead of turning green). A grey ground with a grey accent stays grey. |
| `surface` | L ± 0.045, and at least 1.10:1 against the background |
| `surfaceRaised` (also `Design.hover`) | L ± 0.09, and at least 1.22:1 |
| `line` | the first step past the raised surface that reaches **3:1** against the background (WCAG 1.4.11) |
| `text` | L 0.94 (dark) or 0.26 (light), little chroma, held at 4.5:1 on background, surface and raised surface (`Contrast.readable`) |
| `textMuted` / `textFaint` | 55 % / 30 % of the way from text back to the background, then held at 4.5:1 on all three surfaces |
| `selected` (`highlight`) | the accent, its lightness moved until the background colour reads on it at 4.5:1 (primary buttons use the background as their ink) |
| hover tint | the surface mixed 10 % toward `selected` in OKLab (offered, not used by today's `Design`) |

The two contrast floors exist because near black, OKLCH's first steps round to `#000000` in 8 bits. Without them,
the built-in Amoled Black ground would lose every surface.

## What the sheets show

Each PNG pairs **today** (left, the host's roles) with **derived** (right), one form and one preset each, over a
strip of the roles with each text role's worst contrast (red below 4.5:1, or 3:1 for the line):
`{angular,fluid}-{mocha,latte,flexoki-light,rose-pine-dawn,nord}.png`.

Worst contrast on background, surface and raised surface (from `derived.json`):

| Preset | text today → derived | muted | faint | line (on background) |
|---|---|---|---|---|
| Mocha | 6.31 → 10.21 | **3.23** → 4.59 | 5.15 → 5.09 | 3.36 → 3.05 |
| Latte | **4.39** → 10.39 | **2.17** → 4.61 | **3.44** → 4.56 | **2.30** → 3.02 |
| Flexoki Light | 15.00 → 11.52 | **2.89** → 4.53 | 5.75 → 4.84 | **1.55** → 3.04 |
| Rose Pine Dawn | 6.28 → 10.80 | 6.28 → 4.50 | **4.45** → 4.70 | **2.73** → 3.03 |
| Nord | 6.39 → 7.24 | **2.97** → 4.55 | 7.09 → 4.53 | **2.35** → 3.02 |

"Today" is the raw role. Some parts lift their own text through `Design.readable` at draw time, so not every
low figure above shows on screen as low.

## Findings for Astra (looks: yours to judge)

1. **Every derived role passes, on every preset tried.** Today only Mocha's text roles mostly pass. Latte fails four of five.
2. **The derived ink is much stronger** (about 10:1 where themes sit near 6:1). Angular's hover, press, "chosen" and
   selected-toggle fills use the ink, so they turn near-black on light grounds and lose the theme's character (Rose
   Pine Dawn's plum becomes charcoal). The text L (0.94 / 0.26) and its chroma cap (0.02) are the knobs. A softer
   ink, or a separate "strong fill" role for those wipes, would fix it.
3. **On light grounds, muted and faint collapse together.** Holding 4.5:1 on the *raised* surface pushes both to
   nearly the same grey (Latte `#585a5f` / `#575b61`). Three text levels may be one too many at 4.5:1. The other
   option is to require 4.5:1 only on the surfaces each level actually sits on.
4. **Selected is the accent itself** wherever it already reads (Mocha, Flexoki, Nord, Rose Pine Dawn). It replaces
   each theme's `mauve` highlight, so primary buttons change hue on Mocha, Latte and Rose Pine Dawn. Whether
   `selected` should be the accent or a second hue is a look call.
5. **Surfaces are quieter than the themes'.** Mocha's surface is 1.15:1 here against about 1.3:1 in the theme. Raise
   `STEPS.surface` to taste.
6. Lines at exactly 3:1 read heavier than most themes' (Flexoki's own is 1.55:1). 3:1 is the accessibility floor
   for control edges. A decorative divider could take a lower target.

## Open for the owner

- Should ZÆTHERION derive its neutrals at all (one rule for every theme, including light ones), or keep the host's
  names with per-theme fixes? If it derives, does the theme's own `surface0` still win when it passes?
