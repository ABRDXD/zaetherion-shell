import QtQuick
import Quickshell
import Quickshell.Wayland
// Spike: freeze each output with ScreencopyView, then put up WlSessionLock showing that freeze as its first frame.
// ZT_MODE=before: capture before locking, move the capture into the lock surface. ZT_MODE=inside: capture from inside the lock surface.
ShellRoot {
  id: r
  readonly property string mode: Quickshell.env("ZT_MODE") || "before"
  property double t0: Date.now()
  property bool want: false
  property int ready: 0
  function stamp(what) { console.log("SPIKE " + (Date.now() - t0) + " ms " + what) }

  // The "desktop": green, with a white bar that runs across so any live frame differs from a frozen one.
  Variants {
    model: Quickshell.screens
    PanelWindow {
      id: desk
      required property var modelData
      screen: modelData
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      color: "#00a050"
      Rectangle { id: bar; width: 40; height: desk.height; color: "white"
        NumberAnimation on x { from: 0; to: desk.width - 40; duration: 2000; loops: Animation.Infinite } } // scale: about one quarter-scale pixel a frame
      Text { anchors.centerIn: parent; text: "DESKTOP " + desk.modelData.name; color: "black"; font.pixelSize: 90 } // scale: a spike harness, read by eye in the recording
      ScreencopyView {
        id: freeze
        objectName: "freeze-" + desk.modelData.name
        anchors.fill: parent
        opacity: 0
        captureSource: r.mode === "before" && r.want ? desk.modelData : null
        live: false
        paintCursor: false
        onHasContentChanged: if (hasContent) { r.stamp("captured " + desk.modelData.name); r.ready++ }
        Component.onCompleted: r.freezes[desk.modelData.name] = freeze
      }
    }
  }
  property var freezes: ({})
  property bool late: false
  // A screen that is not drawing (hidden, off) never answers: lock anyway.
  Timer { interval: 150; running: r.want; onTriggered: { r.stamp("deadline"); r.late = true } } // scale: a drawing output answers in ~50 ms

  WlSessionLock {
    id: lock
    locked: r.mode === "before" ? (r.ready >= (parseInt(Quickshell.env("ZT_NEED")) || Quickshell.screens.length) || r.late) : r.want
    onSecureChanged: r.stamp("secure=" + secure)
    WlSessionLockSurface {
      id: surf
      color: "black"
      Item { id: slot; anchors.fill: parent }
      ScreencopyView {
        anchors.fill: parent
        visible: r.mode === "inside"
        captureSource: r.mode === "inside" && surf.screen ? surf.screen : null
        live: false
        onHasContentChanged: if (hasContent) r.stamp("inside captured " + surf.screen.name)
      }
      // The lock's own mark, over the freeze: magenta band at the top.
      Rectangle { z: 2; width: parent.width; height: 60; color: "#ff00ff" } // scale: frames.py reads row 5 of 270
      onScreenChanged: if (screen) {
        r.stamp("surface " + surf.screen.name);
        const f = r.freezes[surf.screen.name];
        if (r.mode === "before" && f) { f.parent = slot; f.opacity = 1; }
      }
    }
  }
  Timer { interval: 2500; running: true; onTriggered: { r.stamp("lock requested"); r.want = true } } // scale: the desktop has drawn and the recorder runs
  Timer { interval: 6500; running: true; onTriggered: { r.stamp("unlock"); lock.locked = false; Qt.callLater(Qt.quit) } } // scale: four seconds locked
}
