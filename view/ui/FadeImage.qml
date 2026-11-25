import QtQuick
import qs.view.cues

// An image that fades in when it has loaded (quality-of-life pass, 25 Nov): album art, avatars and wallpaper
// thumbnails decode off the main thread and used to pop in a moment after their frame. One already loaded (cached,
// or synchronous) shows at once; a cleared source fades out quicker. Through the appear part, so reduced motion and
// hidden scopes settle at once.
Image {
    id: root
    Appear { id: loadedIn; shown: root.status === Image.Ready; scope: root; name: "image.load" }
    opacity: loadedIn.value
}
