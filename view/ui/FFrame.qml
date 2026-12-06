
// The observatory's palette applied to the desktop's shared geometry primitive.
CutCornerFrame {
    // Interior angularity is shear, never chamfers. Outer host owns its curve.
    chamfered: false
    radius: Design.radiusControl
    fillColor: Design.surface
    lineColor: Design.line
    relief: Design.relief
}
