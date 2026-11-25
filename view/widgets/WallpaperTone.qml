pragma ComponentBehavior: Bound
import QtQuick
import "Tone.js" as Tone

// The applied wallpaper's brightness where a widget sits (audit F3, for Offcut's "auto" ink): the mean relative
// luminance (0–1) of the part of the picture under `region`, as the host shows it (cropped to cover the screen).
// Measured once per picture, screen size or region (a moved pose waits a beat). The picture is decoded already
// cropped and small, off the main thread (`asynchronous`, `sourceSize`): the screen in miniature, at most
// `sampleSide` pixels long. Only that miniature's pixels under the region are read here.
//
// Why in the view and not the core: the desktop runs C++ and QML only (Z226), so no new runtime Python; the C++
// core links Qt Core alone (no image decoding); and the view already decodes this picture for the editor.
Item {
    id: root
    // The picture's path or URL; "" measures nothing.
    property string source: ""
    // The screen it fills, and the widget's rectangle on it, both in screen pixels.
    property size screen: Qt.size(0, 0)
    property rect region: Qt.rect(0, 0, screen.width, screen.height)
    // -1 until measured (or with no picture); then the mean relative luminance under `region`.
    readonly property real tone: _tone
    readonly property bool measured: _tone >= 0
    // The grey of that luminance, for the contrast rule: Design.inkOn(ground, dark, light).
    readonly property color ground: Tone.ground(Math.max(0, _tone))
    property real _tone: -1
    // How finely it reads: the miniature's longer side, in pixels.
    readonly property int sampleSide: 96
    width: 0
    height: 0

    readonly property url _url: source === "" ? "" : source.indexOf("://") > 0 ? source : "file://" + source
    // The screen in miniature: the picture decoded small, cropped to cover it as the host shows it.
    readonly property real _scale: screen.width > 0 && screen.height > 0
        ? sampleSide / Math.max(screen.width, screen.height) : 0
    readonly property var _box: Tone.sampleBox(region, _scale, picture.width, picture.height)
    property url _grab: ""
    on_UrlChanged: { _tone = -1; _grab = ""; }
    on_BoxChanged: measure.restart()

    // A beat's coalescing, so a pose being dragged doesn't measure on every step.
    Timer { id: measure; interval: 120; onTriggered: root._measure() }
    function _measure() {
        if (picture.status !== Image.Ready || !_box) {
            if (picture.status === Image.Error || _url === "" || !_box)
                _tone = -1;
            return;
        }
        picture.grabToImage(result => {
            root._grab = result.url;
            sampler.loadImage(result.url);
            sampler.requestPaint();  // a grab can already be loaded, and then no imageLoaded comes
        }, Qt.size(picture.width, picture.height));
    }

    Image {
        id: picture
        width: Math.max(1, Math.round(root.screen.width * root._scale))
        height: Math.max(1, Math.round(root.screen.height * root._scale))
        opacity: 0
        asynchronous: true
        cache: false
        source: root._url
        sourceSize: Qt.size(width, height)
        fillMode: Image.PreserveAspectCrop
        onStatusChanged: measure.restart()
    }

    Canvas {
        id: sampler
        width: picture.width
        height: picture.height
        opacity: 0
        renderTarget: Canvas.Image
        onImageLoaded: requestPaint()
        onPaint: {
            const url = root._grab, box = root._box;
            if (url === "" || !box || !isImageLoaded(url))
                return;
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.drawImage(url, 0, 0, width, height);
            root._tone = Tone.meanLuminance(ctx.getImageData(box.x, box.y, box.width, box.height).data);
            unloadImage(url);
        }
    }
}
