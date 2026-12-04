// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   V O L U M E   C A R D
// │   what the volume ring opens · levels, apps, outputs
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: AudioDomain endpoints, streams and devices; no overamplification, so the scale stops at 100 (bar/modules/VolumeModule.qml, its detail).

pragma ComponentBehavior: Bound
import QtQuick
import qs.view.contract
import qs.view.fluid
import "Detail.js" as Detail

// The output's and the microphone's levels, every application playing, and the outputs to choose from. The ring
// stays white: volume is a choice, not a warning. Its rows are counted in Island.pageHeight, declared, as upstream's
// AudioService.cardRows, since the island takes its size before the card exists.
ModuleCard {
    id: root
    required property AudioDomain audio
    readonly property var output: audio.output
    readonly property var input: audio.input
    readonly property int volume: Math.round((output?.volume ?? 0) * 100)
    readonly property bool muted: output?.muted ?? false
    title: qsTr("Sound")
    subtitle: output ? output.name : qsTr("No output")
    figure: muted ? qsTr("Muted") : volume + "%"
    figureColor: muted ? FluidTokens.widgetMuted : FluidTokens.widgetText
    mark: RingIndicator {
        anchors.fill: parent
        thickness: 3 // scale: upstream card ring
        progress: root.muted ? 0 : root.volume / 100
        trackColor: FluidTokens.indicatorDim
        fillColor: FluidTokens.indicator
        Mark { text: Detail.volumeGlyph(root.output); font.pixelSize: 18; color: root.muted ? FluidTokens.widgetMuted : FluidTokens.indicator } // scale: upstream card glyph
        MouseArea {
            anchors.fill: parent
            enabled: !!root.output
            cursorShape: Qt.PointingHandCursor
            onClicked: root.audio.setMuted(root.output.id, !root.muted)
        }
    }
    CardLevel {
        objectName: "volumeLevel"
        glyph: Detail.volumeGlyph(root.output)
        name: qsTr("Volume")
        value: root.volume
        dimmed: root.muted
        available: !!root.output
        onMoved: value => root.audio.setVolume(root.output.id, value / 100)
        onMarkClicked: root.audio.setMuted(root.output.id, !root.muted)
    }
    CardLevel {
        glyph: root.input?.muted ?? true ? "󰍭" : "󰍬"
        name: qsTr("Microphone")
        value: Math.round((root.input?.volume ?? 0) * 100)
        dimmed: root.input?.muted ?? false
        available: !!root.input
        onMoved: value => root.audio.setVolume(root.input.id, value / 100)
        onMarkClicked: root.audio.setMuted(root.input.id, !root.input.muted)
    }
    CardHeading { visible: root.audio.streams.length > 0; text: qsTr("Apps") }
    Repeater {
        model: root.audio.streams
        CardLevel {
            required property var modelData
            glyph: "󰝚"
            name: modelData.app
            value: Math.round(modelData.volume * 100)
            dimmed: modelData.muted
            onMoved: value => root.audio.setVolume(modelData.id, value / 100)
            onMarkClicked: root.audio.setMuted(modelData.id, !modelData.muted)
        }
    }
    CardHeading { visible: root.audio.outputs.length > 1; text: qsTr("Output") }
    Repeater {
        model: root.audio.outputs.length > 1 ? root.audio.outputs : []
        CardChoice {
            required property var modelData
            objectName: "output-" + modelData.id
            text: modelData.name
            chosen: modelData.isDefault
            onPicked: root.audio.setDefault("output", modelData.id)
        }
    }
}
