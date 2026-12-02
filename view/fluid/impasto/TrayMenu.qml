// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   T R A Y   M E N U   P A N E L                                          │
// │   a tray item's menu · drawn by the shell                                │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: TrayDomain's menu snapshot ({ id, label, enabled, checked, children }) in place
// of QsMenuEntry, so the submenu stack is kept here and an entry is run by id (`chosen`, which the island window
// sends to triggerMenuItem). The snapshot has no separators and no icon, so neither is drawn.
// Sizes: TrayService's, in Detail.js (`menu`), since the island takes its size before the panel exists.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

// The item's name, then its entries. An entry with children replaces the list with them, and the header's chevron
// steps back out. Up and Down move, Enter or Right opens, Left goes back; a checked entry carries a check.
FocusScope {
    id: root
    property var entries: []
    property string title: ""
    signal closed()
    signal chosen(string entryId)
    // The submenus entered, outermost first (upstream: two deep at most).
    property var stack: []
    readonly property var shown: stack.length ? stack[stack.length - 1].children ?? [] : entries
    property int current: -1
    onShownChanged: current = -1
    focus: true
    Component.onCompleted: root.forceActiveFocus()

    readonly property int rowHeight: Detail.menuRow
    readonly property int rowSpacing: Detail.menuRowGap
    readonly property int headerHeight: Detail.menuHeader

    function usable(index: int): bool { return !!shown[index] && shown[index].enabled !== false; }
    function move(delta: int): void {
        const count = shown.length;
        for (let step = 1; step <= count; step++) {
            const index = ((current < 0 ? (delta > 0 ? -1 : 0) : current) + delta * step + count) % count;
            if (usable(index)) { current = index; list.positionViewAtIndex(index, ListView.Contain); return; }
        }
    }
    function enter(entry: var): void { if (entry?.children?.length && stack.length < 2) stack = stack.concat([entry]); }
    function back(): void { stack = stack.slice(0, -1); }
    function run(entry: var): void {
        if (!entry || entry.enabled === false) return;
        if (entry.children?.length) { enter(entry); return; }
        chosen(entry.id);
    }
    Keys.onUpPressed: move(-1)
    Keys.onDownPressed: move(1)
    Keys.onReturnPressed: run(shown[current])
    Keys.onEnterPressed: run(shown[current])
    Keys.onRightPressed: enter(shown[current])
    Keys.onLeftPressed: back()
    Keys.onEscapePressed: closed()

    // ── HEADER ──
    Item {
        id: header
        width: parent.width
        height: root.headerHeight
        Row {
            anchors.verticalCenter: parent.verticalCenter
            x: 10; spacing: 10 // scale: upstream header inset and gap
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.stack.length > 0
                text: "󰅁"
                font.family: FluidTokens.iconFamily; font.pixelSize: 14 // scale: upstream fontSizeRegular
                color: backArea.containsMouse ? FluidTokens.widgetText : FluidTokens.widgetMuted
            }
            Text {
                objectName: "trayMenuTitle"
                anchors.verticalCenter: parent.verticalCenter
                width: header.width - 80 // scale: upstream header text room
                elide: Text.ElideRight
                text: root.stack.length ? root.stack[root.stack.length - 1].label : root.title
                font.family: FluidTokens.sans; font.pixelSize: 14; font.weight: Font.DemiBold // scale: upstream fontSizeRegular
                color: FluidTokens.widgetText
            }
        }
        MouseArea {
            id: backArea
            anchors.fill: parent
            enabled: root.stack.length > 0
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.back()
        }
    }
    Rectangle {
        id: rule
        anchors.top: header.bottom; anchors.topMargin: root.rowSpacing
        width: parent.width; height: 1
        color: Design.line
    }

    // ── ENTRIES ──
    ListView {
        id: list
        anchors.top: rule.bottom; anchors.topMargin: root.rowSpacing
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        spacing: root.rowSpacing
        boundsBehavior: Flickable.StopAtBounds
        model: root.shown
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool lit: index === root.current
            objectName: "trayEntry-" + modelData.id
            width: ListView.view.width
            height: root.rowHeight
            Rectangle {
                id: tint
                anchors.fill: parent
                radius: 8 // scale: upstream radiusSmall
                color: Design.hover
                opacity: row.lit ? 1 : 0
                Tween on opacity { scope: tint; NumberAnimation { duration: Motion.impastoFast } }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                x: 10; width: parent.width - 44 // scale: upstream row inset and the mark's room
                elide: Text.ElideRight
                // As sent: a mnemonic underscore and one in a network's name arrive alike, and a name is worse to lose.
                text: row.modelData.label
                font.family: FluidTokens.sans; font.pixelSize: 14 // scale: upstream fontSizeRegular
                color: row.modelData.enabled !== false ? FluidTokens.widgetText : FluidTokens.widgetMuted
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right; anchors.rightMargin: 10 // scale: upstream row inset
                visible: !!row.modelData.children?.length || row.modelData.checked === true
                text: row.modelData.children?.length ? "󰅂" : "󰄬"
                font.family: FluidTokens.iconFamily; font.pixelSize: 14 // scale: upstream mark
                color: row.modelData.children?.length ? FluidTokens.widgetMuted : Design.readable(Design.accent, Design.islandFill)
            }
            Accessible.role: Accessible.MenuItem
            Accessible.name: modelData.label
            Accessible.onPressAction: root.run(modelData)
            MouseArea {
                anchors.fill: parent
                enabled: root.usable(row.index)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: root.current = row.index
                onClicked: root.run(row.modelData)
            }
        }
    }
}
