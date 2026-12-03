// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L O C K   M E D I A                                                    │
// │   what is playing, on the lock · the cover, and the lyrics beside it     │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-03: feather the edges of the lock's lyric sheet.

import QtQuick.Effects

MultiEffect {
    maskEnabled: true
    maskThresholdMin: 0.5; maskSpreadAtMin: 1 // scale: upstream soft lyric edges
}
