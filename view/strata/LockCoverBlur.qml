// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L O C K   S U R F A C E                                                │
// │   lock surface for one screen · blurred desktop behind                   │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-03: the cover wash for a downsampled Fluid lock surface.

import QtQuick.Effects

MultiEffect {
    blurEnabled: true
    blur: 1; blurMax: 24 // scale: upstream cover blur at one tenth resolution
    autoPaddingEnabled: false
}
