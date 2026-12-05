// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C O N N E C T I V I T Y   T A B S
// │   bluetooth, wi-fi and sound as tabs of one panel
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: Design roles; on our SegmentedControl since 4 Dec (bar/island/ConnectivityTabs.qml).

pragma ComponentBehavior: Bound
import QtQuick

SegmentedControl {
    id: root
    // "bluetooth", "wifi" or "sound": the page this strip is on.
    required property string page
    signal pageRequested(string page)
    readonly property var pages: ["bluetooth", "wifi", "sound"]
    options: [
        { id: "bluetooth", label: qsTr("Bluetooth"), icon: "󰂯" },
        { id: "wifi", label: qsTr("Wi-Fi"), icon: "󰖩" },
        { id: "sound", label: qsTr("Sound"), icon: "󰕾" }
    ]
    current: page
    onSelected: id => root.pageRequested(id)
    // For the page's own key handler: true when the key was used. Digits 1-9 call `activate` with the row's
    // index; Tab and Shift+Tab step through the tabs.
    function handle(event, activate): bool {
        if (!visible) return false;
        if (activate && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) { activate(event.key - Qt.Key_1); return true; }
        const step = event.key === Qt.Key_Tab ? 1 : event.key === Qt.Key_Backtab ? -1 : 0;
        if (step === 0) return false;
        root.pageRequested(pages[(pages.indexOf(page) + step + pages.length) % pages.length]);
        return true;
    }
}
