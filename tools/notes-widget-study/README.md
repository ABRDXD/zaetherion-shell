# Desktop notes

Review `angular.webp` and `fluid.webp`. Both show the same fixture change from *Studio list* to *Binding notes*. The desktop collection at `9936847` established a 338 × 178 note slot with a title and a short body. These studies add an entry change, the empty collection, and long copy at that slot size. The switch between entries is a visual fixture. Navigation and persistence remain open to native integration.

| Reference | Angular | Fluid |
| --- | --- | --- |
| Change of note | [Indexed sheets](angular.webp) | [Turning leaf](fluid.webp) |
| Direct change for reduced motion | [Angular](angular-reduced.webp) | [Fluid](fluid-reduced.webp) |
| Second entry, Crimson | [Angular](angular.png) | [Fluid](fluid.png) |
| Same entry, Ice | [Angular](angular-ice.png) | [Fluid](fluid-ice.png) |
| Original slot | [Angular](angular-compact.png) | [Fluid](fluid-compact.png) |
| Long title and body in original slot | [Angular](angular-long.png) | [Fluid](fluid-long.png) |
| Empty collection | [Angular](angular-empty.png) | [Fluid](fluid-empty.png) |

Angular keeps the sheet and writing rules anchored. The numbered tab pulls left under tension, the next note and number register together, and the tab catches on its fold. Three short strokes pass along the ruled margin. In the encoded preview the new body is fully readable 56 ms after motion starts and the last moving frame ends at 140 ms. The earlier whole-sheet transition took 630 ms. [Synchronized comparison, previous on the left](angular-comparison.webp). Fluid reveals the next leaf beneath the first. A moving fold and narrowing shadow mark the lifted page. Both papers, their edges, and their ink respond to the selected shell palette. Long titles and bodies elide inside their own areas. Empty collections omit the folio.

`NotesFace.qml` owns the sheet change. `NotePage.qml` draws the writing surface. `Study.qml` supplies synthetic entries and destroys the face when the fixture workspace is occupied. A settled face has no animation timer. For reduced motion the fixture applies the destination directly.

Run `python3 tools/notes-widget-study/render.py`. The offscreen Qt 6 runner uses isolated state and public palette fixtures. Compare the settled note, stable hold, palette restoration, empty and long-copy states, compact size and workspace destruction/recreation. Direct endpoint and recreation comparisons allow less than one channel level RMS for glyph-edge rasterization. This checkpoint is visual review only.
