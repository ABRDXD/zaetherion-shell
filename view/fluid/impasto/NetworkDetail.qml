// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   N E T W O R K   D E T A I L
// │   wifi networks in range
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: NetworkDomain's leased scan. A secured new network opens ZÆTHERION's Wi-Fi
// settings, which own the password field (and a wrong-password retry), instead of Impasto's field in the row; the
// scan runs for as long as the lease, so there is no Rescan (bar/island/NetworkDetail.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.ui
import qs.view.contract
import qs.view.fluid
import "Detail.js" as Detail
import "Connectivity.js" as Connectivity

ColumnLayout {
    id: root
    required property NetworkDomain network
    // From the band (DetailFace's menu) there is no panel to go back or switch to: no tabs, no back arrow.
    property bool backable: true
    signal back()
    signal pageRequested(string page)
    signal settingsRequested(string section)
    HostLease { domain: root.network; feature: "scan"; active: root.network.wifiEnabled }
    // The Nth network: leave the joined one, join a saved or open one, or ask settings for a new one's password.
    function activate(index: int): void {
        const item = network.networks[index];
        if (!item) return;
        if (item.connected) network.disconnect();
        else if (item.known || !item.secured) network.connect(item.id);
        else settingsRequested("wifi");
    }
    function busy(item): bool {
        return network.connecting === item.ssid || Connectivity.busy(network.attempt, item.id);
    }
    // Tab is kept even without the tabs, or it would move the keyboard out of the island and Escape would stop closing it.
    Keys.onPressed: event => event.accepted = tabs.handle(event, index => root.activate(index))
                                              || event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab
    Component.onCompleted: root.forceActiveFocus()
    spacing: Detail.gap
    ConnectivityTabs { id: tabs; visible: root.backable; page: "wifi"; onPageRequested: page => root.pageRequested(page) }
    ModuleHeading {
        glyph: Connectivity.wifiGlyph(root.network)
        lit: root.network.wifiEnabled
        title: qsTr("Wi-Fi")
        detail: !root.network.wifiEnabled ? qsTr("Radio off")
              : root.network.connecting !== "" ? qsTr("Joining %1…").arg(root.network.connecting)
              : root.network.connected ? root.network.name : qsTr("Not connected")
        backable: root.backable
        onBack: root.back()
        ToggleSwitch {
            objectName: "wifiSwitch"
            label: qsTr("Wi-Fi")
            checked: root.network.wifiEnabled
            onToggled: checked => root.network.setWifiEnabled(checked)
        }
    }
    Text {
        objectName: "wifiEmpty"
        Layout.fillWidth: true; Layout.fillHeight: true
        visible: root.network.networks.length === 0
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.network.wifiEnabled ? qsTr("Looking for networks…") : qsTr("Turn Wi-Fi on to see what is around")
        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: upstream fontSizeSmall
        color: FluidTokens.widgetMuted
    }
    ListView {
        Layout.fillWidth: true; Layout.fillHeight: true
        visible: root.network.networks.length > 0
        clip: true
        spacing: 4 // scale: upstream list gap
        boundsBehavior: Flickable.StopAtBounds
        model: root.network.networks
        delegate: ListEntry {
            id: entry
            required property var modelData
            required property int index
            objectName: "network-" + modelData.id
            glyph: Connectivity.strengthGlyph(modelData.strength ?? 0)
            name: modelData.ssid
            lit: modelData.connected
            detail: root.busy(modelData) ? qsTr("Working…") : modelData.connected ? qsTr("Connected")
                  : [Math.round((modelData.strength ?? 0) * 100) + "%"]
                        .concat(modelData.secured ? [qsTr("secured")] : [], modelData.known ? [qsTr("saved")] : []).join(" · ")
            onClicked: root.activate(index)
            Text {
                visible: entry.modelData.secured && !entry.modelData.connected
                text: "󰌾"
                font.family: FluidTokens.iconFamily; font.pixelSize: 11 // scale: upstream lock glyph
                color: FluidTokens.widgetMuted
            }
            Text {
                visible: entry.modelData.connected
                text: "󰄬"
                font.family: FluidTokens.iconFamily; font.pixelSize: 13 // scale: upstream check glyph
                color: FluidTokens.mark
            }
        }
    }
}
