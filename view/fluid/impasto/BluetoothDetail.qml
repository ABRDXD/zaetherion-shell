// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   B L U E T O O T H   D E T A I L
// │   paired devices, then the ones nearby
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: BluetoothDomain's devices and leased `nearby` (discovery only while this page
// exists, as upstream). A code or confirmation asked during pairing shows through the island's prompt, as everywhere
// in ZÆTHERION. `nearby` already leaves out unnamed devices, so there is no fold for them (bar/island/BluetoothDetail.qml).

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
    required property BluetoothDomain bluetooth
    signal back()
    signal pageRequested(string page)
    HostLease { domain: root.bluetooth; feature: "scan"; active: root.bluetooth.enabled }
    readonly property var listed: bluetooth.devices.concat(bluetooth.nearby)
    readonly property var connected: Connectivity.connected(bluetooth)
    // BluetoothService.connectDevice: pair a new device, else connect or disconnect it.
    function activate(index: int): void {
        const device = listed[index];
        if (!device) return;
        if (!device.paired) bluetooth.pair(device.id);
        else if (device.connected) bluetooth.disconnect(device.id);
        else bluetooth.connect(device.id);
    }
    Keys.onPressed: event => event.accepted = tabs.handle(event, index => root.activate(index))
    Component.onCompleted: root.forceActiveFocus()
    spacing: Detail.gap
    ConnectivityTabs { id: tabs; page: "bluetooth"; onPageRequested: page => root.pageRequested(page) }
    ModuleHeading {
        glyph: Connectivity.bluetoothGlyph(root.bluetooth)
        lit: root.bluetooth.enabled
        title: qsTr("Bluetooth")
        // BluetoothService.summary
        detail: !root.bluetooth.enabled ? qsTr("Adapter off")
              : root.bluetooth.discovering ? qsTr("Looking for devices…")
              : root.connected.length === 0 ? qsTr("No devices") : root.connected.length === 1 ? root.connected[0].name
              : qsTr("%1 devices").arg(root.connected.length)
        onBack: root.back()
        ToggleSwitch {
            objectName: "bluetoothSwitch"
            label: qsTr("Bluetooth")
            enabled: root.bluetooth.available
            checked: root.bluetooth.enabled
            onToggled: checked => root.bluetooth.setEnabled(checked)
        }
    }
    Text {
        objectName: "bluetoothEmpty"
        Layout.fillWidth: true; Layout.fillHeight: true
        visible: root.listed.length === 0
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.bluetooth.enabled ? qsTr("Nothing found yet") : qsTr("Turn Bluetooth on to see devices")
        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: upstream fontSizeSmall
        color: FluidTokens.widgetMuted
    }
    ListView {
        Layout.fillWidth: true; Layout.fillHeight: true
        visible: root.listed.length > 0
        clip: true
        spacing: 4 // scale: upstream list gap
        boundsBehavior: Flickable.StopAtBounds
        model: root.listed
        delegate: ListEntry {
            id: entry
            required property var modelData
            required property int index
            readonly property var attempt: root.bluetooth.attempts[modelData.id] ?? null
            objectName: "device-" + modelData.id
            glyph: Connectivity.deviceGlyph(modelData)
            name: modelData.name || modelData.id
            lit: modelData.connected
            detail: Connectivity.busy(attempt, modelData.id) ? (attempt.action === "pair" ? qsTr("Pairing…") : qsTr("Working…"))
                  : [modelData.connected ? qsTr("Connected") : modelData.paired ? qsTr("Paired") : qsTr("Available")]
                        .concat((modelData.battery ?? -1) >= 0 ? [Math.round(modelData.battery * 100) + "%"] : []).join(" · ")
            // The right button forgets a paired device, as the bin does.
            onClicked: button => button === Qt.RightButton ? (modelData.paired && root.bluetooth.forget(modelData.id)) : root.activate(index)
            Text {
                objectName: "forget"
                visible: entry.modelData.paired && (entry.hovered || forget.containsMouse)
                text: "󰆴"
                font.family: FluidTokens.iconFamily; font.pixelSize: 14 // scale: upstream forget glyph
                color: forget.containsMouse ? Design.danger : FluidTokens.widgetMuted
                MouseArea {
                    id: forget
                    anchors.fill: parent; anchors.margins: -6 // scale: upstream hit slop
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.bluetooth.forget(entry.modelData.id)
                }
            }
            Text {
                visible: entry.modelData.connected
                text: "󰄬"
                font.family: FluidTokens.iconFamily; font.pixelSize: 13 // scale: upstream check glyph
                color: Design.readable(Design.accent, Design.line)
            }
        }
    }
}
