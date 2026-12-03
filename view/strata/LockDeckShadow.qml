import QtQuick.Effects

// The lock deck: the hours' soft shadow (0 10 px 40 px, 0.45 black in the design).
MultiEffect {
    shadowEnabled: true
    shadowBlur: 1; blurMax: 40 // scale: the design's 40 px shadow
    shadowVerticalOffset: 10 // scale: the design's 10 px drop
    shadowOpacity: 0.45 // scale: the design's shadow strength
}
