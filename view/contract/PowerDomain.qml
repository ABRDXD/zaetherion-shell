// The session card (Z158) grows from the island and calls lock, suspend, logout, reboot and powerOff, each
// confirmed by the owner (lock on a click, the rest on a 1 s hold). Nothing else in FART calls them.
HostDomain {
    // Battery: level 0..1; full when charged and resting; watts flowing in or out, unsigned; energy and capacity in
    // Wh; health 0..100 against new, -1 where the cell doesn't say; secondsLeft to empty (to full while charging),
    // 0 while there is no estimate yet.
    property var battery: ({ available: false, level: 0, charging: false, pluggedIn: true, full: false, watts: 0,
                             energy: 0, capacity: 0, health: -1, secondsLeft: 0 })
    property string profile: ""
    property var profiles: []
    property bool idleInhibited: false  // Stay awake (Z38's caffeine toggle)
    // Z38's stages in seconds of inactivity: [dim, lock, screen off, suspend]; 0 is a stage that is off, [] unknown.
    property var idleSchedule: []
    // When input last stopped (epoch ms), or 0 while someone is using the machine.
    property real idleSince: 0
    // Lease "brightness": level 0..1.
    property var brightness: ({ available: false, level: 0 })
    property bool nightLight: false

    function setProfile(name: string) { record("setProfile", [name]); }
    function setIdleInhibited(on: bool) { record("setIdleInhibited", [on]); }
    function setBrightness(level: real) { record("setBrightness", [level]); }
    function setNightLight(on: bool) { record("setNightLight", [on]); }
    function lock() { record("lock", []); }
    function suspend() { record("suspend", []); }
    function logout() { record("logout", []); }
    function reboot() { record("reboot", []); }
    function powerOff() { record("powerOff", []); }
}
