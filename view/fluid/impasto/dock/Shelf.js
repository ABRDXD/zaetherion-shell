// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D O C K   S E R V I C E                                                │
// │   dock · pinned and running applications                                 │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04 (Z250): services/DockService.qml and Dock.qml's arithmetic as plain functions
// over the host's rows, so tests reach them (tests/test_fluid_dock.py). The pins are the core's (core/dock.py),
// windows and workspaces the host's WorkspacesDomain, apps its AppsDomain. Bottom edge only; see HANDOFF.
.pragma library

// Impasto's Theme for one icon size: everything on the dock scales off it.
function metrics(icon) {
    return {
        icon: icon,
        padding: 6,                         // scale: Theme.dockPadding, little room round the icons
        gap: 8,                             // scale: Theme.capsuleSpacing
        margin: 18,                         // scale: Theme.desktopGutter, the same as Hyprland's gaps_out
        dot: 4,                             // scale: Theme.dockDot
        inset: 1,                           // scale: Theme.dockInset, the icon drawn inside its square
        launcher: Math.round(icon * 0.7),   // scale: Theme.dockLauncher, a glyph narrower than an icon
        thickness: icon + 2 * 6,            // scale: icon plus padding either side
        reveal: 4,                          // scale: Theme.dockReveal, the edge strip a hidden dock listens on
        menuWidth: 250,                     // scale: Theme.dockMenuWidth, fixed so a long title can't stretch it
        menuRow: 30,                        // scale: Theme.dockMenuRow
        menuPadding: 6,                     // scale: Theme.dockMenuPadding
        radius: 22,                         // scale: Theme.desktopRadius, Hyprland's rounding
        lift: 1.125,                        // scale: Theme.dockLift, the hover scale without magnifying
        magnify: 1.7,                       // scale: Theme.dockMagnify, the icon under the pointer
        reach: 2.5                          // scale: Theme.dockReach, icons either side the swell falls off over
    };
}

// ── MATCHING WINDOWS TO APPS ────────────────────────────────────────────────
//
// `StartupWMClass` is the intended field but many entries lack it, so the entry's id, its last dotted segment, its
// `Exec` binary and its name are also scored, and the highest claim on a class wins. When several entries share a
// `StartupWMClass` (a browser and its web apps), the one whose id matches it wins.

