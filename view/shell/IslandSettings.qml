import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.core.client
import qs.view.fluid
import qs.view.ui
import "IslandRestChoices.js" as Rest

// FART's Island tab (Z176, Z155, Z201): what shows at rest (a preset, or each item's own mode) and where the island
// sits (edge, placement, screen). Everything is the core's `island` topic, changed through the `island` verb, so the
// command line and this tab can never disagree. The design style (Angular or Fluid) stays beside the palette.
ColumnLayout {
    id: root
    required property CoreClient core
    property bool active: false
    spacing: Design.baseline * 3

    readonly property var island: core.islandData ?? null
    readonly property var rest: island?.rest ?? null
    readonly property string preset: Rest.presetOf(rest)
    property string error: ""
    // One `island …` line at a time, newest wish last (as StylePicker does for the form).
    property bool busy: false
    property string queued: ""
    // Without a core, the request answers "not connected", which shows as the error line.
    function run(line) {
        error = "";
        if (busy) {
            queued = line;
            return;
        }
        busy = true;
        core.request("cmd.run", {
            line: line,
            record: false
        }, (ok, reply) => {
            root.busy = false;
            const next = root.queued;
            root.queued = "";
            if (!ok || reply?.ok !== true)
                root.error = reply?.message || reply?.line || "Could not change the island";
            if (next)
                root.run(next);
        });
    }

    // ---- At rest.
    RowLayout {
        visible: Design.fluid
        Layout.fillWidth: true
        FluidText { Layout.fillWidth: true; text: "At rest"; font.pixelSize: FluidTokens.heading }
        FluidText { text: "Hover shows everything"; color: FluidTokens.secondary }
    }
    FText {
        visible: !Design.fluid
        text: "AT REST"
        technical: true
        color: Design.accent
    }
    FText {
        visible: !Design.fluid
        text: "Hover shows everything."
        technical: true
        aside: true
        color: Design.muted
    }
    SettingChoices {
        Layout.fillWidth: true
        label: "AT REST"
        displayLabel: Design.fluid ? "Preset" : "PRESET"   // A23: not "AT REST" again under the AT REST heading
        value: root.preset
        unlistedLabel: root.rest !== null ? "Custom" : "—"
        options: ["today", "a", "b", "c"].map(preset => [preset, (preset === "today" ? "All" : preset.toUpperCase()) + " · " + Rest.PRESET_NOTES[preset]])
        choiceNamePrefix: "rest-preset-"
        enabled: root.rest !== null
        onPicked: value => root.run("island rest " + value)
    }
    GridLayout {
        Layout.fillWidth: true
        columns: width >= Design.baseline * 110 ? 2 : 1
        columnSpacing: Design.baseline * 8
        rowSpacing: Design.baseline * 4
        Repeater {
            model: [["power", "POWER"], ["network", "WI-FI"], ["battery", "BATTERY"], ["inbox", "NOTIFICATIONS"]]
            SettingChoices {
                required property var modelData
                Layout.fillWidth: true
                label: modelData[1]
                note: "matters: " + Rest.MATTERS[modelData[0]]
                enabled: root.rest !== null
                options: Rest.options(modelData[0])
                value: root.rest?.[modelData[0]]
                onPicked: value => root.run("island rest " + modelData[0] + " " + value)
            }
        }
    }
    SettingsRule {
        Layout.fillWidth: true
    }

    // ---- Where it sits.
    FluidText { visible: Design.fluid; text: "Place"; font.pixelSize: FluidTokens.heading }
    FText {
        visible: !Design.fluid
        text: "PLACE"
        technical: true
        color: Design.accent
    }
    GridLayout {
        Layout.fillWidth: true
        // Edge, placement and screen in one row of three (Z219): no setting left alone on a row.
        columns: width >= Design.baseline * 150 ? 3 : width >= Design.baseline * 110 ? 2 : 1
        columnSpacing: Design.baseline * 8
        rowSpacing: Design.baseline * 4
        SettingChoices {
            Layout.fillWidth: true
            label: "EDGE"
            prominent: true
            enabled: root.island !== null
            options: [["top", "Top"], ["bottom", "Bottom"]]
            value: root.island?.edge
            onPicked: value => root.run("island " + value)
        }
        SettingChoices {
            Layout.fillWidth: true
            label: "PLACEMENT"
            prominent: true
            note: root.island?.placement === "floating" ? "a gap from the edge" : "notch hugs the edge"
            enabled: root.island !== null
            options: [["notch", "Notch"], ["floating", "Floating"]]
            value: root.island?.placement
            onPicked: value => root.run("island " + value)
        }
        SettingChoices {
            Layout.fillWidth: true
            label: "SCREEN"
            prominent: true
            enabled: root.island !== null
            options: [["", "Focused"]].concat(Quickshell.screens.filter(screen => screen.name).map(screen => [screen.name, screen.name]))
            value: root.island?.screen
            onPicked: value => root.run("island screen " + (value === "" ? "auto" : value))
        }
    }
    FText {
        visible: root.error !== ""
        text: root.error
        technical: true
        color: Design.danger
    }
    Item {
        Layout.fillHeight: true
    }
}
