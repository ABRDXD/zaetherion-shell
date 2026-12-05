pragma ComponentBehavior: Bound
import QtQuick
import qs.view.cues
import qs.view.ui

FocusScope {
    id: menu
    focus: true
    required property bool fluid
    required property string fontFamily
    signal chosen(string label)
    signal dismissed()
    // Z86's four, and since 24 Nov a fifth for showing or hiding the widgets (owner); the rail and dividers follow.
    property var labels: ["Edit widgets", "Wallpaper", "Theme", "Settings"]
    readonly property int last: Math.max(1, labels.length - 1)
    readonly property int rowHeight: fluid ? 47 : 44
    readonly property int inset: fluid ? 9 : 8
    // The desktop's colours and type (P4.1); today's values, Astra's to map onto roles.
    readonly property DesktopLook look: DesktopLook { fluid: menu.fluid }
    readonly property int labelSize: look.menuLabelSize
    readonly property color paper: look.menuPaper
    property int current: 0
    // How far the sheet has come in (0…1, DesktopSheet's presence). With carry's follow-through (Z247) the rows
    // unfold after it from the top, each a step behind the one above; at 1 every row is at rest.
    property real unfold: 1
    readonly property bool following: Motion.language === "carry" && Motion.follow
    readonly property real lag: 0.15  // scale: each row's delay as a share of the sheet's arrival, open for Astra
    // Angular's amber band and Fluid's lilac highlight follow the theme's accent (owner, 24 Nov).
    property color accent: Design.accent
    readonly property color onAccent: look.readable(accent)
    implicitWidth: fluid ? 232 : 242
    implicitHeight: 2 * inset + labels.length * rowHeight
    Accessible.role: Accessible.PopupMenu
    Accessible.name: "Desktop"

    function step(delta) {
        current = (current + delta + labels.length) % labels.length;
    }
    Keys.onDownPressed: step(1)
    Keys.onUpPressed: step(-1)
    Keys.onEscapePressed: dismissed()
    Keys.onReturnPressed: chosen(labels[current])
    Keys.onEnterPressed: chosen(labels[current])
    Keys.onSpacePressed: chosen(labels[current])

    // Angular follows the control centre's clipped index; Fluid's four stops
    // sit along one arc, with the current action emerging from its left limb.
    function orbitX(t) { return 34 - 12 * Math.sin(Math.PI * t); }
    Canvas {
        anchors.fill: parent
        property color tint: menu.accent  // repaint when the theme changes
        onTintChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            c.beginPath();
            if (menu.fluid) {
                c.moveTo(53, 1);
                c.bezierCurveTo(25, 1, 2, 44, 2, height / 2);
                c.bezierCurveTo(2, height - 41, 24, height - 1, 54, height - 1);
                c.lineTo(width - 27, height - 1);
                c.quadraticCurveTo(width - 1, height - 1, width - 1, height - 28);
                c.lineTo(width - 1, 29);
                c.quadraticCurveTo(width - 1, 1, width - 27, 1);
            } else {
                c.moveTo(0, 0); c.lineTo(width, 0);
                c.lineTo(width, height - 25); c.lineTo(width - 6, height);
                c.lineTo(0, height);
            }
            c.closePath(); c.fillStyle = menu.look.menuStock; c.fill();
            if (menu.fluid) {
                c.strokeStyle = Qt.alpha(menu.accent, 0.7); c.lineWidth = 1; c.stroke();
                c.beginPath();
                for (let n = 0; n <= 32; ++n) {
                    const t = n / 32;
                    const y = menu.inset + menu.rowHeight * (0.5 + menu.last * t);
                    if (!n) c.moveTo(menu.orbitX(t), y); else c.lineTo(menu.orbitX(t), y);
                }
                c.strokeStyle = Qt.alpha(menu.accent, 0.5); c.stroke();
            } else {
                c.fillStyle = menu.accent; c.fillRect(0, 0, 49, 3);
                c.fillStyle = menu.look.menuRule; c.fillRect(49, 0, width - 49, 1);
            }
        }
    }

    Repeater {
        model: menu.labels
        Item {
            id: row
            required property string modelData
            required property int index
            readonly property bool selected: menu.current === index
            readonly property real arrived: !menu.following ? 1
                : Math.max(0, Math.min(1, menu.unfold * (1 + menu.lag * menu.last) - menu.lag * index))
            y: menu.inset + index * menu.rowHeight
            opacity: arrived
            transform: Translate { y: (row.arrived - 1) * menu.rowHeight / 2 }
            width: menu.width
            height: menu.rowHeight
            objectName: "desktopAction" + index
            Accessible.role: Accessible.MenuItem
            Accessible.name: modelData
            Accessible.onPressAction: menu.chosen(modelData)
            Canvas {
                anchors.fill: parent
                property bool highlighted: row.selected
                onHighlightedChanged: requestPaint()
                property color tint: menu.accent  // repaint when the theme changes
                onTintChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    if (menu.fluid) {
                        const x = menu.orbitX(row.index / menu.last);
                        if (row.selected) {
                            c.beginPath(); c.moveTo(x + 8, height / 2);
                            c.bezierCurveTo(x + 20, height / 2, 40, 3, 61, 3);
                            c.lineTo(width - 30, 3);
                            c.bezierCurveTo(width - 3, 3, width - 3, height - 3, width - 30, height - 3);
                            c.lineTo(61, height - 3);
                            c.bezierCurveTo(41, height - 3, x + 20, height / 2, x + 8, height / 2);
                            c.fillStyle = menu.accent; c.fill();
                        }
                        c.beginPath(); c.arc(x, height / 2, row.selected ? 5 : 3, 0, 2 * Math.PI);
                        c.fillStyle = row.selected ? menu.look.menuNode : Qt.alpha(menu.accent, 0.6); c.fill();
                    } else if (row.selected) {
                        c.beginPath(); c.moveTo(7, 2); c.lineTo(width - 9, 2);
                        c.lineTo(width - 18, height - 2); c.lineTo(7, height - 2);
                        c.closePath(); c.fillStyle = menu.accent; c.fill();
                    } else if (row.index < menu.last) {
                        c.fillStyle = menu.look.menuDivider; c.fillRect(19, height - 1, width - 41, 1);
                    }
                }
            }
            Text {
                x: menu.fluid ? 58 : 21
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData
                font.family: menu.fontFamily
                font.pixelSize: menu.labelSize
                font.weight: row.selected ? Font.DemiBold : Font.Normal
                color: row.selected ? menu.onAccent : menu.paper
            }
            // A cut-out arrow marks the active Angular index row.
            Canvas {
                visible: !menu.fluid && row.selected
                x: parent.width - 48; anchors.verticalCenter: parent.verticalCenter
                width: 16; height: 12
                property color tint: menu.accent  // repaint when the theme changes
                onTintChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height); c.beginPath();
                    c.moveTo(1, 6); c.lineTo(13, 6);
                    c.moveTo(8, 1); c.lineTo(13, 6); c.lineTo(8, 11);
                    c.lineWidth = 2; c.strokeStyle = menu.onAccent; c.stroke();
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: menu.current = row.index
                onClicked: menu.chosen(row.modelData)
            }
        }
    }
}
