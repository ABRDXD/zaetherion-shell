// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   B A T T E R Y   C A R D
// │   what the battery ring opens · charge, draw, health
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-04: PowerDomain.battery and profiles (bar/modules/BatteryModule.qml, its detail; BatteryService's words).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.contract
import qs.view.ui
import qs.view.fluid
import "Detail.js" as Detail

// The ring shows the charge; the card adds what UPower reports beyond it: time remaining, charge direction, power
// draw and cell health, and the power profile, which the card can change.
ModuleCard {
    id: root
    required property PowerDomain power
    readonly property var battery: power.battery
    readonly property int percent: Math.round((battery.level ?? 0) * 100)
    readonly property bool charging: !!battery.charging
    readonly property bool full: !!battery.full
    // BatteryService.stateWord and estimate: empty rather than "0 min" while UPower has no estimate yet.
    readonly property string stateWord: full ? qsTr("Full") : charging ? qsTr("Charging") : qsTr("On battery")
    readonly property string estimate: {
        if (full) return qsTr("Fully charged");
        const seconds = battery.secondsLeft ?? 0;
        if (seconds <= 0) return charging ? qsTr("Charging") : "";
        const hours = Math.floor(seconds / 3600);
        const minutes = Math.round((seconds % 3600) / 60);
        const span = hours > 0 ? qsTr("%1 h %2 min").arg(hours).arg(minutes) : qsTr("%1 min").arg(minutes);
        return charging ? qsTr("%1 to full").arg(span) : qsTr("%1 left").arg(span);
    }
    title: qsTr("Battery")
    subtitle: estimate !== "" ? stateWord + " · " + estimate : stateWord
    figure: percent + "%"
    // ModuleService.tintOf("battery"): only a draining battery's last fifth is coloured.
    figureColor: battery.available && !charging && !full && percent <= 20
        ? (percent <= 10 ? Design.danger : Design.warning) : FluidTokens.widgetText // scale: tintOf thresholds
    mark: BatteryRing { anchors.fill: parent; battery: root.battery; glyphSize: 17 } // scale: cardMark × 0.38
    CardFact {
        name: root.charging ? qsTr("Going in") : qsTr("Coming out")
        value: (root.battery.watts ?? 0) > 0 ? root.battery.watts.toFixed(1) + " W" : "—"
    }
    CardFact {
        name: qsTr("Energy")
        value: (root.battery.capacity ?? 0) > 0
            ? qsTr("%1 of %2 Wh").arg((root.battery.energy ?? 0).toFixed(1)).arg(root.battery.capacity.toFixed(1))
            : (root.battery.energy ?? 0).toFixed(1) + " Wh"
    }
    // Cells that don't report health get nothing here, not a guess.
    CardLimit {
        visible: (root.battery.health ?? -1) >= 0
        name: qsTr("Health")
        fraction: (root.battery.health ?? 0) / 100
        tint: (root.battery.health ?? 0) < 60 ? Design.warning : Design.success // scale: upstream worn cell
        note: qsTr("of new")
    }
    // Only where power-profiles-daemon answers.
    SegmentedControl {
        objectName: "batteryProfiles"
        visible: root.power.profiles.length > 0
        options: root.power.profiles.map(id => ({ id, label: qsTr(Detail.profiles[id]?.[1] ?? id), icon: Detail.profiles[id]?.[0] ?? "" }))
        current: root.power.profile
        onSelected: id => root.power.setProfile(id)
    }
}
