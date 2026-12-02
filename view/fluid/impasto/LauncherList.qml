// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L A U N C H E R   P A N E L                                            │
// │   launcher · apps, calculator, windows, timer, clipboard, emoji          │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-11-30: share the existing launcher action and query session. 2026-12-02: the clipboard
// mode (LauncherService.clipboard, sigil "'") lists the host's history and pastes the pick (quick paste, Super+V).

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.view.shell
import qs.view.ui
import qs.view.fluid
import qs.view.cues

LauncherSession {
    id: panel
    inputField: field
    rows: 24
    readonly property alias resultView: list
    // The text the launcher opens with ("'" from Super+V).
    property string startText: ""
    // Later: after the session's own start, whose first query would answer for the empty text.
    Component.onCompleted: if (startText) Qt.callLater(() => field.text = startText)
    // ── CLIPBOARD ── after the sigil, the history filtered by the rest; Enter pastes into the window behind.
    readonly property string clipSigil: "'" // scale: SettingsService.launcherPrefixDefaults.clipboard
    readonly property bool clipMode: field.text.startsWith(clipSigil)
    HostLease { domain: panel.clipboard; feature: "history"; active: panel.clipMode }
    function clipRows(): var {
        const needle = field.text.slice(clipSigil.length).trim().toLowerCase();
        return (clipboard?.entries ?? []).filter(e => !needle || (e.text ?? "").toLowerCase().includes(needle)).slice(0, rows)
            .map(e => ({ kind: "clip", id: e.id, glyph: e.isImage ? "󰋩" : "󰅍", name: e.isImage ? qsTr("Image") : e.text,
                         description: e.pinned ? qsTr("Pinned") : "" }));
    }
    function search(): void {
        // The text, not clipMode: this runs inside the text's change, before that binding catches up.
        hold = field.text.startsWith(clipSigil);
        if (!hold) return query();
        turn = 0;
        results = clipRows();
    }
    Connections {
        target: panel.clipMode ? panel.clipboard : null
        function onEntriesChanged() { panel.search(); }
    }
    function choose(index: int): void {
        const row = results[index];
        if (row?.kind !== "clip") return launch(index);
        // Closed first: the paste goes to the window that has the keyboard once the launcher lets go.
        close();
        clipboard.paste(row.id);
        Feedback.play("ui.click");
    }
    Rectangle {
        anchors.top: fieldBox.bottom
        anchors.topMargin: FluidTokens.unit * 3
        width: parent.width; height: 1; color: Design.line
    }
    RowLayout {
        id: fieldBox
        width: parent.width; height: 34
        spacing: FluidTokens.unit * 3
        Text { text: panel.page ? "›" : "󰍉"; color: Design.readable(Design.accent, Design.islandFill); font.family: FluidTokens.iconFamily; font.pixelSize: 17 } // scale: native Impasto face typography
        TextInput {
            id: field
            objectName: "launcherInput"; Layout.fillWidth: true
            color: FluidTokens.widgetText; selectionColor: Design.accent
            selectedTextColor: Design.onAccent
            font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetMinimum
            selectByMouse: true; clip: true
            Accessible.name: qsTr("Search applications")
            onTextChanged: if (panel.live) { panel.refusal = ""; panel.turn = 0; panel.search() }
            Keys.onDownPressed: panel.move(1)
            Keys.onUpPressed: panel.move(-1)
            Keys.onReturnPressed: panel.choose(panel.selected)
            Keys.onEnterPressed: panel.choose(panel.selected)
            Keys.onEscapePressed: panel.page ? panel.closePage() : panel.close()
            Keys.onPressed: event => {
                event.accepted = event.key === Qt.Key_Backspace && !!panel.page && text === ""
                if (event.accepted) panel.closePage()
            }
            Text {
                visible: !field.text; anchors.verticalCenter: parent.verticalCenter
                text: panel.page ? panel.page.verb : qsTr("Search…")
                font: field.font; color: FluidTokens.widgetMuted
            }
        }
    }
    Text {
        anchors.top: list.top
        text: panel.refusal || (panel.clipMode ? (panel.clipboard?.entries?.length ? qsTr("Nothing copied says that") : qsTr("Nothing has been copied yet")) : qsTr("No matching results"))
        visible: !!panel.refusal || (!panel.results.length && !!field.text && (!panel.clipMode || !!panel.clipboard?.loaded))
        color: panel.refusal ? Design.readable(Design.danger, Design.islandFill) : FluidTokens.widgetMuted
        font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetCaption
    }
    ListView {
        id: list
        y: 59; width: parent.width; height: Math.max(0, parent.height - y)
        visible: !panel.refusal
        clip: true; spacing: 2 // scale: upstream list gutters
        model: panel.results; currentIndex: panel.selected
        onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
        highlightMoveDuration: 0 // scale: keep repeated arrow presses synchronous with Enter
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            width: list.width; height: 48; radius: Design.roundSmall
            color: list.currentIndex === row.index ? Design.hover : "transparent"
            Tween on color { scope: row; ColorAnimation { duration: Motion.impastoFast; easing.type: Motion.impastoTintEasing } }
            Accessible.role: Accessible.ListItem
            Accessible.name: modelData.name
            Accessible.onPressAction: panel.choose(row.index)
            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 10 // scale: Impasto result badge inset
                anchors.rightMargin: FluidTokens.unit * 3; spacing: FluidTokens.unit * 3
                Rectangle {
                    Layout.preferredWidth: 26; Layout.preferredHeight: 26; radius: width / 2
                    color: Design.hover
                    // kindColour: an app's stand-in glyph is the accent, at 14.
                    Mark { text: row.modelData.glyph || "󰀻"; font.pixelSize: 14; color: Design.accent; visible: icon.status !== Image.Ready } // scale: LauncherPanel badge glyph
                    Image { id: icon; anchors.fill: parent; source: row.modelData.icon || ""; fillMode: Image.PreserveAspectFit }
                }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 1
                    Text { Layout.fillWidth: true; text: row.modelData.name; elide: Text.ElideRight; font.family: FluidTokens.sans; font.pixelSize: FluidTokens.widgetBody; color: Design.readable(Design.ink, [Design.hover, Design.islandFill]) }
                    Text { Layout.fillWidth: true; visible: text !== ""; text: row.modelData.description || ""; elide: Text.ElideRight; font.family: FluidTokens.sans; font.pixelSize: 10; color: Design.readable(Design.muted, [Design.hover, Design.islandFill]) } // scale: native Impasto face typography
                }
            }
            MouseArea {
                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onPositionChanged: panel.turn = row.index
                onClicked: panel.choose(row.index)
            }
        }
    }
}
