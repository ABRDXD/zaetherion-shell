pragma ComponentBehavior: Bound
import QtQuick
import qs.view.cues
import qs.view.ui
import qs.view.widgets.music
import qs.view.widgets.notes
import qs.view.fluid.impasto as Impasto
import "DesktopGrid.js" as Grid

// What one screen's desktop holds: the clock and, while a player is, the music widget (Z245), each at its pose on the 12-column grid (core/widgets.py's snapshot; the
// default pose until the core answers). The window around it is DesktopLayer (or a test's plain window).
Item {
    id: root
    property var widgets: null
    property string monitor: ""
    readonly property var pose: widgets?.monitors?.[monitor]?.clock ?? widgets?.defaults?.clock
        ?? ({ column: 2, span: 8, y: 0.42, angle: 0 })
    readonly property rect clockRect: {
        const r = Grid.rect(pose, width, height);
        return Qt.rect(r.x, r.y, r.width, r.height);
    }
    // Measure the painted reading in output coordinates, including the clock's configured pose.
    FontMetrics { id: ruler }
    function lockOrigin() {
        const face = clockItem.faceItem
        const tile = impasto ? board.item?.clockTile : (face?.clockTile ?? clockItem)
        const label = impasto ? board.item?.clockLabel : face?.clockLabel
        if (!label || !tile?.visible || clockHidden || widgets?.shown === false || presence < 1) return null
        const parts = /(\d+):(\d+)/.exec(label.text)
        if (!parts) return null
        ruler.font = label.font
        const factor = label.contentWidth / Math.max(1, ruler.advanceWidth(label.text))
        function bounds(start, digits) {
            const left = ruler.advanceWidth(label.text.slice(0, start)) * factor
            return label.mapToItem(root, Qt.rect(left, 0, ruler.advanceWidth(digits) * factor, label.height))
        }
        const localTile = (!impasto && face?.tileBounds) || Qt.rect(0, 0, tile.width, tile.height)
        const rect = tile.mapToItem(root, localTile)
        const hours = bounds(parts.index, parts[1])
        const minutes = bounds(parts.index + parts[1].length + 1, parts[2])
        if (hours.x < 0 || minutes.x + minutes.width > width || hours.y < 0 || hours.y + hours.height > height) return null
        return {tile: rect, hours: hours, minutes: minutes, digits: [parts[1], parts[2]],
                font: label.font, ink: label.color, fill: impasto ? tile.color : (face?.ink ?? Design.islandFill),
                width: width, height: height, wallpaper: wallpaper}
    }
    readonly property alias clock: clockItem
    // The music widget: Astra's 684 × 285 face, scaled to its pose's width.
    property var media: null
    property var lyrics: null
    readonly property var musicPose: widgets?.monitors?.[monitor]?.music ?? widgets?.defaults?.music
        ?? ({ column: 4, span: 4, y: 0.71, angle: 0 })
    readonly property rect musicRect: {
        const r = Grid.rect(musicPose, width, height, Grid.MUSIC_RATIO);
        return Qt.rect(r.x, r.y, r.width, r.height);
    }
    readonly property var music: musicLoader.item?.music ?? null
    // A real track, not a browser tab's clip (owner, 29 Nov: Instagram showed as "paused, 0:01"): a title, and a
    // length of at least SHORTEST seconds when one is known (a stream reports none and still counts).
    readonly property int shortest: 30 // scale: seconds; shorter is a clip, not music
    function isTrack(player) {
        if (!player || !(player.title ?? "")) return false;
        const length = player.length ?? 0;
        return !(length > 0 && length < shortest);
    }
    // Fluid draws Impasto's widget board in place of the clock and music card (Z246) when the host is given.
    property var host: null
    readonly property bool impasto: Design.fluid && host !== null
    // Angular desktop notes (Z245): the host's entries [{id, title, body}], or null while it has none to give
    // (no widget). An empty list is the empty collection. A click turns to the next entry.
    property var notes: null
    property int noteIndex: 0
    readonly property var note: {
        const count = root.notes?.length ?? 0;
        if (!count) return null;
        const i = ((root.noteIndex % count) + count) % count;
        return Object.assign({}, root.notes[i], { ordinal: i + 1, count: count });
    }
    readonly property var notesPose: widgets?.monitors?.[monitor]?.notes ?? widgets?.defaults?.notes
        ?? ({ column: 9, span: 3, y: 0.16, angle: 0 })
    readonly property rect notesRect: {
        const r = Grid.rect(notesPose, width, height, Grid.NOTES_RATIO);
        return Qt.rect(r.x, r.y, r.width, r.height);
    }
    // The lyrics are among the host's deferred domains: the music widget asks for them when it appears.
    signal musicShown()
    // While the login lands into it (Z55) the clock is drawn by the login, then shown here.
    property bool clockHidden: false
    // How far the desk's own arrival or leaving has come (DesktopWidgets: 0 gone … 1 here).
    property real presence: 1
    // …and where it has travelled to (DesktopWidgets: the desk's Appear shift, Z247).
    property Translate arrival: Translate {}
    // Hide / Show widgets fades through the appear part (P4.3; audit F1: a `visible:` flip).
    Appear { id: widgetsIn; shown: root.widgets?.shown !== false; scope: root; name: "desktop.widgets" }
    // The applied wallpaper (the core's `wallpaper.applied`), measured under the clock only while Offcut (Fluid)
    // shows the "auto" ink (audit F3); -1 while unknown.
    property string wallpaper: ""
    readonly property real wallpaperTone: tone.item?.measured ? tone.item.tone : -1
    Loader {
        id: tone
        active: root.wallpaper !== "" && Design.fluid && root.widgets?.face?.ink === "auto"
        sourceComponent: WallpaperTone {
            source: root.wallpaper
            screen: Qt.size(root.width, root.height)
            region: root.clockRect
        }
    }
    // A right-click on the bare desktop asks for the desktop menu there (Z86).
    signal menuRequested(point at)

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onPressed: event => root.menuRequested(Qt.point(event.x, event.y))
    }

    // Carry's impact (Z247): the desk's widgets feel what lands or is pushed near them.
    Felt { id: clockFelt; item: clockItem; fluid: Design.fluid; name: "desktop.clock.felt" }
    Felt { id: musicFelt; item: musicLoader; fluid: Design.fluid; name: "desktop.music.felt" }
    DesktopClock {
        id: clockItem
        objectName: "desktopClock"
        x: root.clockRect.x
        y: root.clockRect.y
        width: root.clockRect.width
        height: root.clockRect.height
        rotation: root.pose.angle
        // The login's hand-over (clockHidden) stays instant: the login draws the clock until then.
        visible: !root.clockHidden && widgetsIn.present && !root.impasto
        opacity: widgetsIn.value * root.presence
        transform: [widgetsIn.shift, root.arrival, clockFelt.shift]
        face: root.widgets?.face ?? ({})
        wallpaperTone: root.wallpaperTone
    }

    Loader {
        id: musicLoader
        objectName: "desktopMusic"
        // Later: loading the deferred domains changes media and lyrics, which this Loader's `active` reads (a binding loop).
        onLoaded: Qt.callLater(root.musicShown)
        active: !root.impasto && root.media !== null && root.lyrics !== null && root.isTrack(root.media.active)
        x: root.musicRect.x
        y: root.musicRect.y
        width: root.musicRect.width
        height: root.musicRect.height
        rotation: root.musicPose.angle
        visible: widgetsIn.present
        opacity: widgetsIn.value * root.presence
        transform: [widgetsIn.shift, root.arrival, musicFelt.shift]
        // The Loader sizes its item to the pose, so the face (drawn at 684 × 285) is scaled inside a plain holder.
        sourceComponent: Item {
            readonly property alias music: music
            DesktopMusic {
                id: music
                width: 684
                height: 285
                scale: root.musicRect.width / 684
                transformOrigin: Item.TopLeft
                media: root.media
                lyrics: root.lyrics
                shown: widgetsIn.present && root.presence > 0
            }
        }
    }

    Loader {
        id: board
        objectName: "impastoDesktop"
        anchors.fill: parent
        active: root.impasto
        visible: widgetsIn.present
        opacity: widgetsIn.value * root.presence
        // Its music and lyrics faces read the deferred domains, as the music card does.
        onLoaded: Qt.callLater(root.musicShown)
        sourceComponent: Impasto.Desktop { host: root.host }
    }

    Loader {
        id: notesLoader
        objectName: "desktopNotes"
        active: !Design.fluid && root.notes !== null
        x: root.notesRect.x
        y: root.notesRect.y
        width: root.notesRect.width
        height: root.notesRect.height
        rotation: root.notesPose.angle
        visible: widgetsIn.present
        opacity: widgetsIn.value * root.presence
        sourceComponent: AngularNotes {
            note: root.note
            TapHandler { onTapped: root.noteIndex++ }
        }
    }
}
