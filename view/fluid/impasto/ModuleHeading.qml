// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   M O D U L E   H E A D I N G
// │   back, the ringed mark, title and state · then the page's own controls
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: the heading NetworkDetail and BluetoothDetail each spell out (ModuleCard's), shared.

import QtQuick
import QtQuick.Layouts
import qs.view.fluid
import "Detail.js" as Detail

RowLayout {
    id: root
    property string glyph: ""
    property bool lit: false
    property string title: ""
    property string detail: ""
    // The page's own controls (rescan, the switch) after the title.
    default property alias trailing: tail.data
    // No back arrow when opened from the band, where there is nothing to go back to (NetworkDetail.backable).
    property bool backable: true
    signal back()
    Layout.fillWidth: true
    Layout.preferredHeight: Detail.mark
    spacing: 12 // scale: upstream ModuleCard heading gap
    TransportKey { objectName: "detailBack"; visible: root.backable; label: qsTr("Back"); text: "󰅁"; font.pixelSize: 14; onClicked: root.back() } // scale: upstream back glyph
    RingIndicator {
        Layout.preferredWidth: Detail.mark; Layout.preferredHeight: Detail.mark
        thickness: 3 // scale: upstream RingIndicator
        progress: 0
        trackColor: FluidTokens.indicatorDim
        Text {
            anchors.centerIn: parent
            text: root.glyph
            font.family: FluidTokens.iconFamily; font.pixelSize: 18 // scale: upstream heading glyph
            color: root.lit ? FluidTokens.indicator : FluidTokens.widgetMuted
        }
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2 // scale: upstream heading lines
        Text {
            Layout.fillWidth: true
            text: root.title
            elide: Text.ElideRight
            font.family: FluidTokens.sans; font.pixelSize: 14; font.weight: Font.DemiBold // scale: upstream fontSizeMedium
            color: FluidTokens.widgetText
        }
        Text {
            objectName: "headingDetail"
            Layout.fillWidth: true
            text: root.detail
            elide: Text.ElideRight
            font.family: FluidTokens.sans; font.pixelSize: 11 // scale: upstream fontSizeSmall
            color: FluidTokens.widgetMuted
        }
    }
    RowLayout { id: tail; spacing: 12 } // scale: upstream ModuleCard heading gap
}