// `/usr/bin/foo %U` -> `foo`.
function binaryOf(exec) {
    const first = String(exec ?? "").trim().split(/\s+/)[0] ?? "";
    return first.replace(/"/g, "").split("/").pop();
}

function classIndex(apps) {
    const best = {};
    const claim = (key, id, score) => {
        const normalised = String(key ?? "").trim().toLowerCase();
        if (normalised === "") return;
        const held = best[normalised];
        if (!held || score > held.score) best[normalised] = { id: id, score: score };
    };
    for (const app of apps ?? []) {
        const base = String(app.id).replace(/\.desktop$/, "");
        const wmclass = app.startupClass ?? "";
        claim(app.name, app.id, 1);                     // scale: Impasto's claim scores, weakest first
        claim(binaryOf(app.exec), app.id, 2);           // scale: claim score
        claim(base.split(".").pop(), app.id, 3);        // scale: claim score; `org.kde.okular` is often `okular`
        claim(base, app.id, 4);                         // scale: claim score
        claim(wmclass, app.id, wmclass.toLowerCase() === base.toLowerCase() ? 6 : 5); // scale: claim scores, the id's tie-break
    }
    return best;
}

function idFor(index, windowClass) {
    const key = String(windowClass ?? "").trim().toLowerCase();
    const found = key === "" ? null : index[key];
    return found ? found.id : "";
}

// One group per app in the host's window order. Windows without a class are skipped.
function groups(windows, index) {
    const order = [];
    const seen = {};
    for (const win of windows ?? []) {
        const cls = String(win.appId ?? "").trim();
        if (cls === "") continue;
        const id = idFor(index, cls);
        const key = id !== "" ? id : "class:" + cls.toLowerCase();
        if (!seen[key]) {
            seen[key] = { key: key, id: id, cls: cls, windows: [] };
            order.push(seen[key]);
        }
        seen[key].windows.push(win);
    }
    return order;
}

// ── ITEMS ───────────────────────────────────────────────────────────────────
//
// Pinned in their order, then other running apps in the order they were opened. A running pinned app stays in its
// pinned slot. A pin whose app is gone keeps its slot under its id, so it can still be unpinned.
function items(pins, apps, windows, showsRunning) {
    const entries = {};
    for (const app of apps ?? []) entries[app.id] = app;
    const index = classIndex(apps);
    const grouped = groups(windows, index);
    const groupFor = key => grouped.find(group => group.key === key) ?? null;
    const pinned = pins ?? [];
    const describe = (id, cls, group) => {
        const entry = id !== "" ? entries[id] ?? null : null;
        const list = group ? group.windows : [];
        return {
            key: id !== "" ? id : "class:" + cls.toLowerCase(),
            id: id,
            name: entry ? entry.name : (cls !== "" ? cls : id),
            // An entry's icon is a path already (AppsDomain); a window with no entry asks the icon theme by its class.
            icon: entry ? entry.icon ?? "" : "",
            iconName: entry ? "" : cls.toLowerCase(),
            known: entry !== null,
            pinned: id !== "" && pinned.indexOf(id) >= 0,
            windows: list.map(win => ({ id: win.id, title: win.title || win.appId, workspaceId: String(win.workspaceId ?? ""),
                                        front: win.focused === true })),
            running: list.length > 0,
            active: list.some(win => win.focused === true)
        };
    };
    const list = pinned.map(id => describe(id, "", groupFor(id)));
    if (showsRunning === false) return list;
    for (const group of grouped) {
        if (group.id !== "" && pinned.indexOf(group.id) >= 0) continue;
        list.push(describe(group.id, group.cls, group));
    }
    return list;
}

// ── SCREENS ─────────────────────────────────────────────────────────────────

// The workspace a screen is showing, "" when none.
function activeOn(workspaces, screen) {
    const shown = (workspaces ?? []).find(space => space.monitor === screen && space.active);
    return shown ? String(shown.id) : "";
}

// A fullscreen window on the workspace a screen is showing: the dock goes away there, on that screen alone.
// Maximised is not fullscreen (the adapter tells them apart): the dock stays over a maximised window.
function coveredOn(workspaces, windows, screen) {
    const shown = activeOn(workspaces, screen);
    return shown !== "" && (windows ?? []).some(win => win.fullscreen === true && String(win.workspaceId) === shown);
}

// A window on the workspace a screen is showing: what a dodging dock gets out of the way of.
function busyOn(workspaces, windows, screen) {
    const shown = activeOn(workspaces, screen);
    return shown !== "" && (windows ?? []).some(win => String(win.workspaceId) === shown);
}

// ── GEOMETRY ────────────────────────────────────────────────────────────────
//
// Computed rather than measured: the input mask is cut from these numbers and would lag a frame behind a layout.
// `shape` is {m: metrics, count, pinnedCount, hasLauncher}.

function lead(shape) { return shape.hasLauncher ? shape.m.launcher + 2 * shape.m.gap : 0; }
function divides(shape) { return shape.pinnedCount > 0 && shape.count > shape.pinnedCount; }

// An item's offset from the capsule's start, its launcher button and dividers included.
function offsetOf(shape, index) {
    const m = shape.m;
    return m.padding + lead(shape) + index * (m.icon + m.gap) + (divides(shape) && index >= shape.pinnedCount ? m.gap : 0);
}

function length(shape) {
    const m = shape.m;
    if (shape.count === 0) return shape.hasLauncher ? 2 * m.padding + m.launcher : 0;
    return offsetOf(shape, shape.count - 1) + m.icon + m.padding;
}

// The capsule in a surface of width × height: centred on the bottom edge, a margin above it.
function box(shape, width, height) {
    const along = length(shape);
    return { x: (width - along) / 2, y: height - shape.m.margin - shape.m.thickness, width: along, height: shape.m.thickness };
}

// How far a hidden dock moves down: it and its margin fully off the screen.
function retreat(shape) { return shape.m.thickness + shape.m.margin; }

// ── MAGNIFICATION ───────────────────────────────────────────────────────────
//
// Worked out from where the pointer is over the capsule at rest, never over the grown one, so an icon moving never
// moves what it is measured against. Slot 0 is the launcher button when there is one.

function sizeOf(shape, slot) { return slot === 0 && shape.hasLauncher ? shape.m.launcher : shape.m.icon; }

// Every slot's centre along the capsule at rest.
function rest(shape) {
    const centres = [];
    if (shape.hasLauncher) centres.push(shape.m.padding + shape.m.launcher / 2);
    for (let i = 0; i < shape.count; i++) centres.push(offsetOf(shape, i) + shape.m.icon / 2);
    return centres;
}

// How much each slot grows, as a fraction of the icon: a cosine bell centred on the pointer. `swell` eases 0 … 1.
function gains(shape, centres, pointer, swell) {
    const reach = shape.m.reach * (shape.m.icon + shape.m.gap);
    const top = (shape.m.magnify - 1) * swell;
    return centres.map(centre => {
        const away = Math.abs(pointer - centre) / reach;
        return away >= 1 ? 0 : top * (1 + Math.cos(Math.PI * away)) / 2;
    });
}

// What the slots before each one have grown by, in pixels; the last entry is the whole growth.
function before(shape, grown) {
    const sums = [0];
    grown.forEach((gain, slot) => sums.push(sums[slot] + gain * sizeOf(shape, slot)));
    return sums;
}

// How far the capsule's start moves back: the growth on the pointer's near side, so the icon under the pointer
// stays under it.
function backing(shape, centres, grown, pointer) {
    let sum = 0;
    grown.forEach((gain, slot) => {
        const size = sizeOf(shape, slot);
        const past = (pointer - (centres[slot] - size / 2)) / size;
        sum += gain * size * Math.max(0, Math.min(1, past));
    });
    return sum;
}

// ── DRAG ────────────────────────────────────────────────────────────────────
//
// Only pinned items reorder, among themselves. During a drag the list is untouched and items shift by binding to
// these, so no delegate is recreated and the pointer grab survives. The order is sent once, on the drop.

// Where `index` is shown while the item at `from` is held over `at`.
function shifted(index, from, at) {
    if (from < 0 || at < 0 || index === from) return index;
    if (from < at) return index > from && index <= at ? index - 1 : index;
    return index >= at && index < from ? index + 1 : index;
}

// The drop place for an offset along the capsule, clamped to the pinned run.
function slotAt(shape, offset) {
    const step = shape.m.icon + shape.m.gap;
    const raw = Math.round((offset - shape.m.padding - lead(shape)) / step);
    return Math.max(0, Math.min(shape.pinnedCount - 1, raw));
}

// ── ACTIONS ─────────────────────────────────────────────────────────────────

// A click: launch when not running, the window when not in front, else the app's next window. Impasto puts a lone
// window in front away (minimizes it); ZÆTHERION has no minimized windows (Z250), so that click does nothing.
function activate(item) {
    if (!item) return { action: "none" };
    if (!item.running) return item.known ? { action: "launch" } : { action: "none" };
    const shown = item.windows;
    if (!item.active) return { action: "focus", window: shown[0] };
    if (shown.length === 1) return { action: "none" };
    const at = shown.findIndex(win => win.front);
    return { action: "focus", window: shown[(at + 1) % shown.length] };
}

// The menu's actions under the windows. An app with no entry has nothing to launch or pin, only its windows.
function actions(item) {
    const rows = [];
    if (item.known) {
        rows.push({ id: "launch", label: item.running ? "New window" : "Open", warn: false });
        rows.push({ id: "pin", label: item.pinned ? "Remove from the dock" : "Keep in the dock", warn: false });
    } else if (item.pinned) {
        // A pin whose app has gone can still be taken off.
        rows.push({ id: "pin", label: "Remove from the dock", warn: false });
    }
    if (item.running) rows.push({ id: "close", label: item.windows.length > 1 ? "Close all windows" : "Close", warn: true });
    return rows;
}

// Whether the dock shows (Z254): wanted where the island runs, in the Fluid form, and not turned off from the desktop
// menu (the core's dock.shown; no word from the core yet means on).
function shown(wanted, fluid, dock) {
    return !!wanted && !!fluid && dock?.shown !== false;
}
