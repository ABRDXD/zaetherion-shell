import QtQuick
import qs.view.ui

// The palette's grain (Design.grain; Sumi asks for the lock's): the lock's still noise over whatever it covers, so
// the panel and the bare desktop read as the same print as the lock. Nothing on the software renderer.
LockGrain {
    readonly property bool hardware: GraphicsInfo.api !== GraphicsInfo.Software && GraphicsInfo.api !== GraphicsInfo.Unknown
    visible: hardware && Design.grain > 0 && !Design.fluid // Fluid keeps its own look (Impasto)
    opacity: Design.grain
    enabled: false
}
