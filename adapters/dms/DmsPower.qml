import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.adapters.common
import qs.adapters.quickshell
import qs.view.contract
import "DmsIdleMap.js" as IdleMap

// PowerDomain for the ZÆTHERION session (docs/DMS_ADAPTER.md §5). Battery and profile come from UPower
// (adapters/quickshell); the session card's actions are the same commands DMS's power menu runs (Z158).
// Brightness and night light come from DMS (step 5 of the S2 plan).
// Idle (Z38, Z245): DMS runs the timers. Its settings.json gives the schedule and its session.json Stay awake, both
// read only and watched; Stay awake is set through DMS's IPC, so DMS stays the one writer of its files.
PowerDomain {
    id: root
    readonly property QuickshellPowerSource source: QuickshellPowerSource {}
    readonly property string home: Quickshell.env("HOME") ?? ""
    readonly property string configPath: (Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/DankMaterialShell/settings.json"
    readonly property string sessionPath: (Quickshell.env("XDG_STATE_HOME") || home + "/.local/state") + "/dms/session.json"
    property string settingsText: ""
    property string sessionText: ""
    available: true
    battery: source.battery
    profile: source.profile
    profiles: source.profiles
    idleInhibited: IdleMap.stayAwake(sessionText)
    idleSchedule: IdleMap.schedule(settingsText, !source.battery.pluggedIn)
    idleSince: idleClock.isIdle ? idleClock.since : 0

    function setProfile(name: string) { source.setProfile(name); }
    function setIdleInhibited(on: bool) { Quickshell.execDetached(["dms", "ipc", "call", "inhibit", on ? "enable" : "disable"]); }
    function setBrightness(level: real) {}
    function setNightLight(on: bool) {}

    // Lock: the command the session's own binds use (Super+L, the power key). S7 decides how lock really works
    // (OPEN F2-5); until then this one stands in.
    function lock() { Quickshell.execDetached(["dms", "ipc", "call", "lock", "lock"]); }
    // Z158: suspend, reboot and power off are systemd's; log out ends the Hyprland session.
    function suspend() { Quickshell.execDetached(["systemctl", "suspend"]); }
    function logout() { Hyprland.dispatch("hl.dsp.exit()"); }
    function reboot() { Quickshell.execDetached(["systemctl", "reboot"]); }
    function powerOff() { Quickshell.execDetached(["systemctl", "poweroff"]); }

    WatchedFile {
        path: root.configPath
        onContentChanged: root.settingsText = content
    }
    WatchedFile {
        path: root.sessionPath
        onContentChanged: root.sessionText = content
    }
    // When input stopped: idle after one quiet second, so it began a second before. Inhibitors aren't respected
    // here, so a held reading still knows how long it has been quiet.
    IdleMonitor {
        id: idleClock
        timeout: 1
        respectInhibitors: false
        property real since: 0
        onIsIdleChanged: since = isIdle ? Date.now() - 1000 : 0
    }
}
