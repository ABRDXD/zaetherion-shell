pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui

Item {
    id: page
    required property var entry
    required property int ordinal
    required property int count
    readonly property color base: Design.islandFill
    readonly property color accent: Design.accent
    readonly property color ink: Design.ink
    readonly property color writing: Design.readable(ink, base)
    readonly property bool filled: entry !== null

    Canvas {
        id: substrate
        anchors.fill: parent
        property var colors: [page.ink, page.base, page.accent]
        onColorsChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            const w = width, h = height;
            function tint(color, a) {
                return Qt.tint(page.base, Qt.alpha(color, a));
            }
            function poly(vertices, color) {
                c.beginPath();
                c.moveTo(vertices[0], vertices[1]);
                for (let i = 2; i < vertices.length; i += 2)
                    c.lineTo(vertices[i], vertices[i + 1]);
                c.closePath();
                c.fillStyle = color;
                c.fill();
            }
            function rule(x, y, x2, y2, color, weight) {
                c.beginPath();
                c.moveTo(x, y);
                c.lineTo(x2, y2);
                c.strokeStyle = color;
                c.lineWidth = weight;
                c.stroke();
            }
            poly([0, 14, 15, 0, w - 31, 0, w, 30, w, h - 19, w - 18, h, 0, h], page.base);
            c.clip();
            // Folded index occupies its own column, clear of the writing.
            poly([w - 106, 0, w, 0, w, h, w - 153, h], tint(page.accent, 0.20));
            poly([w - 84, 0, w, 0, w, 88, w - 109, 153], tint(page.accent, 0.33));
            poly([w - 84, 0, w - 31, 0, w, 30, w, 54, w - 91, 107], tint(page.accent, 0.55));
            for (let i = 0; i < 12; i++)
                rule(w - 101 + i * 9, 0, w - 148 + i * 9, h, Qt.alpha(page.accent, 0.19), 0.8); // scale: approved ink density in the printed margin and folds.
            poly([w - 115, 83, w, 62, w, 139, w - 132, 160], page.accent);
            poly([w - 132, 160, w - 115, 166, w - 115, 157], tint(page.accent, 0.45));
            for (let i = 0; i < 4; i++)
                rule(32, 137 + i * 28, w - 133 - i * 5, 137 + i * 28, Qt.alpha(page.ink, 0.14), 0.7); // scale: approved ink density in the printed margin and folds.
            rule(18, 39, 18, h - 22, Qt.alpha(page.accent, 0.42), 0.8); // scale: approved ink density in the printed margin and folds.
            for (let j = 0; j < 5; j++)
                rule(14, 52 + j * 32, 21, 52 + j * 32, page.accent, 1);
            rule(14, 1, w - 32, 1, Qt.alpha(page.accent, 0.69), 1); // scale: approved ink density in the printed margin and folds.

        }
    }
    component Label: Text {
        textFormat: Text.PlainText
        font.family: Design.mono
        font.pixelSize: 13 // scale: type fits the uniformly scaled reference sheet.
        font.letterSpacing: 1.1
        color: page.writing
    }
    Label {
        x: 34
        y: 18
        text: "NOTES"
        color: Design.readable(page.accent, page.base)
    }
    Text {
        x: 30
        y: 42
        width: 313
        text: page.filled ? (page.entry.title ?? "") : "No notes"
        textFormat: Text.PlainText
        color: page.writing
        font.family: Design.sans
        font.pixelSize: 44 // scale: type fits the uniformly scaled reference sheet.
        font.weight: Font.Bold
        font.letterSpacing: -0.9
        maximumLineCount: 1
        elide: Text.ElideRight
    }
    Text {
        x: 33
        y: 107
        width: 294
        text: page.entry?.body ?? ""
        textFormat: Text.PlainText
        color: page.writing
        font.family: Design.sans
        font.pixelSize: 21 // scale: type fits the uniformly scaled reference sheet.
        lineHeightMode: Text.FixedHeight
        lineHeight: 28
        wrapMode: Text.Wrap
        maximumLineCount: 4
        elide: Text.ElideRight
    }
    Text {
        visible: page.filled
        x: page.width - 112
        y: 72
        width: 105
        text: page.ordinal.toString().padStart(2, "0")
        horizontalAlignment: Text.AlignHCenter
        color: Design.inkOn(page.accent, page.base, page.ink)
        font.family: Design.sans
        font.weight: Font.Black
        font.pixelSize: 62 // scale: type fits the uniformly scaled reference sheet.
        font.letterSpacing: -2
    }
    Label {
        visible: page.filled
        x: page.width - 102
        y: page.height - 45
        text: "OF  " + page.count.toString().padStart(2, "0")
        color: Design.readable(page.ink, Qt.tint(page.base, Qt.alpha(page.accent, 0.20))) // scale: approved ink density in the printed margin and folds.
    }
}
