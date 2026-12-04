pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland

// One screen's Fluid dock (Z250), Impasto's surface: the whole screen on the Top layer, never reserving (windows
// pass under it; a reserved band would re-tile every window as it came and went), taking the pointer only over
// the dock's own `hit` and `sliver` (Dock.qml), so clicks beside it reach the window behind. No keyboard, as in
// Impasto. Unmapped while it has nothing to paint (a fullscreen window on this screen).
PanelWindow {
    id: root
    required property var modelData
    property var host: null
    property var core: null
    property bool editing: false
    // The island's bottom edge is this screen's: the dock steps off it rather than share it (Z250).
    property bool islandBelow: false
    signal launcherRequested()
    readonly property alias dock: dock

    screen: modelData
    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: dock.shown && !islandBelow
    WlrLayershell.namespace: "zaetherion-dock"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region { item: dock.hitArea; Region { item: dock.sliverArea } }

    Dock {
        id: dock
        anchors.fill: parent
        host: root.host
        core: root.core
        screenName: root.modelData?.name ?? ""
        editing: root.editing
        masked: true
        onLauncherRequested: root.launcherRequested()
    }
}
