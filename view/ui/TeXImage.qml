import QtQuick

// A LaTeX formula (STUDENT_PLAN S2, Z243), drawn plainly until Astra styles it after P1–P4. The core renders it
// (`tex.render`, core/study/tex.py: MicroTeX, one at a time, cached by hash) in `color`, the palette's ink by default.
// Until the picture is ready, and whenever there is none (no core, no MicroTeX, an invalid or enormous formula), the
// source shows as it was typed in the mono face, one line, so the line around it never breaks.
//
//     TeXImage { core: shell.core; source: "\\int_0^1 x^2\\,dx" }
Item {
    id: root
    property var core: null  // a CoreClient; without one the source shows
    property string source: ""
    property int pixelSize: Design.body
    property color color: Design.ink
    // "ready" (the picture shows), "waiting", "empty", "failed" (with `reason`), "unavailable" (no core or MicroTeX).
    readonly property string phase: _phase
    readonly property string reason: _reason
    readonly property bool rendered: _phase === "ready" && picture.status !== Image.Error

    property string _phase: "waiting"
    property string _reason: ""
    property string _path: ""
    property real _width: 0
    property real _height: 0
    property int _asked: 0  // a newer request makes an older reply stale

    implicitWidth: rendered ? _width : fallback.implicitWidth
    implicitHeight: rendered ? _height : fallback.implicitHeight

    function render() {
        const asked = ++_asked;
        if (source.trim() === "") {
            _phase = "empty";
            _reason = "";
            return;
        }
        _phase = "waiting";
        if (!core) {
            _phase = "unavailable";
            return;
        }
        const size = Math.max(6, Math.min(200, pixelSize));
        core.request("tex.render", { source: source, size: size, color: String(color) }, (ok, reply) => {
            if (asked !== root._asked)
                return;
            if (ok && reply.state === "ready") {
                root._path = reply.path;
                root._width = reply.width;
                root._height = reply.height;
                root._reason = "";
                root._phase = "ready";
            } else {
                root._reason = ok ? (reply.reason ?? "") : (reply.code ?? "");
                root._phase = ok ? reply.state : "unavailable";  // a core that can't (unknown op, not connected)
            }
        });
    }
    function later() { Qt.callLater(render); }
    onSourceChanged: later()
    onPixelSizeChanged: later()
    onColorChanged: later()
    onCoreChanged: later()
    Component.onCompleted: render()
    Connections {
        target: root.core
        ignoreUnknownSignals: true
        function onConnectedChanged() { if (root.core.connected) root.later(); }
    }

    Image {
        id: picture
        objectName: "tex.picture"
        visible: root.rendered
        source: root._phase === "ready" ? "file://" + root._path : ""
        width: root._width
        height: root._height
        sourceSize: Qt.size(root._width, root._height)
        anchors.verticalCenter: parent.verticalCenter
        asynchronous: true
        cache: false
    }
    Text {
        id: fallback
        objectName: "tex.source"
        visible: !root.rendered
        width: Math.min(implicitWidth, root.width)
        anchors.verticalCenter: parent.verticalCenter
        text: root.source
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
        maximumLineCount: 1
        elide: Text.ElideRight
        color: root.color
        font.family: Design.mono
        font.pixelSize: root.pixelSize
    }
}
