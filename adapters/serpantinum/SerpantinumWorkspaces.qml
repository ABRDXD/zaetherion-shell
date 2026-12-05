import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.view.contract

WorkspacesDomain {
    id: root
    readonly property var monitorNames: {
        const result = {};
        for (const m of Hyprland.monitors.values) result[m.id] = m.name;
        return result;
    }
    available: true
    focusedScreen: Hyprland.focusedMonitor?.name ?? ""
    activeId: Hyprland.focusedMonitor?.activeWorkspace ? String(Hyprland.focusedMonitor.activeWorkspace.id) : ""
    workspaces: Hyprland.workspaces.values.filter(w => w.id > 0).map(w => ({ id: String(w.id), name: w.name, monitor: w.monitor?.name ?? "",
        active: w.active, windowCount: w.toplevels.values.length }))
    // `fullscreen` is Hyprland's mode: 1 maximized, 2 fullscreen, 3 both. Maximized doesn't hide the island.
    windows: Hyprland.toplevels.values.map(t => {
        const ipc = t.lastIpcObject ?? {};
        return { id: t.address, title: t.title, appId: t.wayland?.appId || ipc.class || "", workspaceId: t.workspace ? String(t.workspace.id) : "",
            monitor: t.monitor?.name ?? monitorNames[ipc.monitor] ?? "",
            x: ipc.at?.[0] ?? 0, y: ipc.at?.[1] ?? 0, width: ipc.size?.[0] ?? 0, height: ipc.size?.[1] ?? 0,
            floating: ipc.floating === true, fullscreen: ipc.fullscreen === true || (ipc.fullscreen & 2) !== 0, focused: t === Hyprland.activeToplevel };
    })
    monitors: Hyprland.monitors.values.map(m => ({ name: m.name, x: m.x, y: m.y, width: m.width, height: m.height, scale: m.scale || 1,
        reservedTop: m.lastIpcObject?.reserved?.[1] ?? 0, reservedBottom: m.lastIpcObject?.reserved?.[3] ?? 0 }))

    function switchTo(workspaceId: string) { Quickshell.execDetached(["serpantinum", "msg", "workspace", workspaceId]); }
    function focusWindow(windowId: string) { Hyprland.toplevels.values.find(t => t.address === windowId)?.wayland?.activate(); }
    // Hyprland 0.57's dispatcher is Lua. Quickshell's addresses have no 0x; Hyprland's selector needs it. `follow = false` moves the
    // window and leaves you where you are.
    function moveWindow(windowId: string, workspaceId: string) {
        const address = windowId.startsWith("0x") ? windowId : "0x" + windowId;
        Hyprland.dispatch('hl.dsp.window.move({ workspace = "' + workspaceId + '", follow = false, window = "address:' + address + '" })');
    }
    // Serpantinum has no Fluid dock to close windows from; the contract's record only.
    function closeWindow(windowId: string) { record("closeWindow", [windowId]); }
    function thumbnailSource(windowId: string) { return Hyprland.toplevels.values.find(t => t.address === windowId)?.wayland ?? null; }
}
