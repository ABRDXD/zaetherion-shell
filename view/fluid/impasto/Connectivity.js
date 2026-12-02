// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C O N N E C T I V I T Y
// │   the Wi-Fi and Bluetooth glyphs and words, shared by tiles and pages
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: NetworkService.icon / strengthIcon and BluetoothService.icon / deviceIcon, on the
// contract's NetworkDomain and BluetoothDomain (kind names in place of BlueZ icons). Pure.

.pragma library

function connected(bluetooth) {
    return bluetooth.devices.filter(function (device) { return device.connected; });
}
function wifiGlyph(network) {
    return network.wired && network.wired.connected ? "󰈁" : !network.wifiEnabled ? "󰤮" : network.connected ? "󰤨" : "󰤯";
}
function bluetoothGlyph(bluetooth) {
    return !bluetooth.available || !bluetooth.enabled ? "󰂲" : connected(bluetooth).length > 0 ? "󰂱" : "󰂯";
}
// strength 0..1, as the contract gives it.
function strengthGlyph(strength) {
    var signal = strength * 100;
    return signal >= 75 ? "󰤨" : signal >= 50 ? "󰤥" : signal >= 25 ? "󰤢" : "󰤟";
}
var DEVICE = { headphones: "󰋋", speaker: "󰓃", mouse: "󰍽", keyboard: "󰌌", sports_esports: "󰊗",
               smartphone: "󰄜", watch: "󰖉", tv: "󰔂", computer: "󰟀" };
function deviceGlyph(device) {
    return DEVICE[device.kind] || "󰂯";
}
// Whether an attempt is running on `id` (docs/NET_BT.md §3).
function busy(attempt, id) {
    return !!attempt && attempt.target === id && (attempt.phase === "working" || attempt.phase === "lost");
}

