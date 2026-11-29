pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.view.ui
import qs.view.shell
import qs.view.idle

Scope {
    id: fixture
    readonly property bool fluid: Quickshell.env("IDLE_FORM") === "fluid"
    readonly property var palettes: JSON.parse(Quickshell.env("IDLE_PALETTES"))
    readonly property var frames: JSON.parse(Quickshell.env("IDLE_FRAMES"))
    property int frame: 0
    property bool awake: false
    readonly property var sections: [["palette","PALETTE"],["wallpaper","WALLPAPER"],["presets","PRESETS"],
        ["island","ISLAND"],["notifications","NOTIFICATIONS"],["clips","CLIPS"],
        ["wifi","WI-FI"],["bluetooth","BLUETOOTH"],["idle","IDLE"]]
    Component.onCompleted: {
        Design.form = fluid ? "fluid" : "angular"
        Design.selection = palettes[frames[0].palette]
    }
    onFrameChanged: Design.selection = palettes[frames[frame].palette]
    FloatingWindow {
        implicitWidth: 1080; implicitHeight: 620; visible: true
        Rectangle {
            id: scene
            anchors.fill: parent; color: Design.background
            Loader {
                x: fixture.fluid ? 0 : 16; y: fixture.fluid ? 0 : 16
                width: fixture.fluid ? 248 : 184; height: parent.height - 2*y
                sourceComponent: fixture.fluid ? limb : cutline
                Component { id: cutline; SettingsNavigation { sections: fixture.sections; section: "idle" } }
                Component { id: limb; LimbNavigation { sections: fixture.sections; section: "idle" } }
            }
            Loader {
                id: content
                x: fixture.fluid ? 284 : 238; y: 32; width: parent.width-x-40; height: parent.height-64
                readonly property var stateFrame: fixture.frames[fixture.frame]
                sourceComponent: fixture.frames[0].room === true ? roomPage : previousPage
                Component {
                    id: roomPage
                    IdleSettings {
                        mediaPlaying: content.stateFrame.reason === "media" || content.stateFrame.both === true
                        applicationInhibited: content.stateFrame.reason === "app" || content.stateFrame.both === true
                        elapsedSeconds: content.stateFrame.elapsed
                        nextStage: content.stateFrame.stage ?? 0
                        stayAwake: fixture.awake || content.stateFrame.reason === "caffeine"
                        reducedMotion: content.stateFrame.sample >= 0 || content.stateFrame.reduced === true
                        holdProgress: content.stateFrame.sample >= 0 ? content.stateFrame.sample : paused ? 1 : 0
                        onStayAwakeRequested: enabled => fixture.awake = enabled
                    }
                }
                Component {
                    id: previousPage
                    IdlePage {
                        reason: content.stateFrame.reason
                        sample: content.stateFrame.sample
                        elapsed: content.stateFrame.elapsed ?? -1
                        stayAwake: fixture.awake || reason === "caffeine"
                        reduced: content.stateFrame.reduced === true
                        onToggleRequested: fixture.awake = !fixture.awake
                    }
                }
            }
        }
    }
    Timer {
        id: capture
        interval: fixture.frame === 0 || fixture.frames[fixture.frame].palette !== fixture.frames[fixture.frame-1].palette ? 650 : 55; running: true
        onTriggered: scene.grabToImage(result => {
            if (!result.saveToFile(Quickshell.env("IDLE_OUTPUT")+"/"+fixture.frame+".png")) {
                Qt.exit(1)
                return
            }
            if (fixture.frame+1 === fixture.frames.length) Qt.quit()
            else { fixture.frame++; capture.restart() }
        })
    }
}
