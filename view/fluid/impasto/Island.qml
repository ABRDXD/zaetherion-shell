// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D Y N A M I C   I S L A N D                                            │
// │   morphing centre capsule · hosts every island layer                     │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-11-30: carry the attached band and launcher morph into a fixture-safe FocusScope.
// Adapted for ZÆTHERION, 2026-12-01: the host toggles it (LauncherRoutes live, the fixture's own key here), and
// hands it the queue's event to draw: a notification or an OSD (DynamicIsland's notification and osd layers).
// A click opens the controls panel, as DynamicIsland's capsule does; the apps key opens the launcher.

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import qs.core.client
import qs.view.contract
import qs.view.ui
import qs.view.cues
import qs.view.fluid
import "Detail.js" as Detail

FocusScope {
    id: island
    required property HostAdapter host
    required property CoreClient core
    property date now: Clock.date
    property bool opened: false  // the launcher
    property bool controlsOpen: false
    // The log-out card (SessionPanel): opened and closed by the old island's queue, which also runs the action.
    property bool sessionOpen: false
    signal sessionChosen(string action)
    signal sessionClosed()
    // A tray item's menu (TrayMenu), for the item the old island's queue holds open; "" when none.
    property string menuItem: ""
    readonly property bool menuOpen: menuItem !== ""
    readonly property var menuEntries: host.tray.menuEntries
    signal trayMenuRequested(string id)
    signal menuChosen(string entryId)
    signal menuClosed()
    readonly property bool expanded: opened || controlsOpen || sessionOpen || menuOpen
    // A page in the panel's place; "" is the board. From the controls: power, sound, microphone, wifi, bluetooth.
    // From a piece on the band (activate): a module's card (volume, battery, notifications), wifi, or the player.
    property string page: ""
    readonly property bool card: ["volume", "battery", "notifications"].includes(page)
    // The page came from a piece on the band (activate), not the board: the Wi-Fi list then has no tabs or back.
    property bool fromBand: false
    onControlsOpenChanged: if (!controlsOpen) { page = ""; fromBand = false }
    // The board's sliders and the pages read leased data (as Devices does), held for as long as the controls are.
    HostLease { domain: island.host.audio; feature: "mixer"; active: island.controlsOpen }
    HostLease { domain: island.host.power; feature: "brightness"; active: island.controlsOpen }
    // Declared like upstream's panelHeight, since the island takes its size before the page exists.
    readonly property int pageHeight: {
        const audio = host.audio;
        if (page === "power") return Detail.page([host.power.profiles.length]);
        if (page === "sound") return Detail.tabs + Detail.page([1, audio.streams.length, audio.outputs.length, audio.inputs.length]);
        if (page === "microphone") return Detail.page([1, Math.max(1, audio.inputs.length)]);
        if (page === "wifi" || page === "bluetooth") return Detail.listHeight + (fromBand ? 0 : Detail.tabs);
        // ModuleService.openSize: a card is as tall as its rows (AudioService.cardRows for the volume).
        if (page === "volume") return Detail.cardHeight(2 + (audio.streams.length > 0 ? 1 + audio.streams.length : 0)
                                                        + (audio.outputs.length > 1 ? 1 + audio.outputs.length : 0), 0);
        if (page === "battery") return Detail.cardHeight((host.power.battery.health ?? -1) >= 0 ? 3 : 2,
                                                         host.power.profiles.length > 0 ? Detail.cardRowGap + Detail.segment : 0);
        if (page === "notifications") return Detail.cardHeight(Math.min(Detail.cardListRows, host.notifications.items.length) + 1, 0);
        if (page === "player") return playerHeight;
        return 0;
    }
    readonly property int playerWidth: 980 // scale: DynamicIsland layerSizes.player
    readonly property int playerHeight: 330 // scale: DynamicIsland layerSizes.player
    readonly property int pageWidth: page === "wifi" || page === "bluetooth" ? Detail.listWidth
        : card ? Detail.cardWidth : page === "player" ? playerWidth : Detail.width
    property bool glance: false
    property bool held: false
    property bool landing: false
    // The event to draw over the rest band, from the host's queue: {id, kind, data}; kind "notification",
    // "critical" or "osd". The host keeps its timing; a click comes back through act / dismissNotice.
    property var event: null
    readonly property string shows: !event || expanded ? "" : event.kind === "osd" ? "osd" : "notification"
    signal act(string id, string action)
    signal dismissNotice()
    // A block asked for one of ZÆTHERION's settings pages (the controls close first).
    signal settingsRequested(string section)
    readonly property bool noticeHovered: noticeLayer.item?.hovered ?? false
    readonly property var player: host.media.active
    readonly property alias panel: loader.item
    readonly property alias controlsPanel: controls.item
    readonly property alias body: ground
    readonly property bool settled: ground.width === ground.goalWidth && ground.height === ground.goalHeight
    readonly property int brim: FluidTokens.fillet
    readonly property int openHeight: 528 // scale: LauncherPanel's fixed 520 plus the field's lip
    readonly property int toastPadding: 12 // scale: NotificationService.toastPadding
    readonly property int osdPadding: 10 // scale: DynamicIsland layerSizes.osd padding
    // How deep the island's window must be: the open launcher and its four-step shadow.
    readonly property int sessionWidth: 720 // scale: DynamicIsland layerSizes.session
    readonly property int sessionHeight: 180 // scale: DynamicIsland layerSizes.session
    readonly property int controlsWidth: 940 // scale: ControlsPanel's board 900 + panelPadding 2 × 20
    readonly property int controlsHeight: 686 // scale: ControlsPanel's 638 + panelPadding 2 × 20 + the lip 8
    // While the board is arranged its tray hangs under the island, and the window grows to take it.
    readonly property bool arranging: controlsPanel?.editing ?? false
    readonly property int trayGap: 12 // scale: upstream desktopGutter
    readonly property Item tray: trayLoader.item
    readonly property int deepest: Math.max(openHeight, controlsHeight, pageHeight + 8) + 4 // scale: the lip
        + (tray ? trayGap + tray.height : 0)
    implicitHeight: ground.height
    function toggle() { opened = !opened; if (opened) controlsOpen = false }
    // Quick paste (Super+V): the launcher in its clipboard mode, or closed again if that is what shows.
    property string launcherStart: ""
    onOpenedChanged: if (!opened) launcherStart = ""
    function toggleClipboard() {
        if (opened && panel?.clipMode) { opened = false; return }
        launcherStart = "'"
        if (opened && panel) panel.inputField.text = launcherStart
        else { opened = true; controlsOpen = false }
    }
    function toggleControls() { controlsOpen = !controlsOpen; if (controlsOpen) opened = false }
    // Bar.activate: a piece on the band opens its module in the island: its card, the Wi-Fi list for the network
    // (DetailFace's menu), the player for the media. Asked for again while it shows, it closes (Bar.dismiss).
    readonly property var modulePages: ({ volume: "volume", battery: "battery", notifications: "notifications",
                                          network: "wifi", media: "player" })
    function activate(id) {
        const target = modulePages[id] ?? ""
        if (controlsOpen && page === target) { controlsOpen = false; return }
        opened = false; controlsOpen = true; page = target; fromBand = true
    }
    // DynamicIsland's hover is the island's own: at rest the time and its activity sides (RestBand.middleHovered),
    // never the sides beside it; once the glance is open, the glance.
    readonly property bool islandHovered: glance ? pointer.hovered : restBand.middleHovered
    readonly property bool restBusy: restBand.busy
    onIslandHoveredChanged: {
        if (islandHovered) { grace.stop(); if (!glance && !held) dwell.restart() }
        else { dwell.stop(); grace.restart(); held = false }
    }
    onRestBusyChanged: if (restBusy) dwell.stop(); else if (islandHovered && !glance && !held) dwell.restart()
    onExpandedChanged: {
        glance = false; landing = !expanded
        dwell.stop(); grace.stop()
        if (!expanded) {
            key.forceActiveFocus()
            Qt.callLater(checkLanded)
        }
    }
    function checkLanded() {
        if (!landing || !settled || expanded) return
        landing = false
        if (islandHovered && !held) dwell.restart()
    }
    onSettledChanged: checkLanded()
    Connections {
        target: Motion
        function onReducedChanged() {
            if (Motion.reduced) {
                widthRun.complete(); heightRun.complete(); radiusRun.complete(); restRun.complete(); fieldRun.complete(); controlsRun.complete(); sessionRun.complete(); menuRun.complete()
                island.checkLanded()
            }
        }
    }
    Activity { name: "island.morph"; running: widthRun.running || heightRun.running || radiusRun.running }
    Activity { name: "island.fade"; running: restRun.running || fieldRun.running || controlsRun.running || sessionRun.running || menuRun.running }
    Timer { id: dwell; interval: 80; onTriggered: if (!island.held && !island.expanded && !island.landing && island.shows === "" && island.islandHovered && !island.restBusy) island.glance = true }
    Timer { id: grace; interval: 260; onTriggered: if (!island.islandHovered) island.glance = false }

    // Soft, small shadow cast straight down from the attached black band.
    Repeater {
        model: 4
        Rectangle {
            required property int index
            anchors.horizontalCenter: ground.horizontalCenter
            width: ground.width + (4 - index) * 2
            height: ground.height + (4 - index)
            radius: ground.radius + 4 - index
            topLeftRadius: 0; topRightRadius: 0
            color: Qt.alpha(Design.islandFill, 0.085) // scale: four nested falloff steps at the bezel
        }
    }
    Loader {
        id: trayLoader
        active: island.arranging
        anchors.horizontalCenter: ground.horizontalCenter
        y: ground.height + island.trayGap
        sourceComponent: ControlsTray { board: island.controlsPanel; host: island; maxWidth: island.controlsWidth }
        onItemChanged: if (island.controlsPanel) island.controlsPanel.tray = item
    }
    Rectangle {
        id: ground
        // DynamicIsland layerSizes: panel, notification (400 wide), osd (260 × capsule), the glance, then rest.
        readonly property real goalWidth: Math.min(island.width - 2 * island.brim, island.opened ? 560
            : island.sessionOpen ? island.sessionWidth
            : island.menuOpen ? Detail.menuWidth
            : island.controlsOpen ? (island.page !== "" ? island.pageWidth : island.controlsWidth)
            : island.shows === "notification" ? 400 : island.shows === "osd" ? 260
            : island.glance ? (island.player ? 620 : 420) : 632) // scale: upstream layer widths
        readonly property real goalHeight: island.opened ? island.openHeight
            : island.sessionOpen ? island.sessionHeight
            : island.menuOpen ? Detail.menu(island.menuEntries.length) + 8 // scale: the lip
            : island.controlsOpen ? (island.page !== "" ? island.pageHeight + 8 : island.controlsHeight) // scale: the lip
            : island.shows === "notification" ? 2 * island.toastPadding + (noticeLayer.item?.contentHeight ?? 54)
            : island.shows === "osd" ? FluidTokens.barHeight
            : island.glance ? 158 : FluidTokens.barHeight
        anchors.horizontalCenter: parent.horizontalCenter
        property real animatedWidth: Math.max(0, goalWidth)
        property real animatedHeight: goalHeight
        width: Motion.reduced ? Math.max(0, goalWidth) : animatedWidth
        height: Motion.reduced ? goalHeight : animatedHeight
        color: Design.islandFill
        // A module's card keeps the capsule's rounder corner (DynamicIsland: radiusLarge + 4 for a module).
        radius: island.expanded && !island.card ? FluidTokens.imageRadius : Math.min(height / 2, FluidTokens.cardRadius)
        topLeftRadius: 0; topRightRadius: 0
        Tween on animatedWidth { NumberAnimation { id: widthRun; duration: Motion.impastoMorph; easing.type: Motion.impastoEasing } }
        Tween on animatedHeight { NumberAnimation { id: heightRun; duration: Motion.impastoMorph; easing.type: Motion.impastoEasing } }
        Tween on radius { NumberAnimation { id: radiusRun; duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
        HoverHandler { id: pointer }
        Repeater {
            model: 2
            NotchFillet {
                required property int index
                mirrored: index === 0
                x: mirrored ? -width : ground.width
                width: island.brim; height: width; color: ground.color
            }
        }
        AbstractButton {
            id: key
            objectName: "fluidRestKey"
            anchors.fill: parent; enabled: !island.expanded
            focusPolicy: Qt.StrongFocus
            Accessible.name: qsTr("Open controls")
            background: Item {}
            onClicked: island.toggleControls()
            TapHandler {
                // DynamicIsland.summaryHeld: a click on the island itself holds the glance off until the pointer leaves it.
                onTapped: { island.held = restBand.middleHovered; island.toggleControls() }
                gesturePolicy: TapHandler.ReleaseWithinBounds
                cursorShape: Qt.PointingHandCursor
            }
            Keys.onRightPressed: island.glance = true
            Keys.onLeftPressed: island.glance = false
            Keys.onEscapePressed: island.glance = false
        }
        // Consume panel margins behind the field and results before the outside-dismiss area.
        MouseArea { anchors.fill: parent; enabled: island.expanded; acceptedButtons: Qt.AllButtons }
        Item {
            id: contents
            anchors.fill: parent; clip: true
            Item {
                anchors.centerIn: parent
                width: Math.min(parent.width, 632); height: FluidTokens.barHeight
                opacity: island.expanded || island.glance || island.shows !== "" ? 0 : 1
                visible: opacity > 0
                Tween on opacity { NumberAnimation { id: restRun; duration: Motion.impastoRestFade; easing.type: Motion.impastoEasing } }
                RestBand {
                    id: restBand
                    anchors.fill: parent; host: island.host; now: island.now
                    onTrayMenu: id => island.trayMenuRequested(id)
                    onOpen: what => island.activate(what)
                }
            }
            Loader {
                id: noticeLayer
                x: island.toastPadding; y: island.toastPadding
                width: Math.max(0, parent.width - 2 * island.toastPadding); height: Math.max(0, parent.height - 2 * island.toastPadding)
                active: island.shows === "notification"
                sourceComponent: NotificationLayer {
                    notification: island.event?.data ?? null
                    critical: island.event?.kind === "critical"
                    onAct: action => island.act(String(island.event?.data?.id ?? ""), action)
                    onDismiss: island.dismissNotice()
                }
            }
            Loader {
                x: island.osdPadding; width: Math.max(0, parent.width - 2 * island.osdPadding); height: parent.height
                active: island.shows === "osd"
                sourceComponent: OsdLayer { event: island.event?.data ?? ({}) }
            }
            Loader {
                anchors.fill: parent
                active: island.glance && !island.expanded && island.shows === ""
                sourceComponent: Glance { media: island.host.media; now: island.now }
            }
            Loader {
                id: detailPage
                objectName: "detailPage"
                active: island.controlsOpen && island.page !== ""
                x: Detail.padding; y: Detail.padding + 8 // scale: the lip
                width: Math.max(0, parent.width - 2 * Detail.padding); height: Math.max(0, parent.height - 2 * Detail.padding - 8)
                sourceComponent: island.page === "power" ? powerPage : island.page === "sound" ? soundPage
                    : island.page === "microphone" ? microphonePage : island.page === "wifi" ? wifiPage
                    : island.page === "bluetooth" ? bluetoothPage : island.page === "volume" ? volumeCard
                    : island.page === "battery" ? batteryCard : island.page === "notifications" ? notificationsCard
                    : island.page === "player" ? playerPanel : null
                // Escape leaves the island from a page too, as upstream (the back arrow returns to the board).
                Keys.onEscapePressed: island.controlsOpen = false
                onLoaded: item.forceActiveFocus()
            }
            Component { id: powerPage; PowerDetail { power: island.host.power; onBack: island.page = "" } }
            Component { id: soundPage; SoundDetail { audio: island.host.audio; onBack: island.page = ""; onPageRequested: page => island.page = page } }
            Component { id: microphonePage; MicrophoneDetail { audio: island.host.audio; onBack: island.page = "" } }
            Component {
                id: wifiPage
                NetworkDetail {
                    network: island.host.network; backable: !island.fromBand; onBack: island.page = ""; onPageRequested: page => island.page = page
                    onSettingsRequested: section => { island.controlsOpen = false; island.settingsRequested(section) }
                }
            }
            // A card brings no margins of its own: the page's are DynamicIsland's cardInset + the card's cardPadding.
            Component { id: volumeCard; VolumeCard { audio: island.host.audio } }
            Component { id: batteryCard; BatteryCard { power: island.host.power } }
            Component { id: notificationsCard; NotificationsCard { notifications: island.host.notifications; onOpened: island.controlsOpen = false } }
            Component { id: playerPanel; MediaPanel { media: island.host.media; lyrics: island.host.lyrics } }
            Component { id: bluetoothPage; BluetoothDetail { bluetooth: island.host.bluetooth; onBack: island.page = ""; onPageRequested: page => island.page = page } }
            Loader {
                id: controls
                active: island.controlsOpen && island.page === ""
                x: 20; y: 28; width: Math.max(0, parent.width - 40); height: Math.max(0, parent.height - 48) // scale: panelPadding and the lip, as the launcher
                opacity: island.controlsOpen ? 1 : 0
                Tween on opacity { NumberAnimation { id: controlsRun; duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
                sourceComponent: ControlsPanel {
                    host: island.host; core: island.core; now: island.now
                    onClosed: island.controlsOpen = false
                    onSettingsRequested: section => { island.controlsOpen = false; island.settingsRequested(section) }
                    onPageRequested: page => island.page = page
                }
            }
            Loader {
                id: trayMenu
                active: island.menuOpen
                x: 20; y: 28; width: Math.max(0, parent.width - 40); height: Math.max(0, parent.height - 48) // scale: panelPadding and the lip, as the launcher
                opacity: island.menuOpen ? 1 : 0
                Tween on opacity { NumberAnimation { id: menuRun; duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
                sourceComponent: TrayMenu {
                    entries: island.menuEntries
                    title: { const item = island.host.tray.items.find(i => i.id === island.menuItem); return item?.title || island.menuItem }
                    onClosed: island.menuClosed()
                    onChosen: entryId => island.menuChosen(entryId)
                }
            }
            Loader {
                id: session
                active: island.sessionOpen
                x: 20; y: 28; width: Math.max(0, parent.width - 40); height: Math.max(0, parent.height - 48) // scale: panelPadding and the lip, as the launcher
                opacity: island.sessionOpen ? 1 : 0
                Tween on opacity { NumberAnimation { id: sessionRun; duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
                sourceComponent: SessionPanel { onClosed: island.sessionClosed(); onChosen: action => island.sessionChosen(action) }
            }
            Loader {
                id: loader
                active: island.opened
                x: 20; y: 28; width: Math.max(0, parent.width - 40); height: Math.max(0, parent.height - 48)
                opacity: island.opened ? 1 : 0
                Tween on opacity { NumberAnimation { id: fieldRun; duration: Motion.impastoMedium; easing.type: Motion.impastoEasing } }
                sourceComponent: LauncherList {
                    core: island.core; apps: island.host.apps
                    clipboard: island.host.clipboard; engine: island.host.launcher
                    startText: island.launcherStart
                    onClose: island.opened = false
                }
            }
        }
        Rectangle {
            anchors.fill: parent; color: "transparent"; radius: ground.radius
            topLeftRadius: 0; topRightRadius: 0
            border.color: FluidTokens.widgetMuted
            border.width: key.enabled && Design.focused(key) ? 1 : 0
        }
    }
    // Bar.qml's hover card: a piece's name and value in a tab that grows down out of the band's lower edge, in its
    // colour, joined by two fillets and kept on its straight part. Only at rest, and no input of its own.
    Item {
        id: peek
        objectName: "peekCard"
        readonly property Item source: restBand.peekSource
        readonly property bool mine: !!source && !island.expanded && !island.glance && island.shows === ""
        readonly property int fillet: 10 // scale: Bar.qml peek.fillet
        readonly property real fullHeight: 30 // scale: Bar.qml peek.fullHeight
        property real anchorX: 0
        property string label: ""
        onMineChanged: if (mine) { anchorX = source.mapToItem(island, source.width / 2, 0).x; label = restBand.peekText }
        readonly property string liveText: restBand.peekText
        onLiveTextChanged: if (mine && liveText !== "") label = liveText
        readonly property real minX: ground.x + ground.radius + fillet
        readonly property real maxX: ground.x + ground.width - ground.radius - fillet - width
        x: maxX < minX ? anchorX - width / 2 : Math.max(minX, Math.min(maxX, anchorX - width / 2))
        y: ground.y + ground.height
        width: peekText.implicitWidth + 28 // scale: Bar.qml's 14 px either side
        height: mine ? fullHeight : 0
        visible: height > 0.5
        clip: true
        Tween on height { NumberAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoEasing } }
        Rectangle {
            width: parent.width; height: peek.fullHeight
            color: ground.color
            topLeftRadius: 0; topRightRadius: 0
            bottomLeftRadius: 12; bottomRightRadius: 12 // scale: Bar.qml's tab corners
        }
        Text {
            id: peekText
            anchors.horizontalCenter: parent.horizontalCenter
            y: (peek.fullHeight - height) / 2 - 1
            opacity: Math.min(1, peek.height / peek.fullHeight)
            text: peek.label
            font.family: FluidTokens.sans; font.pixelSize: 11; font.weight: Font.DemiBold // scale: Theme.fontSizeSmall
            font.features: { "tnum": 1 } // scale: tabular figures
            color: FluidTokens.widgetText
        }
    }
    Repeater {
        model: 2
        NotchFillet {
            required property int index
            mirrored: index === 0
            x: mirrored ? peek.x - width : peek.x + peek.width
            y: peek.y
            width: peek.fillet; height: Math.min(peek.fillet, peek.height)
            visible: peek.visible
            color: ground.color
        }
    }
}
