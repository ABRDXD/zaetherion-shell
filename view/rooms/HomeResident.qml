import qs.core.client
import qs.view.contract
import qs.view.faces
import qs.view.cues
import qs.view.shell
import qs.view.strata
import qs.view.ui
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

// The resident (owner, 6 Dec 2026: "keep a section for my pfp ... that's the part I love"): Home's portrait block from
// before Z256, kept as it was: the square portrait in a 78° parallelogram with its offset signal frame and pointer
// drift, edit and lock on its corners, RESIDENT 01, the name plate, user@host and the uptime.
ColumnLayout {
    id: root
    required property HomeSession session
    // Home's page is narrow: the portrait steps down from 200 to 160.
    property bool narrow: false
    Layout.alignment: Qt.AlignTop
    spacing: 10 // scale: the portrait over its plate
    Item {
        id: portrait
        // A 78° parallelogram (Plane slant 3): the top edge sits `run` right of the bottom one.
        readonly property real side: root.narrow ? 160 : 200 // scale: the portrait's side
        readonly property real run: side * -Design.shear
        readonly property real offset: 12
        // The shear about the top-left that Plane uses: x' = x - shear·y + run.
        readonly property matrix4x4 lean: Qt.matrix4x4(1, Design.shear, 0, run, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
        Layout.preferredWidth: side + run + offset
        Layout.preferredHeight: side + offset
        // The frame is the same parallelogram, down and left of the picture, like the Media cover.
        Rectangle {
            x: 0
            y: portrait.offset
            width: portrait.side
            height: portrait.side
            transformOrigin: Item.TopLeft
            transform: Matrix4x4 { matrix: portrait.lean }
            color: "transparent"
            border.width: 1
            border.color: Qt.alpha(Design.accent, pointer.containsMouse ? 1 : 0.7) // scale: the frame at rest and under the pointer
            antialiasing: true
        }
        // The picture is clipped to the parallelogram; the image inside is sheared back so it stays upright.
        Item {
            id: picture
            x: portrait.offset
            y: 0
            width: portrait.side
            height: portrait.side
            clip: true
            transform: Matrix4x4 { matrix: portrait.lean }
            Item {
                width: portrait.side + portrait.run
                height: portrait.side
                transform: Matrix4x4 {
                    matrix: Qt.matrix4x4(1, -Design.shear, 0, -portrait.run, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                }
                FHalftone {
                    anchors.fill: parent
                    visible: profileImage.status !== Image.Ready
                }
                FadeImage {
                    id: profileImage
                    anchors.fill: parent
                    anchors.margins: -5
                    source: Config.options.profile.avatarPicture || Quickshell.env("HOME") + "/.face"
                    sourceSize: Qt.size(Math.ceil(width * (root.QsWindow.window?.screen?.devicePixelRatio ?? 1)), Math.ceil(height * (root.QsWindow.window?.screen?.devicePixelRatio ?? 1)))
                    asynchronous: true
                    cache: false
                    fillMode: Image.PreserveAspectCrop
                    transform: Translate {
                        x: !Motion.reduced && pointer.containsMouse ? (pointer.mouseX / pointer.width - .5) * -7 : 0
                        y: !Motion.reduced && pointer.containsMouse ? (pointer.mouseY / pointer.height - .5) * -7 : 0
                        Tween on x {
                            scope: root
                            NumberAnimation {
                                duration: Motion.settle
                                easing.type: Motion.roles.settle.easing
                            }
                        }
                        Tween on y {
                            scope: root
                            NumberAnimation {
                                duration: Motion.settle
                                easing.type: Motion.roles.settle.easing
                            }
                        }
                    }
                }
            }
        }
        MouseArea {
            id: pointer
            x: portrait.offset
            width: portrait.side + portrait.run
            height: portrait.side
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
        }
        // Edit and lock sit on the top corners, upright, inside the slanted edges.
        FButton {
            x: portrait.offset + portrait.run + 6
            y: 8
            implicitWidth: 30
            implicitHeight: 30
            iconSize: 18
            objectName: "home.profile"
            symbol: "edit"
            hint: "Edit profile"
            baseColor: Qt.alpha(Design.background, 0.94) // scale: the corner key's ground
            outlineColor: Qt.alpha(Design.ink, 0.42) // scale: the corner key's outline
            onClicked: root.session.editProfile()
        }
        FButton {
            x: portrait.offset + portrait.side + portrait.run - width - 14
            y: 8
            implicitWidth: 30
            implicitHeight: 30
            iconSize: 18
            objectName: "home.lock"
            symbol: "lock"
            hint: "Lock session"
            baseColor: Qt.alpha(Design.background, 0.94) // scale: the corner key's ground
            outlineColor: Qt.alpha(Design.ink, 0.42) // scale: the corner key's outline
            onClicked: {
                root.session.lock();
            }
        }
    }
    ColumnLayout {
        Layout.leftMargin: portrait.offset
        Layout.maximumWidth: portrait.side + portrait.run
        spacing: 3 // scale: the plate's lines
        FText {
            text: "RESIDENT 01"
            technical: true
            color: Design.accent
        }
        Item {
            Layout.preferredWidth: Math.min(portrait.side + portrait.run, resident.implicitWidth + 30)
            Layout.preferredHeight: 32
            Plane { anchors.fill: parent; role: "ink"; slant: 3; backing: true }
            FText {
                id: resident
                x: 13
                width: parent.width - 26
                anchors.verticalCenter: parent.verticalCenter
                text: Config.options.profile.displayName || root.session.host.system.user
                headline: true
                font.pixelSize: Design.readout
                font.weight: Font.Black
                color: Design.onInk ?? Design.background
            }
        }
        FText {
            Layout.fillWidth: true
            text: root.session.host.system.user + "@" + root.session.host.system.hostname
            technical: true
            color: Design.muted
        }
        FText {
            text: "UP FOR " + Math.floor(root.session.uptimeMinutes / 60) + "H " + root.session.uptimeMinutes % 60 + "M"
            technical: true
            color: Design.muted
        }
    }
}
