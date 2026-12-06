// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D O C K                                                                │
// │   dock · pinned and running applications                                 │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04 (Z250): Impasto's Dock line by line on Fluid's tokens, its DockService's rules
// in Shelf.js. Pins are the core's (`dock` topic, dock.pin/unpin/move), windows and workspaces the host's
// WorkspacesDomain, apps its AppsDomain, launching the launcher's (`launcher.launch`, then the host). Bottom edge
// only. The window around it (DockWindow) cuts its input to `hit` and `sliver`; the preview draws it in a plain one.

pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.view.cues
import qs.view.fluid
import qs.view.ui
import "Shelf.js" as Shelf

// A capsule on the bottom edge with the pinned and open apps. As in Impasto it fills its screen and the capsule
// moves inside it, because resizing a layer surface every frame flickers.
Item {
    id: root
    required property var host
    property var core: null
    // The screen this dock is on: what is this screen's is the pointer, the menu, the peek, and going away under a
    // fullscreen window there. Every screen shows the same shelf.
    property string screenName: ""

    // Impasto's settings, at its defaults (SettingsService). Nothing sets them yet: Settings is Codex's (Z250).
    property int iconSize: 44 // scale: SettingsService.dockIconSize; every dock metric derives from it
    property bool magnify: true
    property bool hasLauncher: true
    property bool showsRunning: true
    property bool autohide: false
    property bool dodges: false     // autohide only over windows: out on an empty workspace
    // While the desktop is being arranged the dock takes no input, so a widget dragged across it keeps the pointer.
    property bool editing: false

    // The launcher button only asks; the shell opens the island's launcher.
    signal launcherRequested()
    // What the window takes the pointer over (DockWindow's mask).
    readonly property alias shelfItem: shelf
    readonly property alias hitArea: hit
    readonly property alias sliverArea: sliver

    readonly property var m: Shelf.metrics(iconSize)

    // ── PINNED ──────────────────────────────────────────────────────────────
    //
    // The core's, with a drop's new order held until the core answers, so the icon doesn't jump back for a frame.
    property var pending: null
    readonly property var pins: pending ?? core?.dockData?.pins ?? []

    readonly property var windows: host?.workspaces?.windows ?? []
    readonly property var spaces: host?.workspaces?.workspaces ?? []
    readonly property var items: Shelf.items(pins, host?.apps?.entries ?? [], windows, showsRunning)
    readonly property var shape: ({ m: m, count: items.length, pinnedCount: pins.length, hasLauncher: hasLauncher })
    readonly property var box: Shelf.box(shape, width, height)

    // Painted while it has something to show, and away under a fullscreen window on this screen.
    readonly property bool covered: Shelf.coveredOn(spaces, windows, screenName)
    readonly property bool shown: (items.length > 0 || hasLauncher) && !covered

    // ── AUTOHIDE ────────────────────────────────────────────────────────────
    //
    // One 0–1 progress drives both the capsule's position and the input, so the input never lags a frame behind.
    property bool peeked: false
    readonly property bool out: !autohide || peeked || (dodges && !Shelf.busyOn(spaces, windows, screenName))
        || shelf.dragging !== "" || menuItem !== null
    property real slide: out ? 0 : 1
    Tween on slide { scope: root; NumberAnimation { duration: Motion.impastoMorph; easing.type: Motion.impastoEasing } }
    readonly property real offsetY: slide * Shelf.retreat(shape)
    // The gap between the capsule and the edge, part of the input while hidden, so moving from the edge strip to
    // the capsule isn't leaving.
    readonly property real bridge: autohide ? m.margin : 0
    Timer {
        id: retract
        interval: 350 // scale: Impasto's, long enough to cross the gap
        onTriggered: root.peeked = false
    }
    // One handler over the dock, as in Impasto (hover reaches only the item under the pointer and its ancestors).
    // In DockWindow the mask keeps it to `hit` and `sliver`, so being hovered is being over the dock. The preview has
    // no mask: there the pointer is tested against the capsule at rest, grown by the most a swell can add, down to
    // the screen's edge (testing `hit` itself would loop: the swell and the slide move it).
    property bool masked: false
    HoverHandler { id: hover }
    readonly property point at: hover.point.position
    function within(x, y, w, h) { return hover.hovered && at.x >= x && at.x < x + w && at.y >= y && at.y < y + h; }
    readonly property real most: Math.ceil(m.icon * (m.magnify - 1))
    readonly property bool overHit: masked ? hover.hovered
        : within(box.x - most * m.reach, box.y - most, box.width + 2 * most * m.reach, height - box.y + most)
    readonly property bool pointerIn: masked ? hover.hovered : overHit || within(sliver.x, sliver.y, sliver.width, sliver.height)
    onPointerInChanged: {
        if (pointerIn) { retract.stop(); peeked = true; }
        else retract.restart();
    }

    // ── MAGNIFICATION ───────────────────────────────────────────────────────
    //
    // The icons near the pointer swell and push their neighbours apart, and the capsule grows to hold them. Off
    // while dragging, while a menu is open and while the desktop is being arranged.
    readonly property bool magnifying: magnify && overHit && shelf.dragging === "" && menuItem === null && !editing
    // Where the pointer is along the capsule at rest; kept when it leaves, so the icons settle back from there.
    property real pointer: 0
    Binding {
        target: root
        property: "pointer"
        value: root.at.x - root.box.x
        when: root.overHit
        restoreMode: Binding.RestoreNone
    }
    // 0 at rest, 1 magnifying, eased so entering and leaving are not a jump.
    property real swell: magnifying ? 1 : 0
    Tween on swell { scope: root; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
    readonly property var rest: Shelf.rest(shape)
    readonly property var gains: Shelf.gains(shape, rest, pointer, swell)
    readonly property var before: Shelf.before(shape, gains)
    readonly property real grown: before[before.length - 1]
    readonly property real backing: Shelf.backing(shape, rest, gains, pointer)
    // Magnifying, the input reaches up by the growth, so a swollen icon takes the pointer to its far edge.
    readonly property real reach: magnifying ? Math.ceil(m.icon * (m.magnify - 1)) : 0

    // ── MENU ────────────────────────────────────────────────────────────────
    //
    // Tracked by key, not by index: the items are rebuilt whenever a window opens or closes. The menu closes
    // itself when its item goes away.
    property string menuKey: ""
    readonly property int menuIndex: items.findIndex(item => item.key === menuKey)
    readonly property var menuItem: menuIndex >= 0 ? items[menuIndex] : null
    readonly property bool menuOpen: menuItem !== null
    function openMenu(key) { menuKey = menuKey === key ? "" : key; }
    function closeMenu() { menuKey = ""; }

    // ── ACTIONS ─────────────────────────────────────────────────────────────

    // Through the launcher's own call, so a Session's blocklist (Z102) holds and the launch counts for its ranking.
    function launch(item) {
        if (!item?.known) return;
        const start = reply => { root.host.apps.launch(reply.id, reply.terminal ?? ""); Feedback.play("ui.click"); };
        if (!root.core) return start({ id: item.id });
        root.core.request("launcher.launch", { id: item.id }, (ok, reply) => ok ? start(reply) : Feedback.play("ui.error"));
    }
    // Its workspace first: the host's focus only raises a window on the workspace shown.
    function bring(window) {
        root.host.workspaces.switchTo(window.workspaceId);
        root.host.workspaces.focusWindow(window.id);
    }
    function activate(item) {
        const step = Shelf.activate(item);
        if (step.action === "launch") launch(item);
        else if (step.action === "focus") bring(step.window);
    }
    function act(item, action) {
        if (action === "launch") launch(item);
        else if (action === "pin") root.core?.request(item.pinned ? "dock.unpin" : "dock.pin", { id: item.id }, () => {});
        else if (action === "close") for (const window of item.windows) root.host.workspaces.closeWindow(window.id);
    }
    // A drop: the new order now, the core's when it answers (an event comes first, then the reply).
    function drop(from, to) {
        if (from === to || from < 0 || to < 0 || from >= pins.length) return;
        const id = pins[from];
        const next = pins.filter(pin => pin !== id);
        next.splice(to, 0, id);
        pending = next;
        if (!core) return;
        core.request("dock.move", { id: id, to: to }, () => { root.pending = null; });
    }

    // ── INPUT ───────────────────────────────────────────────────────────────
    //
    // What the window takes the pointer over: the capsule, reaching down to the edge while hidden and up by the
    // growth while magnifying; the whole screen while a menu is open, so a click anywhere closes it; nothing while
    // the desktop is being arranged.
    Item {
        id: hit
        objectName: "dockHit"
        readonly property bool taking: root.shown && !root.editing
        x: root.menuOpen ? 0 : shelf.x
        y: root.menuOpen ? 0 : shelf.y - root.reach
        width: !taking ? 0 : (root.menuOpen ? root.width : shelf.width)
        height: !taking ? 0 : (root.menuOpen ? root.height : shelf.height + root.bridge + root.reach)
    }
    // The edge strip a hidden dock still listens on.
    Item {
        id: sliver
        objectName: "dockSliver"
        readonly property bool listening: root.shown && root.autohide && !root.menuOpen && !root.editing
        y: root.height - root.m.reveal
        width: listening ? root.width : 0
        height: listening ? root.m.reveal : 0
    }

    // Closes an open menu on any click outside it. A MouseArea, because the click must be consumed.
    MouseArea {
        anchors.fill: parent
        enabled: root.menuOpen
        acceptedButtons: Qt.AllButtons
        onPressed: root.closeMenu()
    }

    // ── CAPSULE ─────────────────────────────────────────────────────────────

    // Not `id: capsule`: the items' `capsule` property would shadow it.
    Item {
        id: shelf
        objectName: "dockShelf"
        visible: root.shown

        // What the items read.
        readonly property var m: root.m
        readonly property var shape: root.shape
        readonly property bool magnify: root.magnify
        readonly property bool hasLauncher: root.hasLauncher
        readonly property int pinnedCount: root.pins.length
        readonly property real swell: root.swell
        // The hovered icon's index, set by the items; the name label is drawn outside the capsule, above them.
        property int hoveredIndex: -1

        // Where a slot resting at `rest` along the capsule is drawn, and the scale it is drawn at.
        function alongOf(slot, rest) {
            return rest + (root.before[slot] ?? 0) + Shelf.sizeOf(root.shape, slot) * (root.gains[slot] ?? 0) / 2;
        }
        function scaleOf(slot) { return 1 + (root.gains[slot] ?? 0); }

        // ── DRAG ────────────────────────────────────────────────────────
        property string dragging: ""
        property int dragFrom: -1
        property int dropAt: -1
        function shiftedOf(index) { return dragging === "" ? index : Shelf.shifted(index, dragFrom, dropAt); }
        function beginDrag(key, index) { dragging = key; dragFrom = index; dropAt = index; root.closeMenu(); }
        function endDrag() {
            if (dragging !== "") root.drop(dragFrom, dropAt);
            dragging = ""; dragFrom = -1; dropAt = -1;
        }

        x: root.box.x - root.backing
        y: root.box.y + root.offsetY
        width: root.box.width + root.grown
        height: root.box.height

        // The length follows apps opening and closing; magnifying, it follows the pointer.
        Tween on width {
            enabled: Motion.live(root) && (root.swell === 0)
            NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing }
        }

        // The island's black at full opacity with a 1 px rim (Impasto's classic ground, its default).
        Rectangle {
            anchors.fill: parent
            radius: root.m.radius
            color: Design.islandFill
            border.color: Design.line
            border.width: 1
        }

        // ── LAUNCHER BUTTON ─────────────────────────────────────────────
        //
        // Not a DockItem: no windows, dot, pinning or drag.
        Item {
            id: launcher
            objectName: "dockLauncher"
            Accessible.role: Accessible.Button
            Accessible.name: "Applications"
            visible: root.hasLauncher
            width: root.m.launcher
            height: root.m.icon
            x: shelf.alongOf(0, root.m.padding)
            y: root.m.padding
            readonly property bool hovered: launcherHover.hovered
            scale: root.magnify ? shelf.scaleOf(0) : (hovered ? root.m.lift : 1)
            transformOrigin: root.magnify ? Item.Bottom : Item.Center
            Tween on scale {
                enabled: Motion.live(root) && (!root.magnify)
                NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing }
            }
            // The grown button and half the gap either side answer the pointer.
            containmentMask: Item {
                readonly property real span: root.m.launcher * launcher.scale + root.m.gap
                parent: launcher
                x: (launcher.width - span) / 2
                y: -root.m.padding
                width: span
                height: root.m.thickness
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: -3 // scale: Impasto's highlight, 3 px past the button
                radius: 12 // scale: Theme.radiusMedium
                color: Design.hover
                opacity: launcher.hovered && !root.magnify ? 1 : 0
                visible: opacity > 0
                Tween on opacity { scope: root; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
            }
            // Nudged toward the divider by half of what the room before it loses, to the padding being narrower than
            // the gap and to the rim, so the room either side looks even.
            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: (root.m.gap - root.m.padding + 1) / 2 // scale: Impasto's nudge, the 1 px rim
                text: "󰀻"
                font.family: FluidTokens.iconFamily
                font.pixelSize: Math.round((root.m.icon - 2 * root.m.inset) * 0.58) // scale: Impasto's launcher mark
                color: FluidTokens.widgetText
            }
            HoverHandler {
                id: launcherHover
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: {
                    if (launcherHover.hovered) shelf.hoveredIndex = -2; // scale: Impasto's launcherIndex, not in the items
                    else if (shelf.hoveredIndex === -2) shelf.hoveredIndex = -1; // scale: launcherIndex
                }
            }
            TapHandler {
                onSingleTapped: { root.closeMenu(); root.launcherRequested(); }
            }
        }

        Repeater {
            model: ScriptModel { values: root.items; objectProp: "key" }
            DockItem {
                capsule: shelf
                onMenuRequested: key => root.openMenu(key)
                onActivated: item => { root.closeMenu(); root.activate(item); }
                onLaunchRequested: item => { root.closeMenu(); root.launch(item); }
            }
        }

        // The divider after the launcher button.
        Rectangle {
            visible: root.hasLauncher && root.items.length > 0
            color: Design.line
            width: 1
            height: Math.round(root.m.icon * 0.5) // scale: Impasto's, half an icon
            x: root.m.padding + root.m.launcher + root.m.gap + (root.before[1] ?? 0)
            y: (shelf.height - height) / 2
        }
        // The divider between pinned and other apps, only when both are there.
        Rectangle {
            objectName: "dockDivider"
            visible: Shelf.divides(root.shape)
            color: Design.line
            width: 1
            height: Math.round(root.m.icon * 0.5) // scale: Impasto's, half an icon
            x: Shelf.offsetOf(root.shape, root.pins.length - 1) + root.m.icon + root.m.gap
                + (root.before[root.pins.length + (root.hasLauncher ? 1 : 0)] ?? 0)
            y: (shelf.height - height) / 2
        }
    }

    // ── LABEL ───────────────────────────────────────────────────────────────
    //
    // The hovered icon's name above the capsule, placed with the icon's arithmetic and kept on the screen.
    Item {
        id: label
        objectName: "dockLabel"
        // The index the label draws, updated only for a new target: during the fade-out it keeps the last name, as
        // an empty one would collapse the plate and slide it to the left edge.
        property int shownIndex: -1
        Connections {
            target: shelf
            function onHoveredIndexChanged() { if (shelf.hoveredIndex !== -1) label.shownIndex = shelf.hoveredIndex; }
        }
        readonly property bool onLauncher: shownIndex === -2 // scale: Impasto's launcherIndex
        readonly property var item: shownIndex >= 0 && shownIndex < root.items.length ? root.items[shownIndex] : null
        readonly property string text: onLauncher ? "Applications" : (item ? item.name : "")
        readonly property int slot: onLauncher ? 0 : shownIndex + (root.hasLauncher ? 1 : 0)
        readonly property real centre: onLauncher
            ? shelf.alongOf(0, root.m.padding) + root.m.launcher / 2
            : (shownIndex < 0 ? 0 : shelf.alongOf(slot, Shelf.offsetOf(root.shape, shelf.shiftedOf(shownIndex))) + root.m.icon / 2)
        // Clear of the icon however far it has grown out of the capsule.
        readonly property real clear: root.m.gap + root.m.icon * (root.gains[slot] ?? 0)

        width: plate.width
        height: plate.height
        x: Math.max(root.m.margin, Math.min(root.width - width - root.m.margin, shelf.x + centre - width / 2))
        y: shelf.y - height - clear
        // Hidden while dragging or while a menu is open. Visibility follows the live hover; only the text is held.
        opacity: shelf.hoveredIndex !== -1 && text !== "" && root.out && shelf.dragging === "" && !root.menuOpen ? 1 : 0
        visible: opacity > 0 && root.shown
        Tween on opacity { scope: root; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }

        Rectangle {
            id: plate
            width: name.implicitWidth + 20 // scale: Impasto's plate, 10 px either side
            height: name.implicitHeight + 12 // scale: Impasto's plate, 6 px above and below
            radius: 12 // scale: Theme.radiusMedium
            color: Design.islandFill
            border.color: Design.line
            border.width: 1
            Text {
                id: name
                anchors.centerIn: parent
                text: label.text
                textFormat: Text.PlainText
                font.family: FluidTokens.sans
                font.pixelSize: FluidTokens.widgetCaption
                font.weight: Font.DemiBold
                color: FluidTokens.widgetText
            }
        }
    }

    // ── MENU ────────────────────────────────────────────────────────────────
    //
    // Loaded on open and placed like the label: above the capsule, over its icon, kept on the screen. Its height is
    // why the surface covers the screen.
    Loader {
        id: menu
        readonly property real centre: root.menuIndex < 0 ? 0 : Shelf.offsetOf(root.shape, shelf.shiftedOf(root.menuIndex)) + root.m.icon / 2
        active: root.menuOpen && root.shown
        x: Math.max(root.m.margin, Math.min(root.width - width - root.m.margin, shelf.x + centre - width / 2))
        y: shelf.y - height - root.m.gap
        sourceComponent: DockMenu {
            item: root.menuItem
            m: root.m
            onWindowChosen: window => { root.closeMenu(); root.bring(window); }
            onActionChosen: action => { const item = root.menuItem; root.closeMenu(); root.act(item, action); }
        }
    }
}
