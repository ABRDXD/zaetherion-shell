// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C O N N E C T I V I T Y   T A B S
// │   bluetooth, wi-fi and sound as tabs of one panel
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: Design roles; SegmentedControl's stretched, labelled form folded in, since
// nothing else here uses it (bar/island/ConnectivityTabs.qml, components/SegmentedControl.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

Rectangle {
    id: root
    // "bluetooth", "wifi" or "sound": the page this strip is on.
    required property string page
    signal pageRequested(string page)
    readonly property var pages: ["bluetooth", "wifi", "sound"]
    readonly property var options: [
        { id: "bluetooth", label: qsTr("Bluetooth"), icon: "󰂯" },
        { id: "wifi", label: qsTr("Wi-Fi"), icon: "󰖩" },
        { id: "sound", label: qsTr("Sound"), icon: "󰕾" }
    ]
    // For the page's own key handler: true when the key was used. Digits 1-9 call `activate` with the row's
    // index; Tab and Shift+Tab step through the tabs.
    function handle(event, activate): bool {
        if (activate && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) { activate(event.key - Qt.Key_1); return true; }
        const step = event.key === Qt.Key_Tab ? 1 : event.key === Qt.Key_Backtab ? -1 : 0;
        if (step === 0) return false;
        root.pageRequested(pages[(pages.indexOf(page) + step + pages.length) % pages.length]);
        return true;
    }
    Layout.fillWidth: true
    implicitHeight: Detail.segment
    radius: 8 // scale: upstream radiusSmall
    color: Design.line
    border.color: Design.line
    border.width: 1
    RowLayout {
        anchors.fill: parent
        anchors.margins: 3 // scale: upstream segment inset
        spacing: 2 // scale: upstream segment gap
        Repeater {
            model: root.options
            Rectangle {
                id: segment
                required property var modelData
                readonly property bool active: modelData.id === root.page
                objectName: "tab-" + modelData.id
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 6 // scale: upstream radiusSmall - 2
                color: active ? FluidTokens.mark : pick.containsMouse ? Design.hover : Qt.alpha(Design.hover, 0)
                Tween on color { scope: segment; ColorAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoTintEasing } }
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.label
                Accessible.selected: active
                Accessible.onPressAction: root.pageRequested(modelData.id)
                Row {
                    anchors.centerIn: parent
                    spacing: 6 // scale: upstream segment glyph gap
                    readonly property color ink: segment.active ? FluidTokens.onMark : pick.containsMouse ? FluidTokens.widgetText : FluidTokens.widgetMuted
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: segment.modelData.icon
                        font.family: FluidTokens.iconFamily; font.pixelSize: 16 // scale: upstream fontSizeLarge
                        color: parent.ink
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: segment.modelData.label
                        font.family: FluidTokens.sans; font.pixelSize: 11 // scale: upstream fontSizeSmall
                        font.weight: segment.active ? Font.DemiBold : Font.Normal
                        color: parent.ink
                    }
                }
                MouseArea {
                    id: pick
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (!segment.active) root.pageRequested(segment.modelData.id)
                }
            }
        }
    }
}
