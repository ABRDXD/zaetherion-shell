pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.view.cues
import qs.view.shell
import qs.view.ui

// Desktop widgets on every screen (Z46, Z85, SURFACES §7). A screen's layer exists only while its active
// workspace has no window: a window arriving destroys the clock and its surface; the last one leaving rebuilds
// it at the pose the core keeps for that monitor (core/widgets.py).
Scope {
    id: root
    property bool wanted: true
    // A WorkspacesDomain: workspaces [{id, monitor, active, windowCount}].
    property var workspaces: null
    property var core: null
    // The host's wallpaper domain: a screen that shows its own picture (DMS per-screen) inks against that one.
    property var hostWallpaper: null
    // The host's media and lyrics domains, for the music widget (Z245); without them it never shows.
    property var hostMedia: null
    property var hostLyrics: null
    // Desktop notes' entries for the Angular face. shortcut: nothing feeds it live yet (null hides the widget);
    // S1's vault (Claude B, unmerged) hooks in here.
    property var notes: null
    // The whole host, for Fluid's Impasto widget board (Z246), which reads power, system and network too.
    property var host: null
    signal musicShown()
    function wallpaperFor(monitor) {
        return root.hostWallpaper?.byScreen?.[monitor] || (root.core?.wallpaperData?.applied ?? "");
    }
    // Tests: the same stage in a plain window per screen (layer shell needs a compositor).
    property bool fixture: false
    // Each screen's DesktopStage while it exists, for the editor and the login.
    readonly property var stages: Array.from(variants.instances).map(slot => slot.stage).filter(Boolean)
    // Each playing login (LoginSequence), for tests.
    function loginSequences() { return Array.from(variants.instances).map(slot => slot.login).filter(Boolean); }
    // Each open desktop menu or editor (DesktopSheet), for tests.
    readonly property var sheets: Array.from(variants.instances).map(slot => slot.sheet).filter(Boolean)
    // Wallpaper, Theme and Settings from the desktop menu: the shell opens its Settings at that section.
    signal openSettings(string section)

    // The login (Z55, Angular only; Fluid has no approved login yet). tools/session-start leaves a one-time marker in
    // the runtime folder ("login"); the first view after login plays on the focused screen and marks it "played".
    // Reduced motion lands at once (no sequence). Tests set `arrival` themselves.
    property var arrival: null         // the screen the login plays on, null when none
    property bool arrivalChecked: fixture
    readonly property string focusedScreen: root.workspaces?.focusedScreen ?? ""
    // Where a login plays: the focused screen, in Angular, with motion on; null when it doesn't.
    function arrivalFor(loggedIn) {
        if (!loggedIn || Design.fluid || Motion.reduced) return null;
        return Quickshell.screens.find(screen => screen.name === root.focusedScreen) ?? Quickshell.screens[0] ?? null;
    }
    // Read, then marked "played", so a view restart or a live restart finds nothing to play (no process needed).
    FileView {
        path: root.wanted && !root.fixture ? (Quickshell.env("XDG_RUNTIME_DIR") ?? "") + "/zaetherion/arrival" : ""
        printErrors: false
        onLoaded: {
            const login = text().trim() === "login";
            if (login) setText("played\n");
            root.arrival = root.arrivalFor(login);
            root.arrivalChecked = true;
        }
        onLoadFailed: root.arrivalChecked = true  // no marker: no login to play
    }

    // DMS's or Impasto's own frontend (Z240, Z249), through FART's own commands (the view starts no process of its own).
    // A fixture only records it.
    property var frontendSwitches: []
    function switchFrontend(target) {
        if (root.fixture) { root.frontendSwitches = root.frontendSwitches.concat([target]); return; }
        FartCommands.switchFrontend(target);
    }
    function show(on) {
        root.core?.request("widgets.show", { on: on },
                           (ok, result) => { if (!ok) console.warn("widgets.show: " + (result?.message ?? "failed")); });
    }
    // The Fluid dock on or off (Z254); Docks follows the core's dock topic.
    function showDock(on) {
        root.core?.request("dock.show", { on: on },
                           (ok, result) => { if (!ok) console.warn("dock.show: " + (result?.message ?? "failed")); });
    }
    function place(monitor, widget, pose) {
        root.core?.request("widgets.place", { monitor: monitor, widget: widget, column: pose.column, span: pose.span, y: pose.y, angle: pose.angle },
                           (ok, result) => { if (!ok) console.warn("widgets.place: " + (result?.message ?? "failed")); });
    }

    function lockStages() {
        return Array.from(variants.instances).filter(slot => slot.empty && !slot.arriving && !slot.sheet && slot.stage)
            .map(slot => slot.stage)
    }

    function occupied(monitor) {
        const spaces = root.workspaces?.workspaces ?? [];
        const shown = spaces.find(space => space.monitor === monitor && space.active);
        return (shown?.windowCount ?? 0) > 0;
    }

    Variants {
        id: variants
        model: root.wanted ? Quickshell.screens : []
        Scope {
            id: slot
            required property var modelData
            readonly property string monitor: modelData?.name ?? ""
            readonly property string wallpaper: root.wallpaperFor(slot.monitor)
            readonly property bool empty: !root.occupied(monitor)
            // The desk's clock comes when the desk empties and folds away when a window arrives, lingering about
            // 200 ms (Motion.settle) so it leaves rather than vanishes (Z232, amends Z85; audit F1). Its layer
            // stays alive until the fold ends. In the motion language (Z247, carry) the desk rises into place when the
            // last window leaves, lands with weight, and sinks back the way it came when one arrives.
            Appear {
                id: deskIn
                shown: slot.empty
                name: "desktop.clock"
                exit: Motion.settle
                distance: 40  // scale: the desk rises further than a notice, open for Astra to retune
            }
            readonly property bool arriving: root.arrival !== null && root.arrival === slot.modelData
            readonly property var stage: layer.item?.stage ?? fixtureLayer.item?.stage ?? null
            readonly property var sheet: overlay.item?.sheet ?? fixtureOverlay.item?.sheet ?? null
            property string sheetMode: ""  // "", "menu" or "edit"
            property point sheetAt
            // The menu and editor come and go through the appear part (audit F4: they popped). The overlay stays
            // alive while they leave; a sheet made already open would start at its end, so the cue lives here.
            Appear { id: sheetIn; shown: slot.sheetMode !== ""; name: "desktop.sheet" }
            Connections {
                target: slot.stage
                function onMenuRequested(at) {
                    slot.sheetAt = at;
                    slot.sheetMode = "menu";
                    // Asked again while the last one leaves: the same sheet, at the new place.
                    if (slot.sheet) slot.dress(slot.sheet);
                }
            }
            Connections {
                target: slot.sheet
                function onDismissed() { slot.sheetMode = ""; }
                function onOpenSettings(section) { root.openSettings(section); }
                function onPlaced(widget, pose) { root.place(slot.monitor, widget, pose); }
                function onShowWidgets(on) { root.show(on); }
                function onShowDock(on) { root.showDock(on); }
                function onSwitchFrontend(target) { root.switchFrontend(target); }
            }
            function dress(sheet) {
                sheet.mode = slot.sheetMode;
                sheet.at = slot.sheetAt;
                sheet.presence = Qt.binding(() => sheetIn.value);
                sheet.widgets = Qt.binding(() => root.core?.widgetsData ?? null);
                sheet.dock = Qt.binding(() => root.core?.dockData ?? null);
                sheet.wallpaper = Qt.binding(() => slot.wallpaper);
            }
            readonly property var login: loginLayer.item?.sequence ?? fixtureLogin.item?.sequence ?? null
            // Never hold the clock back for good: a login that hasn't landed 3 s after it began (it takes 1.5 s; a
            // window that failed to load never would) is let go.
            Timer {
                running: slot.arriving
                interval: 3000
                onTriggered: { console.warn("login did not land; showing the desktop"); root.arrival = null; }
            }
            function dressLogin(sequence) {
                sequence.clockRect = Qt.binding(() => slot.stage?.clockRect ?? Qt.rect(0, 0, 0, 0));
                sequence.angle = Qt.binding(() => slot.stage?.pose.angle ?? 0);
                // Widgets off: nothing to dock into, so the login lands as on a busy desktop.
                sequence.occupied = Qt.binding(() => !slot.empty || root.core?.widgetsData?.shown === false);
                sequence.face = root.core?.widgetsData?.face ?? ({});
                sequence.finished.connect(() => root.arrival = null);
                sequence.forceActiveFocus();
                sequence.start();
            }
            LazyLoader {
                id: loginLayer
                active: slot.arriving && !root.fixture
                source: Qt.resolvedUrl("LoginOverlay.qml")
                onItemChanged: if (item) { item.screen = slot.modelData; slot.dressLogin(item.sequence); }
            }
            LazyLoader {
                id: fixtureLogin
                active: slot.arriving && root.fixture
                onItemChanged: if (item) slot.dressLogin(item.sequence)
                FloatingWindow {
                    readonly property alias sequence: fixtureSequence
                    screen: slot.modelData
                    implicitWidth: slot.modelData?.width ?? 1920
                    implicitHeight: slot.modelData?.height ?? 1080
                    color: "transparent"
                    LoginSequence {
                        id: fixtureSequence
                        anchors.fill: parent
                        clockRect: Qt.rect(0, 0, 780, 209)
                        Keys.onPressed: event => { event.accepted = true; fixtureSequence.skip(); }
                    }
                }
            }
            LazyLoader {
                id: overlay
                active: sheetIn.present && !root.fixture
                source: Qt.resolvedUrl("DesktopOverlay.qml")
                onItemChanged: if (item) { item.screen = slot.modelData; slot.dress(item.sheet); }
            }
            LazyLoader {
                id: fixtureOverlay
                active: sheetIn.present && root.fixture
                onItemChanged: if (item) slot.dress(item.sheet)
                FloatingWindow {
                    readonly property alias sheet: fixtureSheet
                    screen: slot.modelData
                    implicitWidth: slot.modelData?.width ?? 1920
                    implicitHeight: slot.modelData?.height ?? 1080
                    color: "transparent"
                    DesktopSheet { id: fixtureSheet; anchors.fill: parent; monitor: slot.monitor }
                }
            }
            // By URL, so Qt's offscreen tests (no layer shell) never load the type.
            LazyLoader {
                id: layer
                active: deskIn.present && !root.fixture
                source: Qt.resolvedUrl("DesktopLayer.qml")
                onItemChanged: if (item) {
                    item.screen = slot.modelData;
                    item.stage.presence = Qt.binding(() => deskIn.value);
                    item.stage.arrival = deskIn.shift;
                    item.widgets = Qt.binding(() => root.core?.widgetsData ?? null);
                    item.stage.wallpaper = Qt.binding(() => slot.wallpaper);
                    item.stage.media = Qt.binding(() => root.hostMedia);
                    item.stage.lyrics = Qt.binding(() => root.hostLyrics);
                    item.stage.host = Qt.binding(() => root.host);
                    item.stage.notes = Qt.binding(() => root.notes);
                    item.stage.musicShown.connect(root.musicShown);
                    item.stage.clockHidden = Qt.binding(() => slot.arriving || !root.arrivalChecked);
                }
            }
            LazyLoader {
                id: fixtureLayer
                active: deskIn.present && root.fixture
                FloatingWindow {
                    readonly property alias stage: fixtureStage
                    screen: slot.modelData
                    implicitWidth: slot.modelData?.width ?? 1920
                    implicitHeight: slot.modelData?.height ?? 1080
                    color: "#16191e"
                    DesktopStage {
                        id: fixtureStage
                        anchors.fill: parent
                        widgets: root.core?.widgetsData ?? null
                        wallpaper: slot.wallpaper
                        media: root.hostMedia
                        lyrics: root.hostLyrics
                        host: root.host
                        notes: root.notes
                        monitor: slot.monitor
                        clockHidden: slot.arriving
                        presence: deskIn.value
                        arrival: deskIn.shift
                    }
                }
            }
        }
    }
}
