// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   T O G G L E S   B L O C K
// │   quick tiles in a grid
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: the six tiles on the host's domains; one page (bar/island/controls/TogglesBlock.qml).
// The block's chosen tiles (Board.tilesOf, picked in BlockInspector) in order, as many as its cells hold.

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.contract
import "Connectivity.js" as Connectivity
import "Board.js" as Board

// shortcut: one page, so chosen tiles past the block's cells don't show; add paging if more toggles arrive.
Item {
    id: root
    required property HostAdapter host
    property int cols: 2
    property int rows: 3
    // Keys, in order (the board binds the block's own).
    property var chosen: Board.TILES.map(item => item.key)
    signal pageRequested(string page)
    readonly property int gutter: 12 // scale: upstream centreGutter
    readonly property var network: host.network
    readonly property var bluetooth: host.bluetooth
    readonly property var power: host.power
    readonly property var input: host.audio.input
    readonly property var connected: Connectivity.connected(bluetooth)
    readonly property bool airborne: !network.wifiEnabled && !bluetooth.enabled
    readonly property bool powerShifted: power.profile !== "" && power.profile !== "balanced"
    readonly property var tiles: [
        { key: "wifi", active: network.wifiEnabled, available: network.available,
          icon: Connectivity.wifiGlyph(network),
          detail: network.wired?.connected ? qsTr("Wired") : !network.wifiEnabled ? qsTr("Off")
                : network.connected ? network.name : qsTr("Not connected"),
          page: network.available ? "wifi" : "",
          run: () => network.setWifiEnabled(!network.wifiEnabled) },
        { key: "bluetooth", active: bluetooth.enabled, available: bluetooth.available,
          icon: Connectivity.bluetoothGlyph(bluetooth),
          detail: !bluetooth.available ? qsTr("Unavailable") : !bluetooth.enabled ? qsTr("Off")
                : connected.length === 0 ? qsTr("No devices") : connected.length === 1 ? connected[0].name
                : qsTr("%1 devices").arg(connected.length),
          page: bluetooth.available ? "bluetooth" : "",
          run: () => bluetooth.setEnabled(!bluetooth.enabled) },
        { key: "power", active: powerShifted, available: power.profiles.length > 0,
          icon: power.profile === "power-saver" ? "󰌪" : power.profile === "performance" ? "󰓅" : "󰗑",
          detail: power.profile === "power-saver" ? qsTr("Saver") : power.profile === "performance" ? qsTr("Performance")
                : power.profile === "balanced" ? qsTr("Balanced") : qsTr("Unknown"),
          // SystemService.togglePower: shifted goes back to balanced, else to saver.
          page: power.profiles.length > 0 ? "power" : "",
          run: () => power.setProfile(powerShifted ? "balanced" : "power-saver") },
        { key: "focus", active: host.notifications.dnd, available: true,
          icon: host.notifications.dnd ? "󰂛" : "󰂚",
          detail: host.notifications.dnd ? qsTr("Silenced") : qsTr("Notifying"),
          run: () => host.notifications.setDnd(!host.notifications.dnd) },
        { key: "microphone", active: !!input && !input.muted, available: !!input,
          icon: input?.muted ?? true ? "󰍭" : "󰍬",
          detail: input?.muted ?? true ? qsTr("Muted") : qsTr("Live"), page: input ? "microphone" : "",
          run: () => host.audio.setMuted(input.id, !input.muted) },
        { key: "airplane", active: airborne, available: true,
          icon: airborne ? "󰀝" : "󰀞",
          detail: airborne ? qsTr("Radios off") : qsTr("Radios on"),
          run: () => { const on = airborne; network.setWifiEnabled(on); if (bluetooth.available && bluetooth.enabled !== on) bluetooth.setEnabled(on); } }
    ]
    readonly property real tileWidth: (width - (cols - 1) * gutter) / cols
    readonly property real tileHeight: (height - (rows - 1) * gutter) / rows
    Repeater {
        model: root.chosen.map(key => root.tiles.find(item => item.key === key)).filter(item => !!item).slice(0, root.cols * root.rows)
        QuickTile {
            required property var modelData
            required property int index
            objectName: "tile-" + modelData.key
            x: (index % root.cols) * (root.tileWidth + root.gutter)
            y: Math.floor(index / root.cols) * (root.tileHeight + root.gutter)
            width: root.tileWidth; height: root.tileHeight
            icon: modelData.icon; label: qsTr(Board.tile(modelData.key).name); detail: modelData.detail
            active: modelData.active; available: modelData.available
            expandable: (modelData.page ?? "") !== ""
            onToggled: modelData.run()
            onExpanded: root.pageRequested(modelData.page)
        }
    }
}
