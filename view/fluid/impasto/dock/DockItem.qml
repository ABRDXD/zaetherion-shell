// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D O C K   I T E M                                                      │
// │   one application on the dock · its icon, its dot and its drag           │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04 (Z250): Impasto's DockItem line by line on Fluid's tokens; the position comes
// from the shelf (Dock.qml, Shelf.js), so the name label uses the same arithmetic. Bottom edge only.

pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.view.cues
import qs.view.fluid
import qs.view.ui
import "Shelf.js" as Shelf

// Magnifying, the icon swells with its neighbours as the dock works out; otherwise hovering lifts it slightly and
// nothing else moves.
Item {
    id: root
    required property var modelData
    required property int index
    // The shelf this sits in, passed in rather than reached through parents.
    required property Item capsule

    readonly property var m: capsule.m
    readonly property string key: modelData.key
    readonly property bool running: modelData.running
    readonly property bool active: modelData.active
    // Only pinned apps can be reordered, and only among themselves.
    readonly property bool movable: modelData.pinned && capsule.pinnedCount > 1
    readonly property bool held: capsule.dragging === key
    readonly property bool hovered: hover.hovered

    // The menu draws outside the capsule and above the other icons, so the request goes up to the dock.
    signal menuRequested(string key)
    signal activated(var item)
    signal launchRequested(var item)

    objectName: "dock-" + key
    Accessible.role: Accessible.Button
    Accessible.name: modelData.name

    readonly property int slot: index + (capsule.hasLauncher ? 1 : 0)
    readonly property real along: capsule.alongOf(root.slot, Shelf.offsetOf(capsule.shape, capsule.shiftedOf(index)))

    width: m.icon
    height: m.icon
    z: held ? 2 : (hovered ? 1 : 0)

    // Dragging assigns x directly, which would break a plain binding, so the binding is separate and off while held.
    Binding {
        target: root
        property: "x"
        value: root.along
        when: !drag.active
        restoreMode: Binding.RestoreBindingOrValue
    }
    y: m.padding

    // The neighbours making room, and the held icon returning when the drop changes nothing.
    Tween on x {
        enabled: Motion.live(root) && (!drag.active && root.capsule.swell === 0)
        NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing }
    }

    // ── ICON ────────────────────────────────────────────────────────────────
    Item {
        id: slot
        width: root.m.icon
        height: root.m.icon
        scale: root.capsule.magnify ? root.capsule.scaleOf(root.slot) : (root.hovered || root.held ? root.m.lift : 1)
        transformOrigin: root.capsule.magnify ? Item.Bottom : Item.Center
        Tween on scale {
            enabled: Motion.live(root) && (!root.capsule.magnify)
            NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing }
        }

        // Hover highlight, kept inside the gap between icons.
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3 // scale: Impasto's highlight, 3 px past the icon, inside the 8 px gap
            radius: 12 // scale: Theme.radiusMedium
            color: Design.hover
            opacity: (root.hovered || root.held) && !root.capsule.magnify ? 1 : 0
            visible: opacity > 0
            Tween on opacity { scope: root; NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
        }

        // The entry's icon (already a path), else the icon theme's by the window's class, else the launcher mark.
        readonly property string iconSource: root.modelData.icon
            || (root.modelData.iconName ? Quickshell.iconPath(root.modelData.iconName, true) : "")
        Image {
            id: picture
            anchors.fill: parent
            anchors.margins: root.m.inset
            source: slot.iconSource
            sourceSize: Qt.size(root.m.icon * 2, root.m.icon * 2) // scale: twice the icon, for the swell
            fillMode: Image.PreserveAspectFit
            smooth: true
            asynchronous: true
            visible: slot.iconSource !== "" && status === Image.Ready
        }
        Text {
            anchors.centerIn: parent
            visible: !picture.visible
            text: "󰀻"
            font.family: FluidTokens.iconFamily
            font.pixelSize: Math.round((root.m.icon - 2 * root.m.inset) * 0.6) // scale: Impasto's mark, 60 % of the icon
            color: FluidTokens.widgetMuted
        }
    }

    // ── RUNNING INDICATOR ───────────────────────────────────────────────────
    //
    // A dot per window, up to three, so the count reads at a glance: Impasto's blue for the focused app, muted for one
    // running but not focused. Centred between the drawn icon and the rim on the screen-edge side.
    Row {
        id: dots
        readonly property int shown: Math.min(3, root.modelData.windows.length) // scale: at most three dots
        readonly property real room: root.m.padding + root.m.inset
        objectName: "dockDots-" + root.key
        spacing: root.m.dot - 1 // scale: Impasto's, one less than a dot
        x: (root.width - width) / 2
        y: root.height - root.m.inset + (room - height) / 2
        opacity: root.running ? 1 : 0
        visible: opacity > 0
        Tween on opacity { scope: root; NumberAnimation { duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
        Repeater {
            model: dots.shown
            Rectangle {
                width: root.m.dot
                height: root.m.dot
                radius: width / 2
                color: root.active ? FluidTokens.dockDot : FluidTokens.widgetMuted
                Tween on color { scope: root; ColorAnimation { duration: Motion.impastoFast } }
            }
        }
    }

    // ── INPUT ───────────────────────────────────────────────────────────────

    // The grown icon and half the gap either side answer the pointer, so swollen icons leave no dead space between
    // them; across the dock it reaches up by the growth.
    containmentMask: Item {
        readonly property real span: root.m.icon * slot.scale + root.m.gap
        readonly property real grown: root.m.icon * Math.max(0, slot.scale - 1)
        parent: root
        x: (root.width - span) / 2
        y: -root.m.padding - grown
        width: span
        height: root.m.thickness + grown
    }

    HoverHandler {
        id: hover
        cursorShape: root.held ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        // The next item can be entered before this one is left, so only clear the hover if it still points here.
        onHoveredChanged: {
            if (hover.hovered) root.capsule.hoveredIndex = root.index;
            else if (root.capsule.hoveredIndex === root.index) root.capsule.hoveredIndex = -1;
        }
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        // A drag takes the grab, so a press that moved never arrives as a tap.
        onSingleTapped: (point, button) => {
            if (button === Qt.RightButton) root.menuRequested(root.key);
            else if (button === Qt.MiddleButton) root.launchRequested(root.modelData);
            else root.activated(root.modelData);
        }
    }

    DragHandler {
        id: drag
        enabled: root.movable
        target: root
        // Along the dock only.
        yAxis.enabled: false
        xAxis.minimum: 0
        xAxis.maximum: Math.max(0, root.capsule.width - root.width)
        onActiveChanged: {
            if (drag.active) root.capsule.beginDrag(root.key, root.index);
            else root.capsule.endDrag();
        }
    }

    // Tracked live while dragging, so the others make room; the position rather than the handler's translation,
    // because the drop reads the position. Sent only on the drop.
    onXChanged: if (drag.active) capsule.dropAt = Shelf.slotAt(capsule.shape, x + m.icon / 2)
}
