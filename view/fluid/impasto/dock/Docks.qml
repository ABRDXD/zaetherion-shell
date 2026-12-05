pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.view.ui
import "Shelf.js" as Shelf

// The Fluid dock on every screen, as Impasto has it (Z250): only in the Fluid form, never in Angular. The shell
// mounts this only where the island runs (ZAETHERION_ISLAND=1), so it is off under the DMS and Impasto frontends,
// where our view doesn't run at all (Z240, Z249).
Scope {
    id: root
    property bool wanted: true
    property var host: null
    property var core: null
    property bool editing: false
    // The screen whose bottom edge the island holds, "" when it sits on top.
    property string islandBottom: ""
    signal launcherRequested()
    readonly property var windows: Array.from(screens.instances)

    Variants {
        id: screens
        // Off from the desktop menu's Hide dock (Z254), kept by the core with the pins.
        model: Shelf.shown(root.wanted, Design.fluid, root.core?.dockData) ? Quickshell.screens : []
        DockWindow {
            host: root.host
            core: root.core
            editing: root.editing
            islandBelow: modelData?.name === root.islandBottom
            onLauncherRequested: root.launcherRequested()
        }
    }
}
