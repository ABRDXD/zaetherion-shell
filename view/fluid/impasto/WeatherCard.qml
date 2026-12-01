// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   W E A T H E R   C A R D                                                │
// │   the current reading · glyph, temperature, conditions                   │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-01: the 2 × 2 face on WeatherDomain.current {icon, tempC, …}; lines the reading
// lacks are left out. No forecast strip (it shows from 3 rows up) and no detail panel yet
// (bar/island/controls/WeatherCard.qml).

import QtQuick
import QtQuick.Layouts
import qs.view.contract
import qs.view.ui
import qs.view.fluid

Card {
    id: root
    required property WeatherDomain weather
    readonly property var now: weather.available ? weather.current : null
    // The contract's neutral icon names (Material's) → Impasto's Nerd Font weather glyphs.
    readonly property string glyph: {
        const name = now?.icon ?? "";
        if (/thunder|storm/.test(name)) return "󰖓";
        if (/snow/.test(name)) return "󰖘";
        if (/rain|drizzle|shower/.test(name)) return "󰖗";
        if (/fog|mist|haze/.test(name)) return "󰖑";
        if (/partly/.test(name)) return "󰖕";
        if (/cloud/.test(name)) return "󰖐";
        if (/night|moon/.test(name)) return "󰖔";
        if (/sun|clear/.test(name)) return "󰖙";
        return "󰖐";
    }
    readonly property string conditions: !now ? qsTr("No reading")
        : [now.description ?? "", now.feelsC !== undefined ? qsTr("feels %1°").arg(Math.round(now.feelsC)) : ""]
            .filter(part => part !== "").join("  ·  ")
    RowLayout {
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        spacing: 12 // scale: upstream WeatherCard gap
        Text {
            text: root.now ? root.glyph : "󰅤"
            font.family: FluidTokens.iconFamily; font.pixelSize: 40 // scale: upstream WeatherCard glyph
            color: Design.readable(Design.accent, Design.hover)
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            RowLayout {
                Layout.fillWidth: true
                spacing: 8 // scale: upstream WeatherCard gap
                Text {
                    objectName: "weatherTemperature"
                    text: root.now ? Math.round(root.now.tempC) + "°" : "—"
                    font.family: FluidTokens.sans; font.pixelSize: 28; font.weight: Font.DemiBold // scale: upstream WeatherCard reading
                    color: FluidTokens.widgetText
                }
                Item { Layout.fillWidth: true }
                Text {
                    Layout.alignment: Qt.AlignBottom
                    Layout.bottomMargin: 5 // scale: upstream baseline nudge
                    visible: root.now?.highC !== undefined && root.now?.lowC !== undefined
                    text: Math.round(root.now?.highC ?? 0) + "° / " + Math.round(root.now?.lowC ?? 0) + "°"
                    font.family: FluidTokens.iconFamily; font.pixelSize: 10 // scale: upstream fontSizeLabel
                    color: FluidTokens.widgetMuted
                }
            }
            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.conditions
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
                color: FluidTokens.widgetMuted
            }
            Text {
                Layout.fillWidth: true
                visible: (root.now?.place ?? "") !== ""
                text: "󰍎 " + (root.now?.place ?? "")
                elide: Text.ElideRight
                font.family: FluidTokens.sans; font.pixelSize: 10 // scale: upstream fontSizeLabel
                color: FluidTokens.widgetMuted
                opacity: 0.75 // scale: upstream place line dim
            }
        }
    }
}
