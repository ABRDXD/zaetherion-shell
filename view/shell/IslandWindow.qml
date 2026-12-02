import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.view.contract
import qs.core.client
import qs.view.ui
import qs.view.fluid
import qs.view.fluid.impasto as Impasto

Scope {
    id: root
    required property HostAdapter host
    readonly property WorkspacesDomain workspaces: host.workspaces
    property string motionLevel: "all"
    property bool systemVoice: true
    signal openPanel(string room)
    signal openSettings(string section)
    signal togglePanel(string room)
    property bool docked: false
    readonly property var companionWindow: layer.active ? layer.item : null
    readonly property var islandRect: companionWindow?.islandRect ?? null
    // Z161: the critical event FART shows while it covers the island.
    readonly property var coveredEvent: companionWindow?.coveredEvent ?? null
    function dismissCovered(id: string): void { companionWindow?.dismissCovered(id); }
    // Z174: the OSD that FART's header shows while it covers the island.
    readonly property var headerOsd: companionWindow?.headerOsd ?? null
    signal ignite()
    signal notificationAction(string id, string action, string reply)
    property var workspaceIds: []
    property bool overdriveActive: false
    property CoreClient core: null
    property var startupNotice: null
    // Another surface (the docked panel) holds Exclusive keyboard focus and must let go first.
    property bool keyboardPeer: false
    signal openLog(string url)
    function focusIsland(): void { companionWindow?.focusIsland(); }
    function openTray(itemId: string): void { companionWindow?.openTray(itemId); }
    function openSession(): void { companionWindow?.openSession(); }
    function toggleSession(): void { companionWindow?.toggleSession(); }
    function toggleLauncher(): void { companionWindow?.toggleLauncher(); }
    // Quick paste (S3, Super+V).
    function toggleClips(): void { companionWindow?.toggleClips(); }
    signal clipRoom(string query)
    // What shows at rest (Z201) and quick paste's settings (Z184), from the core.
    property var restItems: ({})
    property var clipSettings: ({})
    required property ShellScreen output
    required property bool bottomEdge
    required property int edgeGap

    readonly property bool fullscreen: {
        if (!output || !workspaces.available) return false;
        const monitor = output.name;
        const active = workspaces.workspaces.filter(space => space.monitor === monitor && space.active);
        return workspaces.windows.some(window => window.fullscreen && window.monitor === monitor
            && active.some(space => space.id === window.workspaceId));
    }

    LazyLoader {
        id: layer
        active: root.output !== null && !root.fullscreen

        PanelWindow {
            id: panel
            property string trayItem: ""
            // Z38: playing media holds idle. The island is the one surface always shown, so it holds the inhibitor
            // (a fullscreen window hides the island, and a fullscreen player holds its own).
            IdleInhibitor {
                window: panel
                enabled: root.host.media.active?.playing === true
            }
            readonly property int draftLength: frame.draftLength
            readonly property var coveredEvent: frame.coveredEvent
            readonly property var headerOsd: frame.headerOsd
            function dismissCovered(id: string): void { frame.dismissCovered(id); }
            readonly property string keyboardRequest: frame.keyboardRequest
            readonly property bool wantsKeyboard: frame.wantsKeyboard
            // The island being drawn: Impasto's body while it shows (always at the top edge), else the old frame.
            readonly property Item drawn: impastoShown ? impasto.item.body : frame
            readonly property var islandRect: ({
                x: ((root.output?.width ?? drawn.width) - drawn.width) / 2,
                y: root.bottomEdge ? (root.output?.height ?? drawn.height) - root.edgeGap - drawn.height : root.edgeGap,
                width: drawn.width, height: drawn.height, edge: root.bottomEdge ? "bottom" : "top"
            })
            function focusIsland(): void { frame.enterKeyboard(); }
            function openSession(): void { frame.openSession(); }
            function toggleSession(): void { frame.toggleSession(); }
            function toggleLauncher(): void { frame.toggleLauncher(); }
            // Fluid's quick paste is Impasto's launcher in its clipboard mode.
            function toggleClips(): void { if (impasto.active) impasto.item.toggleClipboard(); else frame.toggleClips(); }
            function openTray(itemId: string): void {
                trayItem = itemId;
                root.host.tray.menu(itemId);
            }
            screen: root.output
            anchors.top: !root.bottomEdge
            anchors.bottom: root.bottomEdge
            // The surface never resizes: a layer surface resized every frame of a morph shows stretched frames (the
            // click-to-panel jitter). It spans the output and the deepest face; the island morphs inside it, the
            // mask keeps input to the island, and the transparent gap is inside it (a layer-shell margin would add
            // to the reserved zone).
            // Quick paste (S3) is shallower than the launcher at any row count, so it fits without a resize too.
            readonly property int deepest: impasto.active ? Math.max(frame.deepest, impasto.item.deepest) : frame.deepest
            implicitWidth: root.output?.width ?? frame.width
            implicitHeight: deepest + root.edgeGap
            // Fluid's band (Impasto's bar height) reserves the same edge whichever island is drawing, so windows
            // don't jump when a notice hands over to the old island.
            exclusiveZone: impasto.active ? FluidTokens.barHeight : frame.restHeight
            color: "transparent"
            WlrLayershell.namespace: "zaetherion-island"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: frame.keyboardRequest === "exclusive" ? WlrKeyboardFocus.Exclusive
                : frame.keyboardRequest === "ondemand" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            // The arranging tray hangs under Impasto's island and takes the pointer too.
            mask: Region { item: panel.drawn; Region { item: panel.impastoShown ? impasto.item.tray : null } }

            // Z246 hybrid (owner, 1 Dec): in Fluid at the top edge the Impasto island draws rest, glance and
            // launcher; the old island stays underneath and owns the queue, keyboard and grab. Anything else it
            // shows hands the window back to it until ported: quick paste, the other events, and a
            // notification with a reply field (Impasto has none). Notifications and OSDs are Impasto's (1 Dec),
            // and the log-out card and tray menus (2 Dec).
            readonly property var impastoIsland: impasto.item
            function impastoDraws(event: var): bool {
                return event?.kind === "osd" || (event?.kind === "notification" || event?.kind === "critical") && !event.data?.reply;
            }
            readonly property var impastoEvent: impastoDraws(frame.expansion) ? frame.expansion : null
            readonly property bool sessionOpen: frame.expansion?.kind === "session"
            readonly property bool menuOpen: frame.expansion?.kind === "tray"
            readonly property bool impastoShown: impasto.active && (!frame.expansion || frame.launcherOpen || frame.controlsOpen || sessionOpen || menuOpen || impastoEvent !== null)
            Loader {
                id: impasto
                active: Design.fluid && !root.bottomEdge
                y: root.edgeGap
                width: panel.width
                visible: panel.impastoShown
                sourceComponent: Impasto.Island { host: root.host; core: root.core }
                // From here, not inside the component: `panel` doesn't resolve in the loaded island's context.
                Binding { target: impasto.item; property: "event"; value: panel.impastoEvent; when: impasto.item !== null }
                Binding { target: impasto.item; property: "sessionOpen"; value: panel.sessionOpen; when: impasto.item !== null }
                Binding { target: impasto.item; property: "menuItem"; value: panel.menuOpen ? panel.trayItem : ""; when: impasto.item !== null }
                // A notification's countdown pauses while the pointer is on it (Z175).
                Binding {
                    target: frame; property: "noticeHovered"
                    value: impasto.item?.noticeHovered ?? false
                    when: panel.impastoShown && panel.impastoEvent !== null
                }
                // The launcher opens and closes in step with the old island's queue entry, both ways.
                Connections {
                    target: impasto.item
                    // As the old notice card: the action goes to the sender, the island lets it go (the Inbox keeps it).
                    function onAct(id, action) {
                        root.notificationAction(id, action, "");
                        if (panel.impastoEvent) frame.dismissCovered(panel.impastoEvent.id);
                    }
                    function onDismissNotice() { frame.dismissNotice(); }
                    function onSettingsRequested(section) { root.openSettings(section); }
                    function onSessionChosen(action) { frame.runSession(action); }
                    function onSessionClosed() { frame.closeSession(); }
                    // As the old tray menu: the entry runs and the menu closes.
                    function onTrayMenuRequested(id) { panel.openTray(id); }
                    function onMenuChosen(entryId) { root.host.tray.triggerMenuItem(panel.trayItem, entryId); panel.trayItem = ""; }
                    function onMenuClosed() { panel.trayItem = ""; }
                    function onControlsOpenChanged() {
                        if (impasto.item.controlsOpen === frame.controlsOpen) return;
                        if (impasto.item.controlsOpen) frame.openControls(); else frame.closeControls();
                    }
                    function onOpenedChanged() {
                        if (impasto.item.opened === frame.launcherOpen) return;
                        if (impasto.item.opened) frame.openLauncher(); else frame.closeLauncher();
                    }
                }
                Connections {
                    target: frame
                    function onLauncherOpenChanged() { if (impasto.item) impasto.item.opened = frame.launcherOpen; }
                    function onControlsOpenChanged() { if (impasto.item) impasto.item.controlsOpen = frame.controlsOpen; }
                }
            }

            IslandSurface {
                id: frame
                visible: !panel.impastoShown
                host: root.host
                maximumWidth: root.output?.width ?? 420
                motionLevel: root.motionLevel
                systemVoice: root.systemVoice
                x: Math.round((panel.width - width) / 2)
                y: root.bottomEdge ? panel.height - root.edgeGap - height : root.edgeGap
                bottomEdge: root.bottomEdge
                notch: root.edgeGap === 0
                onOpenPanel: room => root.openPanel(room)
                onOpenSettings: section => root.openSettings(section)
                onTogglePanel: room => root.togglePanel(room)
                docked: root.docked
                workspaceIds: root.workspaceIds
                overdriveActive: root.overdriveActive
                core: root.core
                startupNotice: root.startupNotice
                keyboardPeer: root.keyboardPeer
                onOpenLog: url => root.openLog(url)
                trayItem: panel.trayItem
                restItems: root.restItems
                clipSettings: root.clipSettings
                onClipRoom: query => root.clipRoom(query)
                onOpenTray: itemId => panel.openTray(itemId)
                onCloseTray: panel.trayItem = ""
                onChooseTray: entryId => root.host.tray.triggerMenuItem(panel.trayItem, entryId)
                // An event that pre-empts the menu closes it.
                onExpansionChanged: if (expansion && expansion.kind !== "tray") panel.trayItem = ""
                onIgnite: root.ignite()
                onNotificationAction: (id, action, reply) => root.notificationAction(id, action, reply)
            }

            HostLease {
                domain: root.host.tray
                feature: "menus"
                active: panel.trayItem !== ""
            }
            // A click outside closes the tray menu, as the popup's grab did. Hyprland clears a grab while keyboard
            // focus is still moving, so it starts once the island holds the keyboard (as Overlay's does).
            // The same holds for the session card (Z158).
            property bool grabArmed: false
            readonly property bool heldFace: frame.heldFace
            onHeldFaceChanged: if (!heldFace) grabArmed = false
            Timer {
                running: panel.heldFace && frame.windowActive && !panel.grabArmed
                interval: 100
                onTriggered: panel.grabArmed = true
            }
            HyprlandFocusGrab {
                // The launcher opens from a key, with no click to focus the island: Hyprland does not hand the
                // keyboard to a mapped layer that turns Exclusive, so the grab takes it at once (Z117).
                active: panel.heldFace && (panel.grabArmed || frame.launcherOpen)
                windows: [panel]
                onCleared: {
                    if (!panel.grabArmed) return;
                    panel.trayItem = "";
                    frame.closeSession();
                    frame.closeLauncher();
                    frame.closeControls();
                }
            }
        }
    }
}
