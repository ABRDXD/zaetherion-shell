import QtQuick
import qs.core.client

// One binding per view process; a lost connection cannot strand a transient preview. Also ATGCL (Design.generated),
// as the core keeps it.
QtObject {
    id: root
    required property CoreClient core
    property Binding colours: Binding {
        target: Design
        property: "selection"
        value: root.core.connected ? root.core.paletteData?.colors ?? null : root.core.paletteData?.savedColors ?? null
    }
    property Binding generated: Binding {
        target: Design
        property: "generated"
        value: root.core.paletteData?.generated === true
    }
}
