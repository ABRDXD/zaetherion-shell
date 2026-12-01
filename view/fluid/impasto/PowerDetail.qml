// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   P O W E R   D E T A I L
// │   the power profile page
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: PowerDomain.profiles (bar/island/PowerDetail.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.contract
import "Detail.js" as Detail

ColumnLayout {
    id: root
    required property PowerDomain power
    signal back()
    // SystemService.powerProfiles: the daemon's names with Impasto's labels and glyphs.
    readonly property var names: ({ "power-saver": ["󰌪", qsTr("Saver")], balanced: ["󰗑", qsTr("Balanced")],
                                    performance: ["󰓅", qsTr("Performance")] })
    function labelOf(id: string): string { return names[id]?.[1] ?? id; }
    spacing: Detail.gap
    DetailHeading { title: qsTr("Power"); detail: root.labelOf(root.power.profile); onBack: root.back() }
    DetailSection {
        title: qsTr("Profile")
        Repeater {
            model: root.power.profiles
            DetailChoice {
                required property string modelData
                objectName: "profile-" + modelData
                text: (root.names[modelData]?.[0] ?? "") + "   " + root.labelOf(modelData)
                chosen: root.power.profile === modelData
                onPicked: root.power.setProfile(modelData)
            }
        }
    }
    Item { Layout.fillHeight: true }
}
