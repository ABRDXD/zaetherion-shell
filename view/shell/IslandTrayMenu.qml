// Menu stack adapted from Dux Shell's TrayMenuContent.qml (MIT).
// Copyright (c) 2025 Avenge Media LLC. See licenses/DUX-SHELL-MIT.
import QtQuick
import qs.view.cues
import qs.view.ui

FocusScope {
    id: root
    required property var entries
    signal closeRequested()
    signal choose(string id)

    // Inside the island (Z157) the island's own frame is the backing and its depth caps the menu.
    property bool framed: true
    property real maximumHeight: 340
    implicitWidth: 248
    implicitHeight: Math.min(maximumHeight, Math.max(Design.minHit, rows.contentHeight))
    clip: true
    readonly property var topMenu: topEntry()
    readonly property var model: topMenu?.children ?? entries

    property var entryStack: []
    // Z247: a submenu carries in from the side it opens to; going back, the parent comes in from the other side.
    Glide { id: depth; target: root.entryStack.length; pixels: root.width; fluid: Design.fluid; name: "tray.depth"; scope: root }
    function topEntry() {
        return entryStack.length ? entryStack[entryStack.length - 1] : null;
    }
    function showSubMenu(entry) {
        if (!entry?.children?.length) return;
        entryStack = entryStack.concat([entry]);
        rows.currentIndex = 0;
    }
    function goBack() {
        if (!entryStack.length) return;
        entryStack = entryStack.slice(0, -1);
        rows.currentIndex = 0;
    }
    function select(entry): void {
        if (!entry || entry.enabled === false) return;
        if (entry.children?.length) showSubMenu(entry);
        else {
            choose(entry.id);
            closeRequested();
        }
    }

    Keys.onEscapePressed: {
        if (entryStack.length > 0) root.goBack();
        else root.closeRequested();
    }
    Rectangle {
        visible: root.framed
        anchors.fill: parent
        color: Design.surface
        border.color: Design.line
        border.width: 1
    }
    ListView {
        id: rows
        width: parent.width
        height: parent.height
        x: (depth.target - depth.value) * root.width
        model: root.model
        focus: true
        clip: true
        currentIndex: 0
        // Through the row, so the keyboard's choice flashes as a click's does (P3.4).
        Keys.onReturnPressed: currentItem?.choose()
        Keys.onEnterPressed: currentItem?.choose()
        Keys.onRightPressed: root.showSubMenu(currentItem?.modelData)
        Keys.onLeftPressed: root.goBack()
        delegate: FMenuItem {
            required property var modelData
            width: ListView.view.width
            enabled: modelData.enabled !== false
            label: modelData.label
            detail: modelData.children?.length ? "›" : ""
            onChosen: root.select(modelData)
        }
        highlight: Rectangle { color: Design.hover }
    }
}
