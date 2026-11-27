import QtQuick
import Quickshell
import qs.view.ui as UI
import qs.view.widgets
import qs.view.cues

// The menu row (POLISH_PLAN P3.4), offscreen: a chosen row flashes for the `choose` role, then emits `chosen` once;
// at today's 0 (and under reduced motion) it emits at once, as `clicked` did; a disabled row is never chosen; a
// skin set for the form replaces today's; and a menu opens from where it was asked for, even when it was moved to
// stay on screen (MenuOpen, through the desktop sheet).
Scope {
    id: root
    property int chosenCount: 0
    function check(name, ok, detail) { ok ? console.log("CUE_PASS", name) : console.log("CUE_FAIL", name, JSON.stringify(detail ?? {})); }
    function after(ms, fn) {
        const timer = Qt.createQmlObject("import QtQuick; Timer {}", root);
        timer.interval = ms;
        timer.triggered.connect(() => { timer.destroy(); fn(); });
        timer.start();
    }
    Component {
        id: plainSkin
        Rectangle { objectName: "menuRow.plainSkin"; color: "transparent" }
    }
    FloatingWindow {
        implicitWidth: 900; implicitHeight: 600; visible: true; color: "#000000"
        Item {
            id: stage
            anchors.fill: parent
            UI.FMenuItem { id: row; x: 20; y: 20; width: 220; label: "Wallpaper"; detail: "⌘W"; onChosen: root.chosenCount++ }
            UI.FMenuItem { id: off; x: 20; y: 60; width: 220; label: "Off"; enabled: false; onChosen: root.chosenCount += 100 }
            DesktopSheet {
                id: sheet
                anchors.fill: parent
                at: Qt.point(880, 580)
                presence: 0.5
            }
        }
    }
    Component.onCompleted: after(300, () => {
        check("today.wears.the.wipe", row.contentItem.item instanceof UI.MenuRowWipe || String(row.contentItem.item).indexOf("MenuRowWipe") === 0,
              String(row.contentItem.item));
        row.clicked();
        check("chosen.at.once", Motion.choose === 0 && root.chosenCount === 1 && !row.flashing, [Motion.choose, root.chosenCount]);
        off.clicked();
        off.choose();
        check("disabled.never.chosen", root.chosenCount === 1, root.chosenCount);
        root.chosenCount = 0;
        Motion.profile = { choose: { duration: 30 } };
        const length = Motion.choose;
        row.clicked();
        row.clicked();
        check("flash.first", length > 0 && root.chosenCount === 0 && row.flashing && row.lit,
              [length, root.chosenCount, row.flashing, row.lit, row.flash]);
        after(length + 200, () => {
            check("then.chosen.once", root.chosenCount === 1 && !row.flashing && row.flash === 0, [root.chosenCount, row.flashing, row.flash]);
            root.chosenCount = 0;
            Motion.reduced = true;
            row.clicked();
            check("reduced.at.once", root.chosenCount === 1, root.chosenCount);
            Motion.reduced = false;
            Motion.profile = {};
            row.skins = { angular: plainSkin, fluid: plainSkin };
            after(50, () => {
                check("skin.seam", row.contentItem.item?.objectName === "menuRow.plainSkin", String(row.contentItem.item));
                // Asked for at the bottom-right corner, the menu is moved up and left onto the screen; half open,
                // the point it was asked for is where it grows from, so it stays put.
                const loader = sheet.menu.parent;
                const p = loader.mapToItem(sheet, sheet.at.x - loader.x, sheet.at.y - loader.y);
                const corner = loader.mapToItem(sheet, 0, 0);
                check("open.from.origin", loader.x < sheet.at.x && loader.y < sheet.at.y
                      && Math.abs(p.x - sheet.at.x) < 0.5 && Math.abs(p.y - sheet.at.y) < 0.5 && corner.x > loader.x,
                      [loader.x, loader.y, p.x, p.y, corner.x, corner.y]);
                sheet.presence = 1;
                after(50, () => {
                    const c = loader.mapToItem(sheet, 0, 0);
                    check("open.is.today", Math.abs(c.x - loader.x) < 0.01 && Math.abs(c.y - loader.y) < 0.01 && loader.opacity === 1, [c.x, c.y, loader.opacity]);
                    console.log("CUE_DONE");
                    Qt.quit();
                });
            });
        });
    })
}
