import QtQuick

// Roster (Z247): the language's list motion. A list given as an array (`rows`) is kept as one model entry per row
// identity (`keyOf`), so a delegate whose row stays is kept and only moves (its `places[key]` changes), a new row's
// delegate arrives, and a removed row's stays `gone` for `exit` ms to leave before it is dropped (0: dropped at once).
// Order in the model is arrival order; a row's place in the list is places[key]. `rebuild` gives every row a new
// identity on each change, so every delegate is made again (the shell before Z247).
//
//     Roster { id: roster; rows: results; keyOf: r => r.id; exit: Motion.verbDuration(200, 0, true, fluid) }
//     Repeater { model: roster.model; delegate: Row { required property string key; required property bool gone
//                                                     readonly property var row: roster.row(key) … } }
Item {
    id: root
    property var rows: []
    property var keyOf: r => JSON.stringify(r)
    property int exit: 0   // scale: 0 drops a removed row at once (the caller sets the leave duration)
    property bool rebuild: false
    property int generation: 0
    property ListModel model: ListModel {}
    property var places: ({})
    property var byKey: ({})
    function row(key: string): var { return byKey[key]; }
    onRowsChanged: sync()
    Component.onCompleted: sync()
    function keysOf(list) {
        // A repeated identity gets its own entry (#2, #3 …).
        const seen = {};
        return (list ?? []).map(r => {
            const k = (root.rebuild ? root.generation + "\u0003" : "") + String(root.keyOf(r));
            seen[k] = (seen[k] ?? 0) + 1;
            return seen[k] > 1 ? k + "#" + seen[k] : k;
        });
    }
    function sync() {
        generation++;
        const keys = keysOf(rows), places = {}, byKey = Object.assign({}, root.byKey);
        keys.forEach((k, i) => { places[k] = i; byKey[k] = rows[i]; });
        const kept = new Set();
        for (let i = model.count - 1; i >= 0; i--) {
            const entry = model.get(i);
            kept.add(entry.key);
            if (entry.key in places) {
                if (entry.gone) model.setProperty(i, "gone", false);
            } else if (exit <= 0) {
                model.remove(i);
                delete byKey[entry.key];
            } else if (!entry.gone) {
                model.setProperty(i, "gone", true);
                model.setProperty(i, "since", Date.now());
            }
        }
        root.byKey = byKey;
        root.places = places;
        keys.forEach(k => { if (!kept.has(k)) model.append({ key: k, gone: false, since: 0 }); });
        if (exit > 0) sweep.restart();
    }
    Timer {
        id: sweep
        interval: root.exit + 20
        onTriggered: {
            const byKey = Object.assign({}, root.byKey);
            for (let i = root.model.count - 1; i >= 0; i--) {
                const entry = root.model.get(i);
                if (entry.gone && Date.now() - entry.since >= root.exit) {
                    delete byKey[entry.key];
                    root.model.remove(i);
                }
            }
            root.byKey = byKey;
        }
    }
}
