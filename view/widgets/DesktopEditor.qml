pragma ComponentBehavior: Bound
import QtQuick
import qs.view.cues
import qs.view.ui
import qs.view.widgets.music
import "DesktopGrid.js" as Grid

// Edit widgets (Z46, Z86; Astra's tools/widget-editor-study, owner's picks 24 Nov: A · Chase in Angular,
// B · Margin in Fluid). One screen's desktop, scaled into the sheet with its 12 columns; each widget at its pose.
// A click (or Tab) chooses the widget to edit: the clock or the music widget (Z245). Chase: drag it to move it, the
// upper tab turns it, the lower-right tab changes its span. Margin: choose Move, Resize or Rotate in the side
// panel, then drag it or set the value on its ruler. Every change is saved through the core (widgets.place) a
// moment after it settles; Escape or Preview returns to the desktop.
FocusScope {
    id: root
    required property bool fluid
    required property string monitor
    required property size screenSize
    property var widgets: null
    property string wallpaper: ""
    // Placement follows the form (the owner's picks); a test may ask for the other.
    property bool margin: fluid
    signal placed(string widget, var pose)
    signal closed()
    signal showWidgets(bool on)
    readonly property bool shown: widgets?.shown !== false

    // The widgets the editor places, in Tab order: name shown on the handles, the face's height to width, the
    // pose before the core answers.
    readonly property var kinds: ({
        clock: { name: "Modern Clock", ratio: Grid.FACE_RATIO, fallback: { column: 2, span: 8, y: 0.42, angle: 0 } },
        music: { name: "Music", ratio: Grid.MUSIC_RATIO, fallback: { column: 4, span: 4, y: 0.71, angle: 0 } }
    })
    readonly property var order: ["clock", "music"]
    property string selected: "clock"
    readonly property string selectedName: kinds[selected].name
    readonly property real ratio: kinds[selected].ratio
    function saved(widget) {
        return widgets?.monitors?.[monitor]?.[widget] ?? widgets?.defaults?.[widget] ?? kinds[widget].fallback;
    }
    function boxOf(widget, p) {
        const r = Grid.rect(p, screenSize.width, screenSize.height, kinds[widget].ratio);
        return Qt.rect(r.x, r.y, r.width, r.height);
    }
    function select(widget) {
        if (widget === selected || gesture) return;
        if (commit.running) { commit.stop(); root.placed(selected, pose); }
        selected = widget;
        pose = savedPose;
    }
    readonly property var savedPose: saved(selected)
    readonly property int minSpan: widgets?.minSpan?.[selected] ?? 3
    property var pose: savedPose
    onSavedPoseChanged: if (!gesture && !commit.running) pose = savedPose
    property string tool: "Move"
    property string gesture: ""
    readonly property string activeTool: gesture || tool
    property var start: null
    property point origin

    // The study's palette and type (EditorStudy.qml), from the desktop's look (P4.1; today's values).
    readonly property DesktopLook look: DesktopLook { fluid: root.fluid }
    readonly property color stock: look.stock
    readonly property color paper: look.paper
    // The study's amber (Angular) and lilac (Fluid) follow the theme's accent; text on it stays readable.
    readonly property color signal: look.accent
    readonly property color signalInk: look.readable(signal)
    readonly property color quiet: look.quiet
    readonly property string sans: look.sans
    readonly property string mono: look.mono
    readonly property int titleSize: look.titleSize
    readonly property int wordSize: look.wordSize
    readonly property int fineSize: look.fineSize

    readonly property rect box: boxOf(selected, pose)
    // Z247: the selection glides to each snapped place, size and angle (and over to the other widget when it is
    // chosen), landing with weight; the pose, and what is saved, change at once.
    Glide { id: glideX; target: root.box.x; pixels: 1; fluid: root.fluid; name: "editor.x"; scope: selection }
    Glide { id: glideY; target: root.box.y; pixels: 1; fluid: root.fluid; name: "editor.y"; scope: selection }
    Glide { id: glideW; target: root.box.width; pixels: 1; fluid: root.fluid; name: "editor.width"; scope: selection }
    Glide { id: glideH; target: root.box.height; pixels: 1; fluid: root.fluid; name: "editor.height"; scope: selection }
    Glide { id: glideTurn; target: root.pose.angle; pixels: root.box.width * Math.PI / 360; fluid: root.fluid; name: "editor.turn"; scope: selection }

    function change(next) {
        pose = next;
        commit.restart();
    }
    function bearing(point, centre) {
        return Math.atan2(point.y - centre.y, point.x - centre.x) * 180 / Math.PI;
    }
    function begin(kind, point) {
        tool = kind;
        start = Object.assign({}, pose);
        origin = point;
        gesture = kind;
    }
    function track(point) {
        if (!gesture) return;
        const dx = point.x - origin.x, dy = point.y - origin.y;
        if (gesture === "Move") {
            change(Grid.moved(start, dx, dy, screenSize.width, screenSize.height, minSpan, ratio));
        } else if (gesture === "Resize") {
            const rad = start.angle * Math.PI / 180;
            change(Grid.resized(start, dx * Math.cos(rad) + dy * Math.sin(rad), screenSize.width, minSpan));
        } else {
            const r = Grid.rect(start, screenSize.width, screenSize.height, ratio);
            const centre = Qt.point(r.x + r.width / 2, r.y + r.height / 2);
            change(Grid.turned(start, bearing(point, centre) - bearing(origin, centre)));
        }
    }
    function end() {
        gesture = "";
        commit.stop();
        root.placed(selected, pose);
    }

    Timer { id: commit; interval: 250; onTriggered: root.placed(root.selected, root.pose) }

    focus: true
    Keys.onEscapePressed: root.closed()
    function selectNext() { select(order[(order.indexOf(selected) + 1) % order.length]); }
    Keys.onTabPressed: selectNext()

    component Words: Text {
        font.family: root.sans
        font.pixelSize: root.wordSize
        color: root.paper
    }
    component Fine: Words {
        font.family: root.fluid ? root.sans : root.mono
        font.pixelSize: root.fineSize
        color: root.quiet
    }
    component DragSurface: MouseArea {
        id: hit
        required property string kind
        cursorShape: kind === "Rotate" ? Qt.CrossCursor : kind === "Resize" ? Qt.SizeFDiagCursor
                    : pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        function point(event) { return mapToItem(desk, event.x, event.y); }
        onPressed: event => root.begin(kind, point(event))
        onPositionChanged: event => { if (pressed) root.track(point(event)); }
        onReleased: event => { root.track(point(event)); root.end(); }
        onCanceled: root.end()
    }

    Rectangle {
        id: sheet
        anchors.fill: parent
        color: root.stock

        Item {
            id: header
            width: parent.width; height: 74
            Words {
                x: 32; anchors.verticalCenter: parent.verticalCenter
                text: "Edit widgets"
                font.pixelSize: root.titleSize; font.weight: Font.DemiBold
            }
            Fine {
                objectName: "editorContext"
                x: 245; anchors.verticalCenter: parent.verticalCenter
                text: root.monitor + "   /   " + (root.widgets?.layout ?? "Default")
            }
            Rectangle {
                id: showToggle
                objectName: "editorShowToggle"
                width: toggleLabel.implicitWidth + 36; height: 38
                radius: root.fluid ? 19 : 0
                anchors.right: done.left; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter
                color: "transparent"
                border.width: 1
                border.color: root.shown ? root.paper : root.signal
                Accessible.role: Accessible.Button
                Accessible.name: toggleLabel.text
                Accessible.onPressAction: root.showWidgets(!root.shown)
                Words { id: toggleLabel; anchors.centerIn: parent; text: root.shown ? "Hide widgets" : "Show widgets"; color: root.shown ? root.paper : root.signal }
                TapHandler { onTapped: root.showWidgets(!root.shown) }
            }
            Rectangle {
                id: done
                objectName: "editorDone"
                width: doneLabel.implicitWidth + 36; height: 38
                radius: root.fluid ? 19 : 0
                anchors.right: parent.right; anchors.rightMargin: 28; anchors.verticalCenter: parent.verticalCenter
                color: root.paper
                Accessible.role: Accessible.Button
                Accessible.name: doneLabel.text
                Accessible.onPressAction: root.closed()
                Words { id: doneLabel; anchors.centerIn: parent; text: "Preview"; color: root.stock; font.weight: Font.DemiBold }
                TapHandler { onTapped: root.closed() }
            }
        }

        Item {
            id: viewport
            y: header.height; height: sheet.height - y
            width: sheet.width - (marginPanel.active ? marginPanel.width : 0)
            clip: true
            Item {
                id: desk
                objectName: "editorDesk"
                width: root.screenSize.width; height: root.screenSize.height
                anchors.centerIn: parent
                scale: Math.min((viewport.width - 48) / width, (viewport.height - 48) / height)
                clip: true
                Rectangle { anchors.fill: parent; color: root.look.desk }
                FadeImage {
                    anchors.fill: parent
                    visible: root.wallpaper !== ""
                    source: root.wallpaper ? "file://" + root.wallpaper : ""
                    sourceSize.width: 1280
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                // Twelve columns belong to the display; the top rule marks the clock's span, even while it turns.
                Repeater {
                    model: 13
                    Item {
                        id: columnLine
                        required property int index
                        x: Grid.MARGIN + index * Grid.pitch(root.screenSize.width) - (index === 12 ? Grid.metrics(root.screenSize.width).gutter : 0)
                        height: desk.height; width: 1
                        Rectangle { y: 27; width: 1; height: parent.height - y; color: root.look.guide; opacity: .18 }
                        Rectangle { y: 18; width: 1; height: 9; color: root.look.tick }
                        Fine {
                            visible: columnLine.index < 12
                            x: 5; y: 7; text: String(columnLine.index + 1).padStart(2, "0")
                            color: root.look.pin
                        }
                    }
                }
                Rectangle {
                    objectName: "spanRule"
                    x: glideX.value; y: 25; width: glideW.value; height: 3
                    color: root.look.frame
                }
                // The widget not being edited: at its saved pose, dimmed; a click chooses it.
                Item {
                    readonly property string widget: root.selected === "clock" ? "music" : "clock"
                    readonly property rect at: root.boxOf(widget, root.saved(widget))
                    objectName: widget === "music" ? "editorMusic" : "editorClock"
                    x: at.x; y: at.y; width: at.width; height: at.height
                    rotation: root.saved(widget).angle
                    opacity: (root.shown ? 1 : 0.35) * 0.55
                    Loader { anchors.fill: parent; sourceComponent: parent.widget === "music" ? musicPreview : clockPreview }
                    TapHandler { onTapped: root.select(parent.widget) }
                }
                Item {
                    id: selection
                    objectName: root.selected === "music" ? "editorMusic" : "editorClock"
                    x: glideX.value; y: glideY.value; width: glideW.value; height: glideH.value
                    rotation: glideTurn.value
                    opacity: root.shown ? 1 : 0.35  // hidden on the desktop; still placeable here
                    Loader { anchors.fill: parent; sourceComponent: root.selected === "music" ? musicPreview : clockPreview }
                    DragSurface { objectName: "moveArea"; anchors.fill: parent; kind: root.margin ? root.tool : "Move" }
                    // Registration marks show the actual rotated bounds.
                    Repeater {
                        model: 4
                        Item {
                            required property int index
                            x: index % 2 ? selection.width : 0
                            y: index >= 2 ? selection.height : 0
                            Rectangle { x: parent.index % 2 ? -17 : 0; width: 17; height: 2; color: root.look.corner }
                            Rectangle { y: parent.index >= 2 ? -17 : 0; width: 2; height: 17; color: root.look.corner }
                        }
                    }
                    Loader {
                        anchors.fill: parent
                        active: !root.margin
                        sourceComponent: ChaseHandles {
                            id: handles
                            name: root.selectedName
                            angle: root.pose.angle; span: root.pose.span
                            fluid: root.fluid; stock: root.stock; paper: root.paper
                            signal: root.signal; signalInk: root.signalInk
                            labelFamily: root.fluid ? root.sans : root.mono
                            DragSurface { parent: handles.rotationTarget; objectName: "turnHandle"; anchors.fill: parent; kind: "Rotate" }
                            DragSurface { parent: handles.resizeTarget; objectName: "spanHandle"; anchors.fill: parent; kind: "Resize" }
                        }
                    }
                }
            }
        }

        Loader {
            id: marginPanel
            anchors.right: parent.right; y: header.height; height: viewport.height
            active: root.margin
            sourceComponent: MarginPanel {
                objectName: "marginPanel"
                fluid: root.fluid; stock: root.stock; paper: root.paper; signal: root.signal
                sans: root.sans; labelFamily: root.fluid ? root.sans : root.mono
                name: root.selectedName
                tool: root.tool; activeTool: root.activeTool
                column: root.pose.column; span: root.pose.span; angle: root.pose.angle
                minimum: tool === "Rotate" ? -180 : tool === "Move" ? 1 : root.minSpan
                maximum: tool === "Rotate" ? 180 : tool === "Move" ? 13 - root.pose.span : 12 - root.pose.column
                onToolRequested: value => root.tool = value
                onValueRequested: value => {
                    const next = Object.assign({}, root.pose);
                    if (tool === "Rotate") next.angle = value;
                    else if (tool === "Move") next.column = value - 1;
                    else next.span = value;
                    root.change(next);
                }
            }
        }
    }

    Component {
        id: clockPreview
        DesktopClock { fluid: root.fluid; face: root.widgets?.face ?? ({}) }
    }
    // The music widget's face with no player (what it shows before a track), scaled like the desktop's.
    Component {
        id: musicPreview
        Item {
            MusicFace {
                width: 684; height: 285
                scale: parent.width / 684
                transformOrigin: Item.TopLeft
                available: false; playing: false; hasCover: false; artUrl: ""
                title: ""; artist: ""; lines: []; cuePosition: 0; elapsed: 0; duration: 0; spectrum: [] // scale: a track length (none), not a motion
            }
        }
    }
}
