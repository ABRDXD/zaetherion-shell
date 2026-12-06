import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.core.client
import qs.view.cues
import qs.view.rooms
import qs.view.shell

// Home's layout at two widths (owner, 6 Dec 2026: "the home looks shit when i scroll down"; "keep a section for my
// pfp"): stacked (narrow) and spread (wide), the room as tall as the shell's viewport would make it. Nothing overlaps
// down the page, the lead figure fits its box, the resident (portrait, edit, lock) is there and clear of the figure,
// and the deck's keys stay clear of its counter.
Scope {
    id: root
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail ?? {})); }
    function after(ms, fn) {
        const timer = Qt.createQmlObject("import QtQuick; Timer {}", root);
        timer.interval = ms;
        timer.triggered.connect(() => { timer.destroy(); fn(); });
        timer.start();
    }
    function find(item, test) {
        if (!item) return null;
        if (test(item)) return item;
        for (const child of item.children ?? []) {
            const found = find(child, test);
            if (found) return found;
        }
        return null;
    }
    function named(name) { return find(room, i => i.objectName === name); }
    function box(item) { const r = item.mapToItem(room, 0, 0, item.width, item.height); return { x: r.x, y: r.y, w: r.width, h: r.height, bottom: r.y + r.height, right: r.x + r.width }; }
    function apart(a, b) { return a.right <= b.x || b.right <= a.x || a.bottom <= b.y || b.bottom <= a.y; }
    // The room's width: a small screen's panel room (stacked), then the room at 1920 (spread).
    property real roomWidth: 970 // scale: stacked, the room on a 1280-wide panel
    CoreClient { id: client }
    FixtureAdapter { id: fixture }
    ShellContext { id: context; panelOpen: true; core: client }
    FloatingWindow {
        id: window
        implicitWidth: 1100; implicitHeight: 700; visible: true // scale: a small screen's panel room (stacked)
        color: "#0d1218"
        // As the shell's viewport sizes a room: its width, and at least its implicit height (the rest scrolls).
        Home { id: room; x: 24; y: 24; width: root.roomWidth; height: Math.max(window.height - 48, implicitHeight); host: fixture; shell: context; core: client } // scale: margins
    }
    function measure(form) {
        const rows = ["tasks", "timers", "notifications", "workspaces"].map(r => named("home.row." + r)).filter(r => !!r && r.visible).map(box);
        const lead = named("home.lead"), resident = named("home.resident"), upkeep = named("home.upkeep");
        const deck = named("home.signal"), title = named("home.signalTitle"), previous = named("home.previous");
        const order = rows.every((r, i) => i === 0 || rows[i - 1].bottom <= r.y + 0.5);
        // All four rooms' rows, in order, then upkeep, then the media strip.
        check(form + ".rows", rows.length === 4 && order && rows[3].bottom <= box(upkeep).y + 0.5 && box(upkeep).bottom <= box(deck).y - 16,
              { rows: rows.map(r => [r.y, r.bottom]), upkeep: box(upkeep), deck: box(deck).y });
        // Fitted by its line, and its painted figure no wider than its box (it would paint over the resident).
        check(form + ".lead", lead.size <= lead.height + 0.5 && lead.contentItem.contentWidth <= lead.width + 0.5 && (form === "spread" || rows[0].y >= box(lead).bottom), { size: lead.size, height: lead.height, painted: lead.contentItem.contentWidth, width: lead.width });
        check(form + ".resident", !!resident && resident.visible && resident.width > 0 && apart(box(resident), box(lead))
              && !!find(resident, i => i.objectName === "home.profile") && !!find(resident, i => i.objectName === "home.lock"),
              { resident: resident ? box(resident) : null, lead: box(lead) });
        // The media strip (Z259): its title stops a gap before the keys, and the keys stay inside the room.
        check(form + ".strip", box(title).right <= box(previous).x - 17.5 && box(named("home.media")).right <= box(deck).right + 0.5,
              { title: box(title).right, keys: box(previous).x, media: box(named("home.media")).right, strip: box(deck).right }); // scale: the strip's 18 px gap, half a px of rounding
    }
    Component.onCompleted: after(600, () => {
        root.measure("stacked");
        root.roomWidth = 1300; // scale: a middle screen, just under the spread
        after(400, () => {
            root.measure("middle");
            root.roomWidth = 1852; // scale: the panel room at 1920 (spread)
            after(400, () => {
                root.measure("spread");
                console.log("CUE_DONE");
                Qt.quit();
            });
        });
    })
}
