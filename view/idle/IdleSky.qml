import QtQuick
import qs.view.ui

// Idle's version of the Timers sky: the illuminated body is eclipsed as an inhibitor takes hold.
Canvas {
    id: sky
    required property real hold
    required property real elapsed
    readonly property var paintInputs: [hold, elapsed, width, height, Design.accent, Design.ink, Design.background]
    onPaintInputsChanged: requestPaint()
    function horizon(x: real): real {
        const d = (x / width - 0.58);
        return height * (0.665 + d * d * 0.43) + 7 * hold;
    }
    onPaint: {
        const c = getContext("2d");
        c.reset();
        const w = width, h = height, a = Design.accent, paper = Design.background;
        const cx = w * 0.72 + 16 * (elapsed / 150), cy = h * 0.31, r = h * 0.17;
        function glow(x, y, size, bright) {
            const g = c.createRadialGradient(x, y, 0, x, y, size);
            g.addColorStop(0, Qt.alpha(a, bright));
            g.addColorStop(0.55, Qt.alpha(a, bright * 0.28));
            g.addColorStop(1, Qt.alpha(a, 0));
            c.fillStyle = g;
            c.fillRect(x - size, y - size, 2 * size, 2 * size);
        }
        c.fillStyle = paper;
        c.fillRect(0, 0, w, h);
        glow(cx, cy, w * 0.54, 0.37 - 0.12 * hold);
        let seed = 1071;
        function random() {
            seed = seed * 16807 % 2147483647;
            return seed / 2147483647;
        }
        for (let i = 0; i < 145; i++) {
            const x = random() * w, y = random() * h * 0.77, b = random();
            c.fillStyle = Qt.alpha(Design.ink, (0.08 + 0.51 * b) * (x < w * 0.4 ? 0.42 : 1));
            c.fillRect(x, y, b > 0.94 ? 2 : 1, b > 0.94 ? 2 : 1);
        }
        c.save();
        c.translate(cx, cy);
        c.rotate(-0.23);
        function ring(radius, near, opacity) {
            c.save();
            c.scale(1, 0.235);
            c.strokeStyle = Qt.alpha(a, opacity);
            c.lineWidth = 1.8;
            c.beginPath();
            c.arc(0, 0, radius, near ? 0 : Math.PI, near ? Math.PI : 2 * Math.PI);
            c.stroke();
            c.restore();
        }
        for (let i = 0; i < 24; i++)
            ring(r * (1.15 + i * 0.059), false, (i % 5 === 0 ? 0.72 : 0.26) * (1 - 0.5 * hold));
        c.save();
        c.beginPath();
        c.arc(0, 0, r, 0, Math.PI * 2);
        c.clip();
        const disc = c.createRadialGradient(-r * .58, -r * .62, 1, 0, 0, r * 1.45);
        disc.addColorStop(0, Design.ink);
        disc.addColorStop(0.38, a);
        disc.addColorStop(0.73, Qt.tint(paper, Qt.alpha(a, 0.51)));
        disc.addColorStop(1, paper);
        c.fillStyle = disc;
        c.fillRect(-r, -r, 2 * r, 2 * r);
        for (let i = -12; i < 13; i++) {
            const yy = i * r / 11;
            c.beginPath();
            c.moveTo(-r, yy - r * 0.1);
            c.bezierCurveTo(-r * .35, yy + r * .13, r * .35, yy + r * .13, r, yy);
            c.strokeStyle = Qt.alpha(paper, i % 4 === 0 ? 0.12 : 0.055);
            c.lineWidth = i % 4 === 0 ? 2.4 : 0.9;
            c.stroke();
        }
        c.fillStyle = Qt.tint(paper, Qt.alpha(a, 0.08));
        c.beginPath();
        c.arc(r * (1.93 - 1.77 * hold), r * .08, r * 1.01, 0, Math.PI * 2);
        c.fill();
        c.restore();
        c.beginPath();
        c.arc(0, 0, r, 0, 2 * Math.PI);
        c.strokeStyle = Qt.alpha(a, 0.8);
        c.lineWidth = 1;
        c.stroke();
        for (let j = 0; j < 24; j++)
            ring(r * (1.15 + j * .059), true, (j % 5 === 0 ? 0.95 : 0.40) * (1 - 0.45 * hold));
        c.restore();
        function rim(offset) {
            c.moveTo(0, horizon(0) + offset);
            for (let x = 3; x < w; x += 3)
                c.lineTo(x, horizon(x) + offset);
            c.lineTo(w, horizon(w) + offset);
        }
        const planet = c.createLinearGradient(0, h * .63, 0, h);
        planet.addColorStop(0, Qt.tint(paper, Qt.alpha(a, 0.22)));
        planet.addColorStop(0.45, Qt.tint(paper, Qt.alpha(a, 0.055)));
        planet.addColorStop(1, paper);
        c.beginPath();
        rim(0);
        c.lineTo(w, h);
        c.lineTo(0, h);
        c.closePath();
        c.fillStyle = planet;
        c.fill();
        for (const [dy, alpha] of [[-5, 0.16], [-2, 0.37], [0, 0.9], [4, 0.20]]) {
            c.beginPath();
            rim(dy);
            c.strokeStyle = Qt.alpha(a, alpha);
            c.lineWidth = 1;
            c.stroke();
        }
    }
}
