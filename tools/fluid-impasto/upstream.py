"""Render pinned, unmodified Impasto faces against inert fixture services."""
from pathlib import Path
import shutil
import subprocess

REVISION = "311b808afaef4f5eb729fbbd4df8ed7e1db77bdb"
PREFIX = "home/.config/quickshell/"


def prepare(bundle, checkout, root):
    # Read blobs by commit, regardless of local branch, edits or hooks.
    def original(file):
        return subprocess.check_output(["git", "-C", checkout, "show", REVISION + ":" + PREFIX + file])

    ref = bundle/"original"
    files = ["bar/island/LauncherPanel", "desktop/faces/WidgetFace",
             "desktop/faces/analogue/MediaFace", "desktop/faces/analogue/Record",
             "desktop/faces/analogue/Instrument", "components/IconButton", "components/UsageBar"]
    for name in files:
        file = name+".qml"
        target = ref/file
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(original(file))

    def singleton(folder, name, body):
        directory = ref/folder
        directory.mkdir(exist_ok=True)
        (directory/(name+".qml")).write_text("pragma Singleton\nimport QtQuick\nimport Quickshell\n"
            "import qs.view.fluid\nimport qs.view.ui\nSingleton {\n"+body+"\n}\n")
        with (directory/"qmldir").open("a") as output:
            output.write(f"singleton {name} 1.0 {name}.qml\n")

    singleton("theme","Theme", """
    readonly property color island: Design.islandFill
    readonly property color text: FluidTokens.widgetText
    readonly property color textMuted: FluidTokens.widgetMuted
    readonly property color accent: Design.accent
    readonly property color accentText: Design.onAccent
    readonly property color green: Design.success
    readonly property color yellow: Design.warning
    readonly property color blue: Design.accent
    readonly property string fontFamily: FluidTokens.sans
    readonly property string fontMono: FluidTokens.iconFamily
    readonly property int fontSizeLabel: 10
    readonly property int fontSizeSmall: 11
    readonly property int fontSizeRegular: 13
    readonly property int fontSizeLarge: 16
    readonly property int fontSizeWidget: 30
    readonly property int fontSizeDisplay: 68
    readonly property int durationFast: 140
    readonly property int durationMedium: 200
    readonly property int easing: Easing.OutCubic
    readonly property int radiusSmall: 8
    readonly property real pictureCorner: 0.22
    readonly property bool lively: false
    function surfaceHoverIn(window) { return Design.hover }
    function borderIn(window) { return Design.line }
    function appIcon(name) { return name }
    """)
    singleton("theme","Tr","function t(word) { return word }")
    singleton("services","DesktopService","function inkFor(row) { return FluidTokens.widgetInk }")
    singleton("services","MediaService", """
    property var player: null
    property real progress: 0
    readonly property bool available: !!player
    readonly property bool playing: !!player?.playing
    readonly property string title: player?.title || ""
    readonly property string artist: player?.artist || ""
    readonly property string album: ""
    readonly property string identity: ""
    readonly property string artUrl: player?.artUrl || ""
    function toggle() {} function next() {} function previous() {}
    """)
    singleton("services","LauncherService", """
    property string query: ""
    property var entries: []
    readonly property var results: entries.filter(row => row.name.toLowerCase().includes(query.toLowerCase()))
    readonly property var favourites: []
    readonly property var letters: []
    readonly property bool indexed: false
    readonly property bool showsStrip: false
    readonly property int fieldHeight: 34
    readonly property int rowHeight: 48
    readonly property int rowSpacing: 2
    readonly property int emojiCell: 52
    readonly property int emojiColumns: 10
    readonly property int gap: 12
    readonly property int stripHeight: 30
    function modeFor(query) { return { id:"apps", icon:"󰍉", empty:"No matching results" } }
    function refresh() {} function activate(entry) {}
    function letterOf(s) { return s.slice(0,1) }
    """)
    singleton("services","EmojiService", """
    property bool fresh: false
    property string group: ""
    property var groups: []
    property int tone: 0
    property var toneMarks: [""]
    function load() {} function stepGroup(by) {} function stepTone() {}
    """)
    singleton("services","HyprlandService","function loadClients() {}")
    singleton("services","ClipboardService","function forget(id) {}")

    # Only the temporary comparison bundle changes. The scene shares layout and
    # data so differences in these upstream components remain easy to spot.
    (bundle/"view").unlink()
    shutil.copytree(root/"view", bundle/"view")
    directory = bundle/"view/fluid/impasto"
    relative = "../../../original/"
    def wrap(file, imports, body):
        (directory/(file+".qml")).write_text("import QtQuick\n"+imports+"\n"+body+"\n")

    wrap("WidgetFace", f'import "{relative}desktop/faces" as Original', "Original.WidgetFace {}")
    wrap("MusicCard", f'import "{relative}desktop/faces/analogue" as Original\n'
         f'import "{relative}services" as Reference\nimport qs.view.contract', """
    Original.MediaFace {
        id: root
        required property MediaDomain media
        family: "4x2"
        Binding { target: Reference.MediaService; property: "player"; value: root.media.active }
        Binding { target: Reference.MediaService; property: "progress"; value: root.media.position / (root.media.active?.length || 1) }
    }""")
    wrap("LauncherList", f'import "{relative}bar/island" as Original\n'
         f'import "{relative}services" as Reference', """
    Original.LauncherPanel {
        property var core
        property var apps
        property var clipboard
        property var engine
        signal close()
        onClosed: close()
        Component.onCompleted: core.request("launcher.query",{text:""}, (ok, reply) => {
            Reference.LauncherService.entries = reply.rows.map(r => Object.assign({subtitle:r.description, icon:""}, r))
        })
    }""")

    reference_island(bundle, ref, original, singleton, directory)


