import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.view.cues
import qs.view.ui
import qs.view.fluid

// The catalogue (POLISH_PLAN P2.3): every shared part in each state, one row per part, offscreen. tools/catalogue.py
// runs this once per form and palette (CATALOGUE: {form, colors, out}) and stitches the rows into a sheet.
// States: rest, hover (the state rule's `previewState`: Qt won't let a test set `hovered`), pressed (`down`),
// keyboard focus (one row at a time: a window has one focus), disabled, long text. Parts outside the rule show rest under hover. Reduced motion, so every state is settled.
ShellRoot {
    id: root
    readonly property var job: JSON.parse(Quickshell.env("CATALOGUE") || "{}")
    readonly property var states: ["rest", "hover", "press", "focus", "disabled", "long"]
    readonly property string longText: "A much longer label than this part was drawn for"
    function label(st: string, short: string): string { return st === "long" ? longText : short; }

    FixtureAdapter { id: fixture }
    Component.onCompleted: {
        fixture.palette.colors = root.job.colors ?? {};
        Design.source = fixture.palette;
        Design.form = root.job.form ?? "angular";
        Motion.reduced = true;
    }

    // Each specimen: a name and a row of the part in every state. `modelData` is the state.
    readonly property var specimens: [
        { name: "FButton", row: fButton }, { name: "FButton · primary", row: fButtonPrimary },
        { name: "FButton · danger", row: fButtonDanger }, { name: "FButton · selected", row: fButtonSelected },
        { name: "FluidButton", row: fluidButton }, { name: "FluidButton · primary", row: fluidButtonPrimary },
        { name: "FToggle", row: fToggle }, { name: "FToggle · selected", row: fToggleSelected },
        { name: "FMenuItem", row: fMenuItem }, { name: "FChoice", row: fChoice }, { name: "FluidChoice", row: fluidChoice },
        { name: "FField", row: fField }, { name: "FMeter", row: fMeter }, { name: "FMeter · muted", row: fMeterMuted },
        { name: "FTag", row: fTag },
        { name: "FTag · signal", row: fTagSignal }, { name: "FText / FluidText", row: texts },
        { name: "RollingDigits", row: digits }
    ]

    component Cell: Item {
        required property string modelData
        width: 236
        height: 64
        clip: true
    }
    Component { id: fButton; Cell { FButton {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; previewState: parent.modelData === "hover" ? "hover" : ""; anchors.centerIn: parent; width: 210
        label: root.label(parent.modelData, "Apply"); symbol: "check"; enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fButtonPrimary; Cell { FButton {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; previewState: parent.modelData === "hover" ? "hover" : ""; anchors.centerIn: parent; width: 210; primary: true
        label: root.label(parent.modelData, "Save"); enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fButtonDanger; Cell { FButton {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; previewState: parent.modelData === "hover" ? "hover" : ""; anchors.centerIn: parent; width: 210; danger: true
        label: root.label(parent.modelData, "Delete"); enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fButtonSelected; Cell { FButton {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; previewState: parent.modelData === "hover" ? "hover" : ""; anchors.centerIn: parent; width: 210; selected: true
        label: root.label(parent.modelData, "Chosen"); enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fluidButton; Cell { FluidButton {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; previewState: parent.modelData === "hover" ? "hover" : ""; anchors.centerIn: parent; width: 210
        text: root.label(parent.modelData, "Apply"); enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fluidButtonPrimary; Cell { FluidButton {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; previewState: parent.modelData === "hover" ? "hover" : ""; anchors.centerIn: parent; width: 210; primary: true
        text: root.label(parent.modelData, "Save"); enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fToggle; Cell { FToggle {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; anchors.centerIn: parent; width: 210
        label: root.label(parent.modelData, "Quiet"); symbol: "notifications_off"; enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fToggleSelected; Cell { FToggle {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; anchors.centerIn: parent; width: 210; selected: true
        label: root.label(parent.modelData, "Quiet"); symbol: "notifications_off"; enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fMenuItem; Cell { FMenuItem {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; previewState: parent.modelData === "hover" ? "hover" : ""; anchors.centerIn: parent; width: 210
        label: root.label(parent.modelData, "Wallpaper"); detail: "⌘W"; enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fChoice; Cell { FChoice {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; previewState: parent.modelData === "hover" ? "hover" : ""; anchors.centerIn: parent; width: 210
        model: [root.label(parent.modelData, "Balanced"), "Saver"]; enabled: parent.modelData !== "disabled"; down: parent.modelData === "press" } } }
    Component { id: fluidChoice; Cell { FluidChoice {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; anchors.centerIn: parent; width: 210
        model: [root.label(parent.modelData, "Balanced"), "Saver"]; currentIndex: 0; label: "Power"; enabled: parent.modelData !== "disabled" } } }
    Component { id: fField; Cell { FField {
        objectName: parent.modelData === "focus" ? "focusMe" : ""; anchors.centerIn: parent; width: 210
        text: parent.modelData === "rest" ? "" : root.label(parent.modelData, "typed text"); placeholderText: "Search"
        enabled: parent.modelData !== "disabled" } } }
    Component { id: fMeter; Cell { FMeter {
        anchors.centerIn: parent; width: 210
        label: root.label(parent.modelData, "Output"); symbol: "volume_up"; value: 60; enabled: parent.modelData !== "disabled" } } }
    Component { id: fMeterMuted; Cell { FMeter {
        anchors.centerIn: parent; width: 210
        label: root.label(parent.modelData, "Output"); symbol: "volume_up"; value: 60; muted: true; enabled: parent.modelData !== "disabled" } } }
    Component { id: fTag; Cell { FTag {
        anchors.centerIn: parent; width: Math.min(implicitWidth, 210); text: root.label(parent.modelData, "LIVE"); opacity: parent.modelData === "disabled" ? 0.5 : 1 } } }
    Component { id: fTagSignal; Cell { FTag {
        anchors.centerIn: parent; width: Math.min(implicitWidth, 210); role: "signal"; text: root.label(parent.modelData, "LIVE"); opacity: parent.modelData === "disabled" ? 0.5 : 1 } } }
    Component { id: texts; Cell { Column {
        anchors.centerIn: parent; width: 210
        FText { width: parent.width; elide: Text.ElideRight; text: root.label(parent.parent.modelData, "Reading 12:40"); color: parent.parent.modelData === "disabled" ? Design.faint : Design.ink }
        FluidText { width: parent.width; elide: Text.ElideRight; text: root.label(parent.parent.modelData, "Reading 12:40") } } } }
    Component { id: digits; Cell { RollingDigits {
        anchors.centerIn: parent; text: parent.modelData === "long" ? "100 000%" : "12:40"; font.family: Design.sans; font.pixelSize: Design.readout } } }

    FloatingWindow {
        implicitWidth: root.states.length * 236
        implicitHeight: 64
        color: Design.background
        Loader {
            id: rowLoader
            property int at: -1
            sourceComponent: at >= 0 && at < root.specimens.length ? holder : null
        }
    }
    Component { id: holder; Rectangle { color: Design.background; implicitWidth: row.implicitWidth; implicitHeight: row.implicitHeight
        Row { id: row; Repeater { model: root.states; delegate: root.specimens[rowLoader.at].row } } } }
    function find(item, name) {
        if (!item) return null;
        if (item.objectName === name) return item;
        for (const child of item.children ?? []) { const hit = find(child, name); if (hit) return hit; }
        return null;
    }
    Timer {
        id: tick
        interval: 250
        running: true
        property bool shooting: false
        onTriggered: {
            if (shooting) {
                const name = root.specimens[rowLoader.at].name;
                const file = root.job.out + "/" + String(rowLoader.at).padStart(2, "0") + ".png";
                rowLoader.item.grabToImage(result => {
                    console.log("CATALOGUE_ROW", rowLoader.at, result.saveToFile(file), name);
                    shooting = false;
                    restart();
                });
                return;
            }
            rowLoader.at++;
            if (rowLoader.at >= root.specimens.length) { console.log("CATALOGUE_DONE"); Qt.quit(); return; }
            Qt.callLater(() => { root.find(rowLoader.item, "focusMe")?.forceActiveFocus(Qt.TabFocusReason); });
            shooting = true;
            restart();
        }
    }
}
