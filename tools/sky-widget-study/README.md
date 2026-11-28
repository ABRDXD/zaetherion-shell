# Desktop sky · sunrise

Open `angular.webp` and `fluid.webp` side by side. Both condense the same twelve-minute synthetic morning into a few seconds. Sunrise is at 06:58. The rendered time and countdown follow the fixture. The terrain and Sun illustrate that event schematically.

| Reference | Angular | Fluid |
| --- | --- | --- |
| Sunrise passage · Crimson | [Motion](angular.webp) | [Motion](fluid.webp) |
| Reduced motion · direct change | [Motion](angular-reduced.webp) | [Motion](fluid-reduced.webp) |
| Morning · Crimson | [Still](angular.png) | [Still](fluid.png) |
| Same morning · Ice | [Still](angular-ice.png) | [Still](fluid-ice.png) |
| Original 438 × 150 preset slot | [Still](angular-compact.png) | [Still](fluid-compact.png) |

Angular carries the sloping section, horizon and warm solar mark from the shell's Home sky. Keep the event time anchored while the disc passes behind the ridge and the lower register advances. Fluid places the sky inside a circular opening. Its perimeter marker climbs with the Sun, while the right column reads First light, Sunrise and Morning light. In both forms the palette supplies the island, ink, accent and sunlight. A missing event shows an unavailable reading, with the solar disc, timing and moving indicator removed.

`SkyFace.qml` owns the composition. `Horizon.qml` draws the original terrain, solar disc and dial from the supplied position. `Study.qml` supplies the fixture and destroys the whole face on workspace occupancy. The preview film advances time for review. A settled input requires no animation timer in the face. Reduced motion presents the new reading and matching solar position in one update.

Run `python3 tools/sky-widget-study/render.py` from the repository root. The offscreen Qt 6 runner uses synthetic times, isolated state and public palette fixtures. It checks both palettes, exact palette restoration, a stationary reading, missing data, widget destruction and recreation, compact layout, and direct endpoint parity. Recreated frames allow less than one channel level RMS for raster edge differences. For visual parity compare the rim of the Sun at the ridge, the fixed sunrise time, the two distinct progress indicators and the compact label spacing.

The earlier desktop collection at `9936847` establishes the preset slot. This study is for visual review. The native component, data binding and integration are pending.
