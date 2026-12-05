// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   M   E   D   I   A       F   A   C   E                                  │
// │   what is playing as a record · it turns while it plays                  │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-11-30: bind the wide face and accessible transport to MediaDomain.

import QtQuick
import qs.view.contract
import qs.view.fluid

Instrument {
    id: face
    required property MediaDomain media
    readonly property var player: media.active
    family: "4x2" // scale: upstream widget footprint
    filled: true
    reading: player?.title || player?.identity || qsTr("Nothing playing")
    note: player ? [player.artist, player.playing ? qsTr("playing") : qsTr("paused")].filter(Boolean).join(" · ") : qsTr("No player")
    Record {
        anchors.centerIn: parent
        size: Math.min(parent.width, parent.height)
        playing: !!face.player?.playing
        art: face.player?.artUrl || ""
    }
    extra: Column {
        width: parent.width
        spacing: FluidTokens.unit * 2
        UsageBar {
            width: parent.width
            progress: face.player?.length > 0 ? face.media.position / face.player.length : 0
        }
        Row {
            spacing: FluidTokens.unit * 4
            TransportKey { label: qsTr("Previous track"); text: "󰒮"; enabled: !!face.player?.canPrevious; onClicked: face.media.previous() }
            TransportKey { label: face.player?.playing ? qsTr("Pause") : qsTr("Play"); text: face.player?.playing ? "󰏤" : "󰐊"; enabled: !!face.player?.canToggle; onClicked: face.media.togglePlaying() }
            TransportKey { label: qsTr("Next track"); text: "󰒭"; enabled: !!face.player?.canNext; onClicked: face.media.next() }
        }
    }
}