def reference_island(bundle, ref, original, singleton, directory):
    """Run the original morph and layer arbitration; the omitted panel routes stay inert."""
    import re

    dynamic = original("bar/widgets/DynamicIsland.qml").decode()
    target = ref/"bar/widgets/DynamicIsland.qml"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(dynamic)
    (ref/"bar/island/IslandState.qml").write_bytes(original("bar/island/IslandState.qml"))
    # An import of a folder needs one type in it; the island names none of its modules.
    (ref/"bar/modules").mkdir(exist_ok=True)
    (ref/"bar/modules/Unused.qml").write_text("import QtQuick\nItem {}\n")

    # QML validates every inline Component at compile time, even the never-opened
    # ones. Supply only their outer interfaces, without invoking any host helpers.
    unused = re.findall(r'\n        (\w+(?:Panel|Detail|Layer|Face|Summary)) \{', dynamic)
    interface = """
    signal closed(); signal back(); signal done(); signal panelRequested(string panel)
    signal pageRequested(string panel); signal settingsRequested()
    property string page; property string moduleId; property string icon
    property string label; property real progress
    """
    for name in set(unused) - {"LauncherPanel"}:
        (ref/f"bar/island/{name}.qml").write_text("import QtQuick\nItem {"+interface+"}")
    (ref/"components/GlassSheen.qml").write_text("import QtQuick\nItem { property var shape; property bool edges }")
    singleton("services", "FixtureService", "property var host; property date now")
    (ref/"bar/island/IslandRest.qml").write_text('''import QtQuick
import qs.view.fluid.impasto
import "../../services"
Item {
    property bool busy: false
    RestBand { anchors.fill: parent; host: FixtureService.host; now: FixtureService.now }
}
''')

    def extend(folder, name, body):
        path = ref/f"{folder}/{name}.qml"
        if path.exists():
            text = path.read_text().rstrip()
            path.write_text(text[:-1]+body+"\n}\n")
        else:
            singleton(folder, name, body)

    extend("theme","Theme", """
    readonly property int durationMorph: 380
    readonly property int barTopMargin: 8
    readonly property int capsuleHeight: 32
    readonly property int radiusLarge: 18
    readonly property int segmentHeight: 30
    readonly property int panelPadding: 20
    readonly property int cardInset: 20
    readonly property int detailGap: 12
    readonly property bool solid: true
    readonly property bool glass: false
    readonly property color islandGround: island
    readonly property color islandGroundLit: island
    readonly property color islandSurface: island
    readonly property color islandSurfaceHover: island
    readonly property color islandRim: Design.line
    """)
    extend("services","LauncherService","property int panelWidth: 560; property int panelHeight: 520")
    extend("services","HyprlandService","property int overviewRows: 1; property int overviewRowsShown: 1; property var overviewPads: []; property int overviewRowHeight: 0; property int overviewColumns: 1")
    singleton("services","SettingsService","property bool notched: true; property bool islandSummary: false")
    singleton("services","ModuleService", """
    property int restWidth: 632; property int summaryWidth: 620; property int summaryHeight: 150
    property string openId: ""; function openSize(id) { return {width:200,height:100} }
    signal panelRequested(string panel)
    """)
    singleton("services","OsdService","signal requested(string icon, string label, real progress)")
    singleton("services","NotificationService","property bool active: false; function dismiss() {}\nproperty int toastWidth; property int toastHeight; property int toastPadding")
    singleton("services","NotesService",'property string opened: ""; function entry(id) { return null } function paperOf(tint) { return "black" }\n property int panelWidth; property int panelHeight')
    singleton("services","GamesService","property string playing; property int shelfWidth; property int shelfHeight")
    singleton("services","PetService","property var family: []")
    singleton("services","ShortcutService","property int sheetWidth; property int sheetHeight")
    singleton("services","TrayService","property int menuWidth; property int menuHeight")
    for domain in ("Audio","Brightness","Camera","Controls","Packages","Recorder","Servers","Sunset","System","Tasks"):
        singleton("services", domain+"Service", "property int panelWidth; property int panelHeight; property int microphoneHeight")

    # The October band is the outside edge measured in the screenshot. Give the
    # original morph that rest extent directly; upstream Bar normally adds side slots.
    (directory/"Island.qml").write_text('''import QtQuick
import qs.core.client
import qs.view.contract
import qs.view.fluid
import "../../../original/bar/widgets" as Original
import "../../../original/services" as Reference
FocusScope {
    id: root
    required property HostAdapter host
    required property CoreClient core
    required property date now
    property bool opened: false
    implicitHeight: native.height
    onOpenedChanged: if (opened) native.open("launcher"); else native.close()
    Connections { target: root.host.keybinds; function onAppsPressed() { root.opened = !root.opened } }
    Component.onCompleted: {
        Reference.FixtureService.host = host; Reference.FixtureService.now = now
        core.request("launcher.query",{text:""}, (ok, reply) => {
            Reference.LauncherService.entries = reply.rows.map(r => Object.assign({subtitle:r.description,icon:""},r))
        })
    }
    Original.DynamicIsland {
        id: native
        anchors.horizontalCenter: parent.horizontalCenter
        roomForPanel: root.width - 24
        hosted: true
        onExpandedChanged: root.opened = expanded
    }
    NotchFillet { anchors.right: native.left; mirrored: true }
    NotchFillet { anchors.left: native.right }
}
''')
