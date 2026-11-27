import QtQuick
import Quickshell
import qs.view.ui as UI

// TeXImage (STUDENT_PLAN S2), offscreen, against a stand-in core: the picture shows once `tex.render` answers ready;
// without a core, on a failure and while waiting the source shows as typed (mono, not upper-cased) on one line; a
// stale answer never wins; an empty formula takes no room; and a failed formula inside Devanagari text keeps the line.
Scope {
    id: root
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail ?? {})); }
    function after(ms, fn) {
        const timer = Qt.createQmlObject("import QtQuick; Timer {}", root);
        timer.interval = ms;
        timer.triggered.connect(() => { timer.destroy(); fn(); });
        timer.start();
    }
    readonly property string svg: String(Qt.resolvedUrl("tools/cuetest/tex-fixture.svg")).replace("file://", "")
    // A core that answers by source: "ok…" ready, "bad…" failed, "slow…" only when told; everything is recorded.
    QtObject {
        id: fakeCore
        property bool connected: true
        property var asked: []
        property var held: []
        function request(op, args, callback) {
            asked = asked.concat([{ op: op, args: args }]);
            if (args.source.startsWith("slow")) { held = held.concat([callback]); return; }
            if (args.source.startsWith("ok")) callback(true, { state: "ready", path: root.svg, width: 80, height: 40 });
            else callback(true, { state: "failed", reason: "invalid" });
        }
    }
    FloatingWindow {
        implicitWidth: 600; implicitHeight: 300; visible: true; color: "#000000"
        Column {
            spacing: 4
            UI.TeXImage { id: bare; source: "\\frac{a}{b}" }
            UI.TeXImage { id: good; core: fakeCore; source: "ok \\int_0^1 x^2\\,dx"; color: "#e0e0e0" }
            UI.TeXImage { id: bad; core: fakeCore; source: "bad \\frac{" }
            UI.TeXImage { id: empty; core: fakeCore; source: "" }
            UI.TeXImage { id: racing; core: fakeCore; source: "slow first" }
            Row {
                id: line
                Text { id: before; text: "गति "; color: "white"; font.pixelSize: UI.Design.body }
                UI.TeXImage { id: inline; core: fakeCore; source: "bad \\frac{d}{"; pixelSize: UI.Design.body }
                Text { text: " ही है"; color: "white"; font.pixelSize: UI.Design.body }
            }
        }
    }
    function source(item) { return item.children.find(c => c.objectName === "tex.source"); }
    function picture(item) { return item.children.find(c => c.objectName === "tex.picture"); }
    Component.onCompleted: after(300, () => {
        check("no.core.shows.the.source", bare.phase === "unavailable" && !bare.rendered && source(bare).visible
              && source(bare).text === "\\frac{a}{b}" && source(bare).font.family === UI.Design.mono && bare.implicitWidth > 0,
              [bare.phase, source(bare).text, source(bare).font.family]);
        const ask = fakeCore.asked.find(a => a.args.source.startsWith("ok"));
        check("asks.in.the.ink", ask && ask.op === "tex.render" && ask.args.color === "#e0e0e0" && ask.args.size === UI.Design.body,
              ask);
        after(300, () => {
            check("ready.shows.the.picture", good.rendered && picture(good).visible && picture(good).status === Image.Ready
                  && !source(good).visible && good.implicitWidth === 80 && good.implicitHeight === 40,
                  [good.phase, picture(good).status, good.implicitWidth]);
            check("failed.shows.the.source", bad.phase === "failed" && bad.reason === "invalid" && source(bad).visible
                  && source(bad).text === "bad \\frac{" && source(bad).font.capitalization === Font.MixedCase, [bad.phase, bad.reason]);
            check("empty.takes.no.room", empty.phase === "empty" && empty.implicitWidth === 0
                  && !fakeCore.asked.some(a => a.args.source === ""), [empty.phase, empty.implicitWidth]);
            check("devanagari.line.kept", inline.phase === "failed" && line.height <= Math.max(before.height, inline.implicitHeight) + 1
                  && source(inline).lineCount === 1, [line.height, before.height, inline.implicitHeight]);
            // The first answer arrives after the source changed: it must not win.
            racing.source = "ok second";
            after(100, () => {
                fakeCore.held[0](true, { state: "failed", reason: "invalid" });
                check("stale.answer.ignored", racing.phase === "ready" && racing.rendered, [racing.phase]);
                console.log("CUE_DONE");
                Qt.quit();
            });
        });
    })
}
