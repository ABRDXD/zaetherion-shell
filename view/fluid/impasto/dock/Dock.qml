// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D O C K                                                                │
// │   dock · pinned and running applications                                 │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-03: bottom shelf of host apps and windows.
// The fixture supplies the surface. Window actions switch to the owning workspace.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.fluid
import qs.view.ui

Item {
    id: root
    required property var host
    // shortcut: pins are fixed; Claude A adds core storage later
    readonly property var pins: ["firefox", "org.gnome.Nautilus", "kitty"]
    property string menuKey: ""
    readonly property var menuEntry: entries.find(entry => entry.key === menuKey)
    function key(id) { return String(id ?? "").replace(/\.desktop$/i, "").toLowerCase() }
    readonly property var entries: {
        const apps = new Map()
        for (const app of host.apps.entries ?? [])
            apps.set(key(app.id), app)
        const grouped = new Map()
        function add(k) {
            const app = apps.get(k)
            const entry = { key: k, app: app, name: app?.name || k, windows: [] }
            grouped.set(k, entry)
            return entry
        }
        for (const pin of pins) {
            const k = key(pin)
            if (apps.has(k)) add(k)
        }
        for (const win of host.workspaces.windows ?? []) {
            const k = key(win.appId) || String(win.id)
            const entry = grouped.get(k) ?? add(k)
            entry.windows.push(win)
            if (!entry.app) entry.name = win.appId || win.title
        }
        return Array.from(grouped.values())
    }
    function launch(entry) {
        if (entry.app) host.apps.launch(entry.app.id, "")
    }
    function activate(entry) {
        const win = entry.windows.find(w => w.focused) ?? entry.windows[0] // scale: first window when none has focus
        if (win) host.workspaces.switchTo(win.workspaceId)
        else launch(entry)
    }
    function closeMenu() {
        const button = items.itemAt(entries.indexOf(menuEntry))
        menuKey = ""
        button?.forceActiveFocus()
    }
    onMenuEntryChanged: if (!menuEntry) menuKey = ""

    MouseArea { anchors.fill: parent; visible: !!root.menuEntry; onClicked: root.closeMenu() }
    Rectangle {
        id: shelf
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: FluidTokens.street
        readonly property int inset: 6 // scale: Impasto dockPadding
        width: row.width + inset * 2; height: row.height + inset * 2 // scale: pad both edges
        radius: FluidTokens.cardRadius
        color: Design.islandFill
        border.color: Design.line
        visible: root.entries.length > 0 // scale: empty shelves have no capsule
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 8 // scale: Impasto capsuleSpacing
            Repeater {
                id: items
                model: root.entries
                DockItem {
                    required property var modelData
                    entry: modelData
                    menuOpen: !!root.menuEntry
                    onActivated: root.activate(entry)
                    onLaunchRequested: root.launch(entry)
                    onMenuRequested: root.menuKey = root.menuKey === entry.key ? "" : entry.key
                }
            }
        }
    }
    Loader {
        id: menu
        active: !!root.menuEntry
        anchors.bottom: shelf.top
        anchors.bottomMargin: FluidTokens.controlRadius
        readonly property var button: items.itemAt(root.entries.indexOf(root.menuEntry))
        x: Math.max(0, Math.min(root.width - width, shelf.x + shelf.inset + (button?.x ?? 0) + ((button?.width ?? 0) - width) / 2)) // scale: centre above the icon, within the screen
        sourceComponent: DockMenu {
            entry: root.menuEntry
            onDismissed: root.closeMenu()
            onWindowChosen: workspace => { root.host.workspaces.switchTo(workspace); root.closeMenu() }
            onLaunchRequested: { root.launch(root.menuEntry); root.closeMenu() }
        }
    }
}
