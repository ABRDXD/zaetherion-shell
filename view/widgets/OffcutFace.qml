pragma ComponentBehavior: Bound
import QtQuick
import qs.view.ui
import qs.view.cues
import "ClockWords.js" as Words
import "Tone.js" as Tone

// The Fluid desktop clock: Astra's Offcut (tools/widget-study/OffcutClock.qml, kept for Fluid 23 Nov), the full
// Anurati weekday over the written date and the time, on a 780 × 209 sheet that the caller scales.
Item {
    id: face
    readonly property alias clockLabel: time
    required property string dayFamily
    required property string detailFamily
    required property date now
    property var settings: ({})
    readonly property int trackingOffset: Words.tracking(settings.spacing)
    readonly property bool briefDate: settings.date === "short"
    // The wallpaper's brightness under the clock (WallpaperTone), -1 while unknown; read by the "auto" ink only.
    property real wallpaperTone: -1
    // "auto", the default (owner, 25 Nov; audit F3): the chosen palette's ink or background, whichever reads on the
    // wallpaper under the clock; the palette's ink until that is measured.
    readonly property color typeInk: settings.ink !== "auto" ? Words.ink(settings.ink, true)
        : wallpaperTone < 0 ? Design.ink
        : Design.inkOn(Tone.ground(wallpaperTone), Design.background, Design.ink)
    readonly property int daySize: 82
    readonly property int detailSize: 18
    implicitWidth: 780
    implicitHeight: 209

    Item {
        id: sheet
        width: 780
        height: 209
        anchors.centerIn: parent
        scale: Math.min(face.width / width, face.height / height)
        Text {
            id: day
            objectName: "weekday"
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -14
            text: Words.weekday(face.now)
            font.family: face.dayFamily
            font.pixelSize: face.daySize
            font.letterSpacing: 15 + face.trackingOffset
            color: face.typeInk
            opacity: 0   // measured and read here; drawn by its Replace, so a new day carries in at midnight (Z247)
        }
        Replace {
            anchors.centerIn: day
            width: sheet.width; height: day.height
            value: day.text; axis: "y"; sense: 1; fluid: true; name: "clock.day"
            delegate: Text { property var value; text: value ?? ""; horizontalAlignment: Text.AlignHCenter; font: day.font; color: day.color }
        }
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: day.bottom
            anchors.topMargin: 5
            width: date.implicitWidth + 30 + time.implicitWidth
            Text {
                id: date
                objectName: "todayDate"
                text: Words.dateLabel(face.now, true, face.briefDate)
                font.family: face.detailFamily
                font.pixelSize: face.detailSize
                color: day.color
                opacity: 0   // drawn by its Replace (Z247)
            }
            Replace {
                x: date.x; y: date.y; width: date.implicitWidth + 40; height: date.height
                value: date.text; axis: "y"; sense: 1; fluid: true; name: "clock.date"; order: 1
                delegate: Text { property var value; text: value ?? ""; font: date.font; color: day.color }
            }
            Text {
                id: time
                objectName: "timeLabel"
                anchors.right: parent.right
                text: Words.timeLabel(face.now, face.settings.hours === 12 ? 12 : 24)
                font.family: face.detailFamily
                font.pixelSize: face.detailSize
                color: day.color
                opacity: 0   // measured and read here; drawn by its figures, which replace each minute (Z247)
            }
            Figures {
                anchors.right: parent.right
                text: time.text; fluid: true; name: "clock.minute"
                delegate: Text { property var value; text: value ?? ""; font: time.font; color: day.color }
            }
        }
    }
}
