pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui

// Over one screen while the desktop menu or the widget editor is open (Z86). The menu sits at the right-click,
// kept inside the screen; a click outside it or Escape dismisses it. Edit widgets opens the placement the form
// was picked with (Angular: Chase, Fluid: Margin); Wallpaper, Theme and Settings open FART's Settings there.
// Switch to DMS and Switch to Impasto hand the desktop to that shell's own frontend (tools/frontend, Z240, Z249: the
// owner's fallbacks).
FocusScope {
    id: root
    property string mode: "menu"  // "menu" or "edit"
    property point at
    property string monitor: ""
    property var widgets: null
    property string wallpaper: ""
    property bool fluid: Design.fluid
    // How far the sheet's arrival or leaving has come (DesktopWidgets' appear part): 0 gone … 1 here.
    property real presence: 1
    signal dismissed()
    signal openSettings(string section)
    signal placed(string widget, var pose)
    signal showWidgets(bool on)
    signal showDock(bool on)
    signal switchFrontend(string target)
    readonly property var frontends: ({ "Switch to DMS": "dms", "Switch to Impasto": "impasto" })
    readonly property bool shown: widgets?.shown !== false
    readonly property string toggleLabel: shown ? "Hide widgets" : "Show widgets"
    // The dock is Fluid's alone (Z250), so only the Fluid menu offers it (Z254).
    property var dock: null
    readonly property bool dockShown: dock?.shown !== false
    readonly property string dockLabel: dockShown ? "Hide dock" : "Show dock"
    readonly property Item menu: menuLoader.item
    readonly property Item editor: editorLoader.item
    readonly property DesktopLook look: DesktopLook { fluid: root.fluid }
    focus: true

    // The rows and where they go (Theme is the palette, Z213; Settings keeps the tab last shown).
    function choose(label) {
        if (label === "Edit widgets") {
            mode = "edit";
            return;
        }
        if (label in root.frontends) {
            root.switchFrontend(root.frontends[label]);
            root.dismissed();
            return;
        }
        if (label === root.toggleLabel) {
            root.showWidgets(!root.shown);
            root.dismissed();
            return;
        }
        if (label === root.dockLabel) {
            root.showDock(!root.dockShown);
            root.dismissed();
            return;
        }
        // Ask first: dismissing unloads this sheet, and with it the connection that carries the request.
        root.openSettings(label === "Wallpaper" ? "wallpaper" : label === "Theme" ? "palette" : "current");
        root.dismissed();
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.mode === "menu"
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: root.dismissed()
    }
    MenuOpen {
        id: menuOpen
        presence: root.presence
        origin: Qt.point(root.at.x - menuLoader.x, root.at.y - menuLoader.y)
    }
    Loader {
        id: menuLoader
        active: root.mode === "menu"
        x: Math.max(0, Math.min(root.at.x, root.width - width))
        y: Math.max(0, Math.min(root.at.y, root.height - height))
        // It grows from the pointer as it fades in, and shrinks back into it as it leaves (P3.4), also when it
        // was moved left or up to stay on screen.
        opacity: menuOpen.value
        transform: menuOpen.grow
        focus: active
        onLoaded: item.forceActiveFocus()
        sourceComponent: DesktopMenu {
            objectName: "desktopMenu"
            fluid: root.fluid
            fontFamily: root.look.sans
            unfold: root.presence
            labels: ["Edit widgets", "Wallpaper", "Theme", "Settings", root.toggleLabel].concat(root.fluid ? [root.dockLabel] : [],
                                                                                                    ["Switch to DMS", "Switch to Impasto"])
            onDismissed: root.dismissed()
            onChosen: label => root.choose(label)
        }
    }
    Loader {
        id: editorLoader
        anchors.fill: parent
        opacity: root.presence
        active: root.mode === "edit"
        focus: active
        onLoaded: item.forceActiveFocus()
        sourceComponent: DesktopEditor {
            fluid: root.fluid
            monitor: root.monitor
            screenSize: Qt.size(root.width, root.height)
            widgets: root.widgets
            wallpaper: root.wallpaper
            onPlaced: (widget, pose) => root.placed(widget, pose)
            onShowWidgets: on => root.showWidgets(on)
            onClosed: root.dismissed()
        }
    }
}
