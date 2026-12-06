pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import qs.view.cues
import qs.view.fluid
import qs.view.lock
import qs.view.ui
import "LauncherLayout.js" as Layout

// Angular's launcher as a poster (Z256, the owner's pick "B · Poster", docs/design/editorial-pilot/launcher.html):
// the pick's name set as large as the sheet allows, 起動 down the right edge, what Enter does under the name, and the
// other results as an index under a rule. The session (search, ranking, keys, launching) is LauncherSession's, as in
// Fluid's orbit (LauncherFace). Monochrome; a refusal is the one signal. Each new pick is brushed in from above.
LauncherSession {
    id: root
    inputField: input
    readonly property var ink: FluidTokens.deck
    readonly property var pick: results[selected] ?? null
    readonly property bool sum: pick?.kind === "calc" || pick?.kind === "convert"
    // The others, in rank order after the pick, as many as the index holds.
    readonly property var others: results.map((row, index) => ({ row, index })).filter(o => o.index !== selected).slice(0, 5)
    implicitWidth: Layout.posterWidth
    implicitHeight: Layout.depth(rows, Layout.edgePad) - 2 * Layout.edgePad

    component Caption: Text {
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.family: FluidTokens.deckSans
        font.pixelSize: 14 // scale: the language's caption
        font.features: { "tnum": 1 } // scale: tabular figures
        color: Qt.alpha(root.ink.white, 0.6) // scale: the language's second ink
    }

    // The line: what you're asking, as the poster's kicker. Its parent's parent is the session (tests find it so).
    Item {
        id: line
        width: parent.width - tate.width - 40 // scale: clear of the column
        height: Layout.inputHeight
        Caption {
            id: prompt
            anchors.verticalCenter: parent.verticalCenter
            text: root.page ? qsTr("Launch › %1 —").arg(root.page.verb) : qsTr("Launch —")
            color: root.ink.white
            font.pixelSize: 22 // scale: the poster's kicker
        }
        TextInput {
            id: input
            objectName: "launcherInput"
            anchors.left: prompt.right
            anchors.leftMargin: 10 // scale: a word space
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            color: root.ink.white
            selectionColor: root.ink.white
            selectedTextColor: root.ink.shade
            font.family: FluidTokens.deckSans
            font.pixelSize: 22 // scale: the poster's kicker
            font.weight: Font.Bold
            clip: true
            focus: true
            // A square caret, as the lock's typed squares.
            cursorDelegate: Rectangle { width: 11; color: root.ink.white; visible: input.activeFocus } // scale: the caret's square
            onTextChanged: root.typed()
            Keys.onPressed: event => event.accepted = root.key(event)
        }
        Caption {
            anchors.left: input.left
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            leftPadding: 18 // scale: past the caret
            text: root.page ? qsTr("choose one") : qsTr("an app, a sum, a verb, ?search, >command")
            font.pixelSize: 22 // scale: the poster's kicker
            color: Qt.alpha(root.ink.white, 0.35) // scale: a hint's ink
        }
    }
    Caption {
        id: notice
        objectName: "launcherRefusal"
        y: Layout.inputHeight
        height: Layout.notice
        verticalAlignment: Text.AlignVCenter
        text: root.refusal
        color: Design.accent
    }

    // 起動 (launch), down the right edge, its reading beside it.
    Row {
        id: tate
        anchors.top: parent.top
        anchors.right: parent.right
        layoutDirection: Qt.RightToLeft
        spacing: 14 // scale: column to reading
        opacity: pickIn.value
        DeckTate { text: root.page ? "選択" : "起動"; size: 120; weight: Font.ExtraBold } // scale: the poster's seal
        DeckTate { text: root.page ? "せんたく" : "きどう"; size: 18; tint: Qt.alpha(root.ink.white, 0.6) } // scale: the reading
    }

    // The pick's name, the poster itself. Brushed in from above at each new pick.
    Appear { id: pickIn; shown: true; scope: root; name: "launcher.pick"; fromX: 0; fromY: -1; distance: 24 } // scale: a word's drop
    onPickChanged: pickIn.replay()
    Text {
        id: poster
        objectName: "launcherPoster"
        x: -10; y: Layout.inputHeight + Layout.notice // scale: the figure's optical inset
        width: tate.x - 40 - x // scale: clear of the column
        height: 270 // scale: the poster's line
        verticalAlignment: Text.AlignVCenter
        opacity: pickIn.value
        transform: pickIn.shift
        text: !root.pick ? (input.text !== "" ? qsTr("Nothing found") : "")
              : root.sum ? "= " + (String(root.pick.name).split(" = ")[1] ?? "") : root.pick.name
        textFormat: Text.PlainText
        elide: Text.ElideRight
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 56 // scale: still a headline
        font.family: FluidTokens.deckSans
        font.pixelSize: 260 // scale: the board's poster name, to the sheet's depth
        font.weight: Font.ExtraBold
        font.letterSpacing: -6 // scale: about −0.03em
        color: root.pick ? (root.pick.blocked ? Qt.alpha(root.ink.white, 0.45) : root.ink.white) : Qt.alpha(root.ink.white, 0.35) // scale: quiet when blocked or empty
    }
    // What it is and what Enter does with it.
    Caption {
        id: what
        objectName: "launcherWhat"
        x: 0; y: poster.y + poster.height + 4 // scale: under the name
        width: poster.width
        opacity: pickIn.value
        text: !root.pick ? "" : String(root.selected + 1).padStart(2, "0") + " — "
              + Layout.enterLine(root.pick).replace(/↵ (\w+)$/, (m, w) => "↵ " + w.toLowerCase())
        color: root.pick?.blocked ? Design.accent : Qt.alpha(root.ink.white, 0.6) // scale: second ink
    }
    // The keys: launch the pick, or close.
    DeckBezel {
        anchors.right: tate.left; anchors.rightMargin: 40 // scale: a gutter
        y: what.y - 10 // scale: on the caption's line
        Repeater {
            model: [
                { id: "launch", label: "起動", glyph: "↵", name: qsTr("Launch") },
                { id: "close", label: "閉じる", glyph: "⎋", name: qsTr("Close") }
            ]
            DeckKey {
                id: key
                required property var modelData
                objectName: "launcherKey-" + modelData.id
                implicitWidth: 72 // scale: the design's key
                text: modelData.name
                enabled: modelData.id === "close" || !!root.pick && root.pick.ready !== false
                focusPolicy: Qt.NoFocus
                onClicked: modelData.id === "launch" ? root.launch(root.selected) : root.close()
                Column {
                    spacing: 4 // scale: glyph to label
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: key.modelData.glyph
                        textFormat: Text.PlainText
                        color: Qt.alpha(root.ink.white, key.enabled ? 0.91 : 0.35) // scale: the key's glyph
                        font.family: FluidTokens.deckSans
                        font.pixelSize: 16 // scale: the design's glyph
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: key.modelData.label
                        textFormat: Text.PlainText
                        color: Qt.alpha(root.ink.white, 0.72) // scale: the key's print
                        font.family: FluidTokens.deckMincho
                        font.pixelSize: 12; font.letterSpacing: 2 // scale: 12 px Mincho, 0.16em
                    }
                }
            }
        }
    }

    // The index: the other results under a rule, in columns; a click launches one. It rises out of the rule on open.
    Appear { id: indexIn; shown: true; scope: root; name: "launcher.index"; distance: 16 } // scale: a line's rise
    Rectangle {
        id: rule
        y: root.height - 96 // scale: the index's depth
        width: parent.width; height: 1 // scale: the rule
        color: Qt.alpha(root.ink.white, 0.5) // scale: the rule's ink
        transform: Scale { xScale: indexIn.value }
    }
    Row {
        y: rule.y + 16 // scale: under the rule
        width: parent.width
        spacing: 24 // scale: the grid's gutter
        opacity: indexIn.value
        transform: indexIn.shift
        Repeater {
            model: root.others
            AbstractButton {
                id: entry
                required property var modelData
                objectName: "launcherIndexRow"
                width: (root.width - 4 * 24) / 5 // scale: five columns
                height: 72 // scale: an index entry
                hoverEnabled: true
                focusPolicy: Qt.NoFocus
                Accessible.name: modelData.row.name
                onClicked: root.launch(modelData.index)
                background: Item {
                    Rectangle {
                        y: parent.height - 1; width: parent.width; height: 1 // scale: a hairline
                        color: root.ink.white
                        visible: entry.hovered
                    }
                }
                contentItem: Column {
                    spacing: 4 // scale: caption leading
                    Caption { text: String(entry.modelData.index + 1).padStart(2, "0") }
                    Text {
                        width: entry.width
                        text: entry.modelData.row.name
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.family: FluidTokens.deckSans
                        font.pixelSize: 22; font.weight: Font.Bold // scale: the index's name
                        font.letterSpacing: -0.4 // scale: −0.02em
                        color: Qt.alpha(root.ink.white, entry.modelData.row.blocked ? 0.45 : 1) // scale: quiet when blocked
                    }
                    Caption {
                        width: entry.width
                        text: entry.modelData.row.description ?? ""
                        color: Qt.alpha(root.ink.white, 0.45) // scale: context ink
                    }
                }
            }
        }
    }

    // The wheel steps the pick, a result per notch.
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.move(event.angleDelta.y > 0 ? -1 : 1)
    }
}
