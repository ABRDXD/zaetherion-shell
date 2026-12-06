import QtQuick
import QtQuick.Shapes
import qs.view.ui

// What the palette lays over the panel and the bare desktop, as the lock lays it over its poster: the vignette
// (Design.relief: the edges darken to the lock's 0.4) and the grain (Design.grain). Angular only; Fluid keeps Impasto.
Item {
    id: root
    enabled: false
    Shape {
        anchors.fill: parent
        visible: Design.relief > 0 && !Design.fluid
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: root.width / 2; centerY: root.height * 0.45 // scale: the lock's centre sits a little high
                focalX: centerX; focalY: centerY
                centerRadius: Math.hypot(root.width, root.height) / 2
                GradientStop { position: 0.4; color: "transparent" } // scale: the lock's clear middle
                GradientStop { position: 1; color: Qt.alpha("#000000", 0.4 * Design.relief) } // scale: the lock's toned vignette
            }
            PathRectangle { width: root.width; height: root.height }
        }
    }
    PaletteGrain { anchors.fill: parent }
}
