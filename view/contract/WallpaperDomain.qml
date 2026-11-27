// The desktop wallpaper the host draws (Z178). The host is the authority for what is applied; FART's core keeps the
// folder, recent choices and the preview. current is an absolute file path, or "" when the host shows a plain colour
// or nothing. perScreen: the host keeps one wallpaper per screen and set() can't cover it (DMS's adapter covers it, Z210). error says why
// set() can't work now ("" when it can).
HostDomain {
    property string current: ""
    property bool perScreen: false
    // Each screen's own wallpaper (screen name → path) when the host keeps one per screen; empty when one picture
    // covers every screen. The desktop's auto ink reads its own screen's entry, else `current`.
    property var byScreen: ({})
    property string error: ""
    function set(path: string) { record("set", [path]); }
}
