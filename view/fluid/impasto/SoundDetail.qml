// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   S O U N D   D E T A I L
// │   the sound page · level, apps, outputs, inputs
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: AudioDomain endpoints, streams and devices; no EasyEffects yet (bar/island/SoundDetail.qml).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.contract
import "Detail.js" as Detail

ColumnLayout {
    id: root
    required property AudioDomain audio
    signal back()
    signal pageRequested(string page)
    readonly property var output: audio.output
    readonly property int volume: Math.round((output?.volume ?? 0) * 100)
    // Digits 1-9 choose an output (SoundDetail.activate); Tab steps to the next tab.
    Keys.onPressed: event => event.accepted = tabs.handle(event, index => {
        const output = root.audio.outputs[index];
        if (output) root.audio.setDefault("output", output.id);
    })
    Component.onCompleted: root.forceActiveFocus()
    spacing: Detail.gap
    ConnectivityTabs { id: tabs; page: "sound"; onPageRequested: page => root.pageRequested(page) }
    DetailHeading { title: qsTr("Sound"); detail: root.output?.name ?? ""; onBack: root.back() }
    DetailSection {
        title: qsTr("Volume")
        LevelRow {
            objectName: "soundLevel"
            glyph: !root.output || root.output.muted ? "󰝟" : root.volume === 0 ? "󰕿" : root.volume < 50 ? "󰖀" : "󰕾"
            name: root.output?.name ?? ""
            value: root.volume
            available: !!root.output
            dimmed: root.output?.muted ?? false
            onMoved: value => root.audio.setVolume(root.output.id, value / 100)
            onMarkClicked: if (root.output) root.audio.setMuted(root.output.id, !root.output.muted)
        }
    }
    DetailSection {
        title: qsTr("Apps")
        visible: root.audio.streams.length > 0
        Repeater {
            model: root.audio.streams
            LevelRow {
                required property var modelData
                name: modelData.app ?? ""
                value: Math.round((modelData.volume ?? 0) * 100)
                dimmed: modelData.muted ?? false
                onMoved: value => root.audio.setVolume(modelData.id, value / 100)
                onMarkClicked: root.audio.setMuted(modelData.id, !modelData.muted)
            }
        }
    }
    DetailSection {
        title: qsTr("Output")
        Repeater {
            model: root.audio.outputs
            DetailChoice {
                required property var modelData
                objectName: "output-" + modelData.id
                text: modelData.name
                chosen: modelData.isDefault
                onPicked: root.audio.setDefault("output", modelData.id)
            }
        }
    }
    DetailSection {
        title: qsTr("Input")
        visible: root.audio.inputs.length > 0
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
