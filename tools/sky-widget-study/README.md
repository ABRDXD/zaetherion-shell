# Desktop sky · sunrise

Open `angular.webp` and `fluid.webp` side by side. Both condense the same twelve-minute synthetic morning into a few seconds. Sunrise is at 06:58. The rendered time and countdown follow the fixture. The terrain and Sun illustrate that event schematically.

| Reference | Angular | Fluid |
| --- | --- | --- |
| Sunrise passage · Crimson | [Motion](angular.webp) | [Motion](fluid.webp) |
| Reduced motion · direct change | [Motion](angular-reduced.webp) | [Motion](fluid-reduced.webp) |
| Morning · Crimson | [Still](angular.png) | [Still](fluid.png) |
| Same morning · Ice | [Still](angular-ice.png) | [Still](fluid-ice.png) |
| Original 438 × 150 preset slot | [Still](angular-compact.png) | [Still](fluid-compact.png) |

Angular keeps the event time on a cut plate. A hollow sight tracks the Sun’s upper edge through a triangulated ridge before it becomes visible. At contact a narrow glint opens along the crest, then daylight picks out the exposed facets. The pointer crosses the fixed 06:58 notch in the lower time scale. Fluid opens the whole face onto water. The near bank wraps around the type. As the Sun clears the far bank, “First” lifts to reveal “Morning” above the anchored word “light”. The reflection gathers below the Sun and spreads into broken strokes. Both forms derive their island, ink, accent and sunlight from the selected palette. When the event is unavailable the time reads as a dash and the solar disc and moving marks disappear.

`SkyFace.qml` owns the composition. `Horizon.qml` draws the original ridge, solar path and water reflection from the supplied position. `Study.qml` supplies the fixture and destroys the whole face on workspace occupancy. The preview film advances time for review. A settled input requires no animation timer in the face. Reduced motion presents the new reading and matching solar position in one update.

Run `python3 tools/sky-widget-study/render.py` from the repository root. The offscreen Qt 6 runner uses synthetic times, isolated state and public palette fixtures. It checks both palettes, exact palette restoration, a stationary reading, missing data, widget destruction and recreation, compact layout, and direct endpoint parity. Recreated frames allow less than one channel level RMS for raster edge differences. For visual parity compare the rim of the Sun at the ridge, the fixed sunrise time, the sight and reflected light and the compact label spacing.

The earlier desktop collection at `9936847` establishes the preset slot. This study is for visual review. The native component, data binding and integration are pending.
