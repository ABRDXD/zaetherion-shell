import QtQuick

// A list model kept in step with an array by key (quality-of-life pass, 25 Nov): only the differences are applied
// (inserts, removals, moves, changed items), so a ListView can move items as they arrive, leave and shift
// (ListArrive / ListLeave / ListShift), and keeps its scroll position and current item when the data refreshes; an
// array model rebuilds every row on each change. Each row's `modelData` is the item itself, so delegates written
// for an array keep `required property var modelData`.
//
//     model: KeyedModel { source: root.nearby; keyOf: n => n.id }
ListModel {
    id: root
    property var source: []
    // The item's identity; duplicates are told apart by their order.
    property var keyOf: item => item?.id ?? JSON.stringify(item)
    dynamicRoles: true
    onSourceChanged: sync()
    Component.onCompleted: sync()
    function sync(): void {
        const items = Array.isArray(source) ? source : [];
        const seen = {};
        const keys = items.map(item => {
            const k = String(keyOf(item));
            seen[k] = (seen[k] ?? 0) + 1;
            return seen[k] > 1 ? k + "#" + seen[k] : k;
        });
        const wanted = new Set(keys);
        for (let i = count - 1; i >= 0; i--)
            if (!wanted.has(get(i).key)) remove(i);
        for (let i = 0; i < items.length; i++) {
            let at = -1;
            for (let j = i; j < count; j++) if (get(j).key === keys[i]) { at = j; break; }
            if (at < 0) {
                insert(i, { key: keys[i], modelData: items[i] });
                continue;
            }
            if (at !== i) move(at, i, 1);
            if (JSON.stringify(get(i).modelData) !== JSON.stringify(items[i])) setProperty(i, "modelData", items[i]);
        }
    }
}
