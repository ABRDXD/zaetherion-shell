import QtQuick
import qs.view.ui
import "LauncherLayout.js" as Layout

LauncherSession {
    id: root
    inputField: input
    implicitWidth: Layout.contentWidth
    implicitHeight: Layout.inputHeight + Layout.notice + Layout.chartHeight

    Item {
        id: line
        width: parent.width
        height: Layout.inputHeight
        FText {
            id: prompt
            anchors.verticalCenter: parent.verticalCenter
            technical: true
            text: root.page ? "> " + root.page.verb.toUpperCase() + " ›" : ">"
            color: Design.accent
            font.pixelSize: Design.control
        }
        TextInput {
            id: input
            objectName: "launcherInput"
            anchors.left: prompt.right
            anchors.leftMargin: 2 * Design.baseline
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            color: Design.ink
            selectionColor: Design.accent
            selectedTextColor: Design.islandFill
            font.family: Design.sans
            font.pixelSize: Design.readout
            clip: true
            focus: true
            onTextChanged: {
                if (!root.live) return;
                root.refusal = "";
                root.turn = 0;
                root.query();
            }
            Keys.onPressed: event => {
                const ctrl = event.modifiers & Qt.ControlModifier;
                if (event.key === Qt.Key_Down || ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N)) root.move(1);
                else if (event.key === Qt.Key_Up || ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P)) root.move(-1);
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.launch(root.selected);
                else if (event.key === Qt.Key_Escape) root.page ? root.closePage() : root.close();
                else if (event.key === Qt.Key_Backspace && root.page && input.text === "") root.closePage();
                else return;
                event.accepted = true;
            }
        }
        FText {
            anchors.left: input.left
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: root.page ? "CHOOSE" : "APPS"
            technical: true
            color: Design.faint
            font.pixelSize: Design.control
        }
    }
    FText {
        id: notice
        objectName: "launcherRefusal"
        y: Layout.inputHeight
        height: Layout.notice
        verticalAlignment: Text.AlignVCenter
        technical: true
        text: root.refusal
        color: Design.danger
        font.pixelSize: Design.caption
    }

    LauncherOrbit {
        id: orbit
        objectName: "launcherOrbit"
        y: Layout.inputHeight + Layout.notice
        width: parent.width
        height: Layout.chartHeight
        results: root.results
        turn: root.turn
        onChosen: index => root.launch(index)
        onStep: by => root.move(by)
    }
    FText {
        anchors.horizontalCenter: orbit.horizontalCenter
        y: orbit.y + Layout.orbitY - height / 2
        visible: root.results.length === 0 && input.text !== ""
        technical: true
        text: "> NO BODIES IN RANGE"
        color: Design.faint
        font.pixelSize: Design.caption
    }
}
