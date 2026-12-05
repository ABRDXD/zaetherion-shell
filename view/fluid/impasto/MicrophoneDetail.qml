// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   M I C R O P H O N E   D E T A I L
// │   the microphone page · level and inputs
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: AudioDomain.input and inputs; no recording apps (no capture streams in the contract) (bar/island/MicrophoneDetail.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.contract
import "Detail.js" as Detail

ColumnLayout {
    id: root
    required property AudioDomain audio
    signal back()
    readonly property var input: audio.input
    spacing: Detail.gap
    DetailHeading { title: qsTr("Microphone"); detail: root.input?.name ?? ""; onBack: root.back() }
    DetailSection {
        title: qsTr("Volume")
        LevelRow {
            glyph: root.input?.muted ?? true ? "󰍭" : "󰍬"
            name: root.input?.name ?? ""
            value: Math.round((root.input?.volume ?? 0) * 100)
            available: !!root.input
            dimmed: root.input?.muted ?? false
            onMoved: value => root.audio.setVolume(root.input.id, value / 100)
            onMarkClicked: if (root.input) root.audio.setMuted(root.input.id, !root.input.muted)
        }
    }
    DetailSection {
        title: qsTr("Input")
        Repeater {
            model: root.audio.inputs
            DetailChoice {
                required property var modelData
                text: modelData.name
                chosen: modelData.isDefault
                onPicked: root.audio.setDefault("input", modelData.id)
            }
        }
    }
    Item { Layout.fillHeight: true }
}
