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

Angular uses the left rule as the transition track. A clipped pointer lights the existing ticks as it travels down the margin. The text above its tip is the incoming entry, and the text below belongs to the outgoing entry. The number changes at the bottom stop and the highlight settles. The WebP contains 460 ms of motion between reading holds. [Compact motion at the original slot size](angular-compact.webp). The earlier 140 ms tab study and its comparison are archived at `4f9733f`. Fluid reveals the next leaf beneath the first. A moving fold and narrowing shadow mark the lifted page. Both papers, their edges, and their ink respond to the selected shell palette. Long titles and bodies elide inside their own areas. Empty collections omit the folio.

## Native Angular face

Mount `AngularNotes` from `qs.view.widgets.notes` inside the desktop widget’s occupancy-controlled Loader. It fits the allocated slot and has an implicit size of 338 × 178. The host supplies an immutable snapshot for the selected entry, refreshing it on edits and selection changes.

```qml
import qs.view.widgets.notes

AngularNotes {
    anchors.fill: parent
    note: selectedNoteSnapshot
}
```

Supply `{id, title, body, ordinal, count}`, with a stable entry ID and a one-based ordinal. Pass `null` for an empty collection. The first selection appears immediately. Changing the ID runs the 460 ms sweep. Edits with the same ID update the text in place. A second selection during a sweep settles directly on the latest entry. Clearing, hiding, or enabling reduced motion also settles immediately. The shared cue reads the shell’s motion preference and releases its animation registration on widget destruction. Selection, persistence, workspace occupancy and input routing belong to the host.

[Light-palette reference](angular-light.png) uses a synthetic light island to exercise shared text contrast.

The native files are `view/widgets/notes/AngularNotes.qml` (public component), `AngularNoteTransition.qml` (margin and clipping), and `AngularNotePage.qml` (paper and typography) in the same folder. The integration branch already supplies the shared Design contrast helpers used here. The Fluid study remains in this directory pending its own design decision.

Run `python3 tools/notes-widget-study/render.py`. The Qt 6 offscreen runner reproduces the native Angular artwork at full and compact sizes using synthetic entries. Compare against the eight Angular references at `f450188`, excluding the historical comparison. Check that the incoming title and first body line appear in separate stages, the tab changes at the bottom, the selected palette carries through, and reduced motion reaches the same endpoint. `NativeCheck.qml` exercises the public component with real selection updates, rapid switching, edits, clear, hide, reduced motion, and unload/recreation.
