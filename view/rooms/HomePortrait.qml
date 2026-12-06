import qs.view.cues
import qs.view.fluid
import qs.view.shell
import qs.view.ui
import QtQuick
import Quickshell

// The resident (Z259, kept from Home before Z256): a square portrait leaning at 78°, its frame offset down and left,
// edit and lock on its top corners, and under it the resident's plate. Shapes as they were; colours are the lock's.
Column {
    id: root
    required property HomeSession session
    readonly property var ink: FluidTokens.deck
    // A 78° parallelogram (Plane slant 3): the top edge sits `run` right of the bottom one.
    property real side: 200 // scale: the portrait at full size
    readonly property real run: side * -Design.shear
    readonly property real offset: 12 // scale: the frame's offset
    // The shear about the top-left that Plane uses: x' = x - shear·y + run.
    readonly property matrix4x4 lean: Qt.matrix4x4(1, Design.shear, 0, run, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
    spacing: 10 // scale: portrait to plate

    Item {
        id: portrait
        width: root.side + root.run + root.offset
        height: root.side + root.offset
        Rectangle {
            y: root.offset
            width: root.side; height: root.side
            transformOrigin: Item.TopLeft
            transform: Matrix4x4 { matrix: root.lean }
            color: "transparent"
            border.width: 1
            border.color: Qt.alpha(root.ink.white, pointer.containsMouse ? 1 : 0.7) // scale: the frame's ink
            antialiasing: true
        }
        // The picture is clipped to the parallelogram; the image inside is sheared back so it stays upright.
        Item {
            x: root.offset
            width: root.side; height: root.side
            clip: true
            transform: Matrix4x4 { matrix: root.lean }
            Item {
                width: root.side + root.run; height: root.side
                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -Design.shear, 0, -root.run, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                FHalftone {
                    anchors.fill: parent
                    visible: picture.status !== Image.Ready
                    ink: Qt.alpha(root.ink.white, 0.2) // scale: the halftone's ink
                }
                FadeImage {
                    id: picture
                    objectName: "home.picture"
                    anchors.fill: parent
                    anchors.margins: -5 // scale: room for the parallax
                    source: Config.options.profile.avatarPicture || Quickshell.env("HOME") + "/.face"
                    sourceSize: Qt.size(Math.ceil(width * (root.QsWindow.window?.screen?.devicePixelRatio ?? 1)), Math.ceil(height * (root.QsWindow.window?.screen?.devicePixelRatio ?? 1)))
                    asynchronous: true
                    cache: false
                    fillMode: Image.PreserveAspectCrop
                    // The picture leans away from the pointer, a little.
                    transform: Translate {
                        x: !Motion.reduced && pointer.containsMouse ? (pointer.mouseX / pointer.width - .5) * -7 : 0 // scale: the parallax
                        y: !Motion.reduced && pointer.containsMouse ? (pointer.mouseY / pointer.height - .5) * -7 : 0 // scale: the parallax
                        Tween on x { scope: root; NumberAnimation { duration: Motion.settle; easing.type: Motion.roles.settle.easing } }
                        Tween on y { scope: root; NumberAnimation { duration: Motion.settle; easing.type: Motion.roles.settle.easing } }
                    }
                }
            }
        }
        MouseArea {
            id: pointer
            x: root.offset
            width: root.side + root.run; height: root.side
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
        }
        // Edit and lock sit on the top corners, upright, inside the slanted edges.
        PrintKey {
            objectName: "home.profile"
            x: root.offset + root.run + 6; y: 8 // scale: inside the slanted edge
            implicitWidth: 30; implicitHeight: 30; iconSize: 18 // scale: the corner keys
            symbol: "edit"
            hint: qsTr("Edit profile")
            onClicked: root.session.editProfile()
        }
        PrintKey {
            objectName: "home.lock"
            x: root.offset + root.side + root.run - width - 14; y: 8 // scale: inside the slanted edge
            implicitWidth: 30; implicitHeight: 30; iconSize: 18 // scale: the corner keys
            symbol: "lock"
            hint: qsTr("Lock session")
            onClicked: root.session.lock()
        }
    }
    // The resident's plate: RESIDENT 01, the name on a slanted paper plate, user@host and the uptime.
    Column {
        x: root.offset
        width: root.side + root.run
        spacing: 3 // scale: the plate's leading
        FText {
            text: "RESIDENT 01"
            technical: true
            color: Qt.alpha(root.ink.white, 0.6) // scale: the second ink
        }
        Item {
            id: plate
            readonly property real run: height * -Design.shear
            width: Math.min(parent.width, resident.implicitWidth + 30) // scale: the plate's margins
            height: 32 // scale: the plate's height
            // The same 78° lean as the portrait (Plane slant 3), in paper.
            Rectangle {
                width: plate.width - plate.run
                height: plate.height
                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, Design.shear, 0, plate.run, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                color: root.ink.obi
                antialiasing: true
            }
            FText {
                id: resident
                x: 13 // scale: inside the slant
                width: parent.width - 26 // scale: inside both slants
                anchors.verticalCenter: parent.verticalCenter
                text: Config.options.profile.displayName || root.session.host.system.user
                headline: true
                elide: Text.ElideRight
                font.pixelSize: Design.readout
                font.weight: Font.Black
                color: root.ink.obiInk
            }
        }
        FText {
            width: parent.width
            text: root.session.host.system.user + "@" + root.session.host.system.hostname
            technical: true
            elide: Text.ElideRight
            color: Qt.alpha(root.ink.white, 0.45) // scale: the context ink
        }
        FText {
            text: "UP FOR " + Math.floor(root.session.uptimeMinutes / 60) + "H " + root.session.uptimeMinutes % 60 + "M"
            technical: true
            color: Qt.alpha(root.ink.white, 0.45) // scale: the context ink
        }
    }
}
