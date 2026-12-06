import QtQuick

// Sample the registered poster through the opening dock bezel. The captured icons ride its lower lip.
Item {
    id: foot
    required property Item pull
    required property Item poster
    readonly property rect start: pull.frame?.shelfRect ?? Qt.rect(0, 0, 0, 0)
    readonly property real open: pull.track(470, 700) // scale: dock bezel opens into the foot
    readonly property real feed: pull.track(490, 420) // scale: icons sink into its lower lip
    readonly property real edge: pull.mix(start.x, 0, open)
    readonly property real railY: pull.mix(start.y, pull.height - pull.height * 144 / 1080, open) // scale: poster foot depth
    readonly property real span: pull.mix(start.width, pull.width, open)
    readonly property real depth: pull.mix(start.height, pull.height - railY, open)
    ShaderEffectSource {
        visible: foot.feed > 0
        x: foot.edge; y: foot.railY; width: foot.span; height: foot.depth * foot.feed
        sourceItem: foot.poster
        sourceRect: Qt.rect(x, y, width, height)
    }
    Item {
        x: foot.edge; y: foot.railY + foot.depth * foot.feed
        width: foot.span; height: foot.depth * (1 - foot.feed)
        clip: true
        Image {
            x: foot.start.x - parent.x; width: foot.start.width; height: foot.start.height
            source: pull.frame?.shelf?.url ?? ""
        }
    }
}
