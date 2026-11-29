.pragma library

// DMS's idle settings (settings.json) → Z38's four stages in seconds of inactivity: [dim, lock, screen off, suspend].
// 0 is a stage DMS has switched off. Pure.
// DMS has no dim of its own: with fade-to-lock on (its default) the screen fades from the lock timeout over the
// grace period and locks at its end, so the fade is the dim and the lock comes `grace` seconds later (Z38: 150 → 300).
// `onBattery` picks DMS's battery values. Missing keys take DMS's defaults (every timeout 0, fade on, grace 5 s).
function schedule(text, onBattery) {
    let s = {};
    try {
        s = JSON.parse(text || "{}") || {};
    } catch (e) {
        s = {};
    }
    const prefix = onBattery ? "battery" : "ac";
    const seconds = key => {
        const v = Number(s[prefix + key]);
        return Number.isFinite(v) && v > 0 ? v : 0;
    };
    const fade = s.fadeToLockEnabled !== false;
    const graceValue = Number(s.fadeToLockGracePeriod);
    const grace = Number.isFinite(graceValue) && graceValue > 0 ? graceValue : 5;
    const lockAt = seconds("LockTimeout");
    return [fade ? lockAt : 0, lockAt && fade ? lockAt + grace : lockAt, seconds("MonitorTimeout"), seconds("SuspendTimeout")];
}

// DMS's session.json → whether Stay awake (its manual idle inhibit) is on.
function stayAwake(text) {
    try {
        return (JSON.parse(text || "{}") || {}).idleInhibited === true;
    } catch (e) {
        return false;
    }
}
