"""Read installed palettes without importing or modifying either host's settings."""
from __future__ import annotations

import re
from pathlib import Path

HEX = re.compile(r"^#[0-9a-fA-F]{6}$")
TEXT_CONTRAST = 4.5
DEFAULT = "dms:amoledBlack"
DEFAULT_COLORS = dict(background="#000000", surface="#000000", surfaceRaised="#000000", text="#e6f0ff",
                      textMuted="#999999", textFaint="#999999", line="#555555", accent="#ffffff",
                      warm="#ffcc00", danger="#dd0000", success="#ffffff", highlight="#ffffff")
# Sumi (墨, ink): the lock's colours as a palette (Z259, the owner: "I MEAN THE LOCK SCREEN COLORS ... I WANT THE WHOLE
# DESKTOP TO FEEL COHESIVE"; then "it still looks like a normal AMOLED black, i want more colors used from the palette").
# The lock is a silver print on warm paper (view/lock/Deck.js, tone "toned"); Sumi is that print in full: a warm black
# ground (not true black), umber surfaces, paper-white ink, sepia for what is chosen, amber and rust for warnings and
# alarms, and a sage for what went well, the toner colours of an old print; and the lock's grain over it all
# ("add a grain texture to really sell it"): `grain` is the noise's strength, the lock's toned 0.14 (Deck.js); and
# depth ("now i want more depth in the UIs"): `relief` 1 raises surfaces as the lock's keys stand, and vignettes the edges.
SUMI = dict(grain=0.14, relief=1.0, background="#0e0c0a", surface="#1c1814", surfaceRaised="#2b251e", text="#f2ebde", textMuted="#b9ab94",
            textFaint="#8c7f6c", line="#4a4136", accent="#d9b98a", warm="#d08f4a", danger="#c86448", success="#9fae7e",
            highlight="#efe4cf")
# Original studies, not a new default. The owner selects which to keep (OPEN 20).
STUDIES = {"Crimson": "#ff657a", "Ice": "#8edfff", "Acid": "#c4f56a", "Amber": "#ffc66d",
           "Violet": "#c6a0ff", "Mono": "#e8e8e8", "Mint": "#83ecc3", "Rose": "#ff9ed0",
           "Cobalt": "#93b7ff", "Copper": "#eeb08c"}


def luminance(color: str) -> float:
    channels = [int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    linear = [v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in channels]
    return sum(v * weight for v, weight in zip(linear, (.2126, .7152, .0722)))


def contrast(a: str, b: str) -> float:
    x, y = sorted((luminance(a), luminance(b)))
    return (y + .05) / (x + .05)


def readable(color: str, backgrounds: tuple[str, ...]) -> str:
    """Keep a role when readable; otherwise move minimally toward readable black/white."""
    score = lambda c: min(contrast(c, bg) for bg in backgrounds)
    if score(color) >= TEXT_CONTRAST:
        return color
    target = max(("#000000", "#ffffff"), key=score)
    start = [int(color[i:i + 2], 16) for i in (1, 3, 5)]
    end = [int(target[i:i + 2], 16) for i in (1, 3, 5)]
    for step in range(1, 101):
        mixed = "#" + "".join(f"{round(a + (b - a) * step / 100):02x}" for a, b in zip(start, end))
        if score(mixed) >= TEXT_CONTRAST:
            return mixed
    return target


# Textures a palette may carry besides colours, each with its ceiling: `grain`, the noise over the panel and the desktop
# (past 0.3 it hides small type); `relief`, how far surfaces stand up (lit tops, shadowed feet, the vignette), 0–1.
TEXTURES = dict(grain=0.3, relief=1.0)


def normalize(colors: dict) -> dict:
    result = {**DEFAULT_COLORS, **{k: v.lower() for k, v in colors.items()
                                  if k in DEFAULT_COLORS and isinstance(v, str) and HEX.fullmatch(v)}}
    backgrounds = (result["background"], result["surface"])
    for role in ("text", "textMuted", "textFaint", "accent", "warm", "danger", "success", "highlight"):
        result[role] = readable(result[role], backgrounds)
    # A chosen palette keeps the island on its base: blue accents must not become its background.
    result["islandBackground"] = result["background"]
    # Textures, not colours (0 or absent: none).
    for texture, ceiling in TEXTURES.items():
        value = colors.get(texture)
        if isinstance(value, (int, float)) and not isinstance(value, bool) and 0 < value <= ceiling:
            result[texture] = float(value)
    return result


def catalogue(presets: Path | None = None, themes: Path | None = None, generated: Path | None = None) -> dict:
    """The folders are the hosts' own (adapters/common/palette_sources.py knows which); tests pass private ones."""
    from adapters.common.palette_sources import installed_palettes
    entries = {}

    def add(key, name, source, colors, study=False):
        entries[key] = dict(id=key, name=name, source=source, study=study, colors=normalize(colors))

    add(DEFAULT, "Amoled Black", "DMS", DEFAULT_COLORS)
    add("zaetherion:sumi", "Sumi", "ZÆTHERION", SUMI)
    for entry in installed_palettes(presets, themes, generated):
        add(entry["id"], entry["name"], entry["source"], entry["colors"])
    for name, accent in STUDIES.items():
        add("amoled:" + name.lower(), name, "AMOLED studies", dict(DEFAULT_COLORS, accent=accent,
            highlight=accent, warm=accent, success=accent, text="#eeeeee", textMuted="#aaaaaa", textFaint="#aaaaaa"), True)
    return entries
