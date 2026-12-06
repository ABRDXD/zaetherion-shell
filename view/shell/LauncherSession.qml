import QtQuick
import Quickshell
import qs.core.client
import qs.view.contract
import qs.view.cues
import qs.view.ui
import "LauncherMerge.js" as Merge

FocusScope {
    id: root
    required property TextInput inputField
    required property CoreClient core
    required property AppsDomain apps
    property ClipboardDomain clipboard: null
    property LauncherDomain engine: null
    property int rows: 6
    signal close()

    property var results: []
    property var coreRows: []
    // The selection, unwrapped: every step counts, so the orbit swings the short way past the wrap (Z196).
    property int turn: 0
    readonly property int selected: results.length ? ((turn % results.length) + results.length) % results.length : 0
    property string refusal: ""
    property int asked: 0
    readonly property string text: inputField?.text ?? ""


    // A verb's page (after cmdk): its choices as moons; typing filters them, Esc or Backspace on an empty line goes
    // back. null at the root.
    property var page: null
    // A face showing rows of its own (Fluid's clipboard mode): answers for the search are dropped while it holds.
    property bool hold: false
    function pageRows(): var {
        const needle = inputField.text.trim().toLowerCase();
        return page.options.filter(o => !needle || o.label.toLowerCase().includes(needle)).slice(0, rows)
            .map(o => ({ kind: "moon", id: "moon:" + o.line, name: o.label, line: o.line, description: page.summary, ready: true }));
    }
    function openPage(verb: string): void {
        core.request("launcher.page", { verb: verb }, (ok, reply) => {
            if (!ok || !reply.options.length) return act({ kind: "verb" }, verb);   // nothing to choose: run it bare
            page = reply;
            inputField.text = "";
            query();
            Feedback.play("ui.click");
        });
    }
    function closePage(): void {
        page = null;
        inputField.text = "";
        query();
    }
    function query(): void {
        if (!core) return;
        if (page) {
            turn = 0;
            results = pageRows();
            return;
        }
        const seq = ++asked;
        // Held by reference: a late answer can arrive after the launcher closed and this session went, and
        // a bare name would then no longer resolve (it threw ReferenceError once the session became its own file).
        const session = root;
        core.request("launcher.query", { text: inputField.text, limit: rows }, (ok, reply) => {
            if (!session || seq !== session.asked) return;
            session.coreRows = ok ? reply.rows : [];
            session.merge();
        });
        if (engine?.available && inputField.text.trim() !== "")
            engine.search(inputField.text);
    }
    // The two sources answer at different times; the selection goes back to the top only when what shows changes,
    // so a late answer that changes nothing never undoes a step already taken.
    function merge(): void {
        if (page || hold) return;   // a page shows its own choices; late answers for the root wait for it to close
        const next = Merge.rows(inputField.text, coreRows, engine, rows);
        if (Merge.key(next) !== Merge.key(results)) {
            turn = 0;
            results = next;
        }
    }
    Connections {
        target: root.live ? root.engine : null
        function onResultsChanged() { root.merge(); }
        function onAvailableChanged() { if (root.engine.available) root.engine.open(); root.query(); }
    }
    // A result of the host's engine: the core allows it first when it is an app it knows (the Session blocklist),
    // then the engine runs it as its own launcher would.
    function runHost(row): void {
        const go = () => {
            engine.execute(row.key);
            Feedback.play("ui.click");
            root.close();
        };
        if (row.kind !== "app" || !row.id || row.id.startsWith("host:")) return go();
        core.request("launcher.launch", { id: row.id }, (ok, reply) => {
            if (!ok && reply?.code === "blocked") return fail(reply);
            go();  // allowed, or an app only the engine knows
        });
    }
    function move(by: int): void {
        if (results.length > 1)
            turn += by;
    }
    // The line's text changed: a new question (each face's input calls this).
    function typed(): void {
        if (!live) return;
        refusal = "";
        turn = 0;
        query();
    }
    // The line's keys, the same in every face: arrows or Ctrl+J/K/N/P move, Enter launches, Esc and an empty
    // Backspace leave a page (Esc closes at the root). Returns whether the key was taken.
    function key(event): bool {
        const ctrl = event.modifiers & Qt.ControlModifier;
        if (event.key === Qt.Key_Down || ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N)) move(1);
        else if (event.key === Qt.Key_Up || ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P)) move(-1);
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) launch(selected);
        else if (event.key === Qt.Key_Escape) page ? closePage() : close();
        else if (event.key === Qt.Key_Backspace && page && inputField.text === "") closePage();
        else return false;
        return true;
    }
    function fail(reply): void {
        refusal = reply?.code === "blocked" ? reply.message : "> " + (reply?.message ?? "CANNOT START").toUpperCase();
        Feedback.play("ui.error");
    }
    // Enter on an inline row (Z195): the core works out what it does again from the text.
    function act(row, line): void {
        const text = line ?? inputField.text;
        core.request("launcher.act", { kind: row.kind, text: text }, (ok, reply) => {
            if (!ok) return fail(reply);
            if (reply.result && !reply.result.ok) {
                refusal = "> " + String(reply.result.line ?? "").toUpperCase();
                return;  // the core already played the verb's error cue
            }
            if (reply.argv) apps.run(reply.argv);
            else if (reply.copy !== undefined) {
                if (!clipboard) return fail({ message: "no clipboard here" });
                clipboard.copyText(reply.copy);
            }
            if (!reply.result) Feedback.play("ui.click");
            root.close();
        });
    }
    function launch(index: int): void {
        const row = results[index];
        if (!row || !core || row.ready === false) return;
        if (row.source === "host") return runHost(row);
        if (row.kind === "moon") return act({ kind: "verb" }, row.line);
        // A bare verb opens its page of choices; with arguments it runs as typed.
        if (row.kind === "verb" && inputField.text.trim().split(/\s+/).length === 1) return openPage(inputField.text.trim());
        if (row.kind && row.kind !== "app") return act(row);
        core.request("launcher.launch", { id: row.id }, (ok, reply) => {
            if (!ok) return fail(reply);
            apps.launch(reply.id, reply.terminal ?? "");
            Feedback.play("ui.click");
            root.close();
        });
    }

    // tools/launcher_keycheck.py, path C (FART_COLD_PROBE=1 only): the markers the panel's command line prints, so
    // one tool reads both: the window taking the keyboard, the line's focus and every change of its text.
    readonly property bool probe: Quickshell.env("FART_COLD_PROBE") === "1"
    Connections {
        target: root.probe && root.live ? inputField : null
        function onTextChanged() { console.log("FART_CMDTEXT", Date.now(), JSON.stringify(inputField.text)); }
        function onActiveFocusChanged() { console.log("FART_CMDFOCUS", Date.now(), "input", inputField.activeFocus); }
    }
    Connections {
        target: root.probe && root.live ? root.Window.window : null
        function onActiveChanged() { console.log("FART_CMDFOCUS", Date.now(), "window", root.Window.window.active); }
    }
    // The island's fading copy of a face that just closed is disabled: it asks nothing and takes no focus.
    readonly property bool live: enabled
    Component.onDestruction: {
        if (probe && live) console.log("FART_LAUNCHER", "closed", Date.now());
        if (live && engine?.available) engine.close();
    }
    Component.onCompleted: {
        if (!live) return;
        if (probe) {
            console.log("FART_LAUNCHER", "open", Date.now());
            console.log("FART_CMDFOCUS", Date.now(), "window", root.Window.window?.active ?? false);
            console.log("FART_CMDFOCUS", Date.now(), "input", inputField.activeFocus);
        }
        inputField.forceActiveFocus();
        if (engine?.available) engine.open();
        query();
    }

}
