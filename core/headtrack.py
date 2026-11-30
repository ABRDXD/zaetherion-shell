#!/usr/bin/env python3
"""Head tracking for the overview's black hole (off-axis projection): where the viewer's head is, from the webcam.

Started by shell-heavy.qml only while the overview's black hole is on the screen, and stopped with it; the camera is
open exactly that long. Frames are looked at and dropped: nothing is kept, written or sent anywhere but stdout.

Writes one line per change on stdout:
    eye <x> <y>   where the viewer looks from, -1..1, screen axes (x to the right, y down), 0 0 = the resting head
    lost          no face for a moment: the heavy layer falls back to the pointer
    off           switched off (tools/headtrack off) or no camera: it exits at once
Needs OpenCV (python-opencv). Uses its built-in frontal-face detector, so there is no model to download.
"""
import math
import os
import signal
import sys
import time
from pathlib import Path

CASCADES = ("/usr/share/opencv5/haarcascades", "/usr/share/opencv4/haarcascades")
WIDTH, HEIGHT = 320, 240
# How far the head travels across the camera's view for the eye to reach the edge of the window (a share of half the frame).
REACH = 0.45
# A face missing this long is lost; the resting head drifts to where the viewer sits over this many seconds.
LOST_AFTER = 0.6
SETTLE = 30.0


def switched_off():
    # FART_HEADTRACK=0: checks and fixture runs (tools/heavy_check.py) never open the owner's camera.
    if os.environ.get("FART_HEADTRACK") == "0":
        return True
    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    try:
        return (config / "zaetherion" / "headtrack").read_text().strip() == "off"
    except OSError:
        return False


class OneEuro:
    """The 1€ filter (Casiez et al. 2012): steady when the head is still, quick when it moves."""

    def __init__(self, min_cutoff=1.2, beta=0.9, d_cutoff=1.0):
        self.min_cutoff, self.beta, self.d_cutoff = min_cutoff, beta, d_cutoff
        self.x = self.dx = None

    @staticmethod
    def alpha(cutoff, dt):
        tau = 1.0 / (2 * math.pi * cutoff)
        return 1.0 / (1.0 + tau / dt)

    def __call__(self, x, dt):
        if self.x is None:
            self.x, self.dx = x, 0.0
            return x
        dx = (x - self.x) / dt
        self.dx += self.alpha(self.d_cutoff, dt) * (dx - self.dx)
        cutoff = self.min_cutoff + self.beta * abs(self.dx)
        self.x += self.alpha(cutoff, dt) * (x - self.x)
        return self.x


def face_position(face, width, height):
    """A face box (x, y, w, h) in the camera's image → where the viewer is, -1..1 on the screen's axes.

    The camera faces the viewer, so its image is the mirror of their view: a head moving to the viewer's right
    shows on the image's left. Up is up in both."""
    x, y, w, h = face
    cx = (x + w / 2) / width * 2 - 1
    cy = (y + h / 2) / height * 2 - 1
    return -cx, cy


def eye_of(position, rest):
    """The eye, -1..1, from the head's position and its resting place."""
    return tuple(max(-1.0, min(1.0, (p - r) / REACH)) for p, r in zip(position, rest))


def largest(faces):
    return max(faces, key=lambda f: f[2] * f[3]) if len(faces) else None


def main():
    if switched_off():
        print("off", flush=True)
        return 0
    try:
        import cv2
    except ImportError:
        print("off", flush=True)
        return 0
    cascade = next((Path(d) / "haarcascade_frontalface_alt2.xml" for d in CASCADES if (Path(d) / "haarcascade_frontalface_alt2.xml").exists()), None)
    detector = cv2.CascadeClassifier(str(cascade)) if cascade else None
    camera = cv2.VideoCapture(int(os.environ.get("FART_HEADTRACK_CAMERA", "0")), cv2.CAP_V4L2)
    if detector is None or detector.empty() or not camera.isOpened():
        print("off", flush=True)
        return 0
    camera.set(cv2.CAP_PROP_FRAME_WIDTH, WIDTH)
    camera.set(cv2.CAP_PROP_FRAME_HEIGHT, HEIGHT)
    camera.set(cv2.CAP_PROP_BUFFERSIZE, 1)
    stop = []
    signal.signal(signal.SIGTERM, lambda *_: stop.append(1))
    # If the heavy layer dies without stopping it, this would hold the camera with nobody reading: leave when orphaned.
    parent = os.getppid()
    filters = (OneEuro(), OneEuro())
    rest = None
    last_seen = last = time.monotonic()
    sent = None
    lost = True
    try:
        while not stop and os.getppid() == parent:
            ok, frame = camera.read()
            now = time.monotonic()
            dt = max(1e-3, now - last)
            last = now
            if not ok:
                break
            grey = cv2.equalizeHist(cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY))
            face = largest(detector.detectMultiScale(grey, 1.15, 4, minSize=(36, 36)))
            if face is None:
                if not lost and now - last_seen > LOST_AFTER:
                    lost, sent = True, None
                    print("lost", flush=True)
                continue
            last_seen = now
            h, w = grey.shape
            position = face_position(face, w, h)
            # The resting head: where the viewer first sits, drifting slowly to where they sit now.
            if rest is None:
                rest = position
            else:
                k = min(1.0, dt / SETTLE)
                rest = tuple(r + (p - r) * k for r, p in zip(rest, position))
            eye = tuple(f(v, dt) for f, v in zip(filters, eye_of(position, rest)))
            line = f"eye {eye[0]:.3f} {eye[1]:.3f}"
            if line != sent:
                sent, lost = line, False
                print(line, flush=True)
    except BrokenPipeError:
        # The heavy layer stopped reading: leave quietly (Python would complain flushing stdout at exit).
        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())
    finally:
        camera.release()
    return 0


if __name__ == "__main__":
    sys.exit(main())
