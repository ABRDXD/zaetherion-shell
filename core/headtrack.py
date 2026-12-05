#!/usr/bin/env python3
"""Head tracking for the overview's black hole (off-axis projection): where the viewer's head is, from the webcam.

Started by shell-heavy.qml only while the overview's black hole is on the screen, and stopped with it; the camera is
open exactly that long. Frames are looked at and dropped: nothing is kept, written or sent anywhere but stdout.

Writes one line per change on stdout:
    eye <x> <y>   where the viewer looks from, -1..1, screen axes (x to the right, y down), 0 0 = the resting head
    lost          no face for a moment: the heavy layer falls back to the pointer
    off           switched off (tools/headtrack off) or no camera: it exits at once
Needs OpenCV (python-opencv). Detects with YuNet (core/models/, MIT, licenses/YuNet-MIT.txt), falling back to OpenCV's
built-in frontal-face cascade. Smoothing follows the head-coupled-perspective trackers: double exponential smoothing with
a little prediction (auduno/headtrackr; marlam's webcam-head-tracker), the last position held through short misses, and
a sudden far jump believed only once it repeats (a false face elsewhere in the room).
"""
import math
import os
import signal
import sys
import time
from pathlib import Path

CASCADES = ("/usr/share/opencv5/haarcascades", "/usr/share/opencv4/haarcascades")
YUNET = Path(__file__).resolve().parent / "models" / "face_detection_yunet_2023mar.onnx"
WIDTH, HEIGHT = 320, 240
# How far the head travels across the camera's view for the eye to reach the edge of the window (a share of half the frame).
REACH = 0.3
# A face missing this long is lost (the position is held until then); the resting head drifts to where the viewer sits over this many seconds.
LOST_AFTER = 1.5
# A detection this far (in -1..1 units) from the smoothed head is believed only after JUMP_FRAMES in a row.
JUMP = 0.5
JUMP_FRAMES = 3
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


class DoubleExponential:
    """Holt's double exponential smoothing, as headtrackr uses: a level and a trend, read a little ahead to cancel the lag."""

    def __init__(self, alpha=0.4, gamma=0.25, lead=1.0):
        self.alpha, self.gamma, self.lead = alpha, gamma, lead
        self.level = self.trend = None

    def __call__(self, x):
        if self.level is None:
            self.level, self.trend = x, 0.0
            return x
        last = self.level
        self.level = self.alpha * x + (1 - self.alpha) * (self.level + self.trend)
        self.trend = self.gamma * (self.level - last) + (1 - self.gamma) * self.trend
        return self.level + self.lead * self.trend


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


def nearest(faces, near, width, height):
    """The face closest to where the head was (the largest when there's no head yet): two people never swap the view."""
    if near is None:
        return largest(faces)
    return min(faces, key=lambda f: math.dist(face_position(f, width, height), near)) if len(faces) else None


class Gate:
    """Believes a far jump only once it repeats: a single false face across the room doesn't move the view."""

    def __init__(self):
        self.streak = 0

    def __call__(self, position, smoothed):
        if smoothed is None or math.dist(position, smoothed) < JUMP:
            self.streak = 0
            return True
        self.streak += 1
        if self.streak >= JUMP_FRAMES:
            self.streak = 0
            return True
        return False


def main():
    if switched_off():
        print("off", flush=True)
        return 0
    os.environ.setdefault("OPENCV_LOG_LEVEL", "ERROR")
    try:
        import cv2
    except ImportError:
        print("off", flush=True)
        return 0
    # One thread: OpenCV's default pool (20 threads here) spun half a core and starved the black hole's drawing.
    cv2.setNumThreads(1)
    detect = None
    if YUNET.exists() and hasattr(cv2, "FaceDetectorYN"):
        yunet = cv2.FaceDetectorYN.create(str(YUNET), "", (WIDTH, HEIGHT), 0.7, 0.3, 5)

        def detect(frame):
            h, w = frame.shape[:2]
            yunet.setInputSize((w, h))
            _, faces = yunet.detect(frame)
            return [] if faces is None else [tuple(f[:4]) for f in faces]
    else:
        cascade = next((Path(d) / "haarcascade_frontalface_alt2.xml" for d in CASCADES if (Path(d) / "haarcascade_frontalface_alt2.xml").exists()), None)
        haar = cv2.CascadeClassifier(str(cascade)) if cascade else None
        if haar is not None and not haar.empty():
            def detect(frame):
                grey = cv2.equalizeHist(cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY))
                return [tuple(f) for f in haar.detectMultiScale(grey, 1.15, 4, minSize=(36, 36))]
    camera = cv2.VideoCapture(int(os.environ.get("FART_HEADTRACK_CAMERA", "0")), cv2.CAP_V4L2)
    if detect is None or not camera.isOpened():
        print("off", flush=True)
        return 0
    camera.set(cv2.CAP_PROP_FRAME_WIDTH, WIDTH)
    camera.set(cv2.CAP_PROP_FRAME_HEIGHT, HEIGHT)
    camera.set(cv2.CAP_PROP_BUFFERSIZE, 1)
    stop = []
    signal.signal(signal.SIGTERM, lambda *_: stop.append(1))
    # If the heavy layer dies without stopping it, this would hold the camera with nobody reading: leave when orphaned.
    parent = os.getppid()
    filters = (DoubleExponential(), DoubleExponential())
    gate = Gate()
    head = None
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
            h, w = frame.shape[:2]
            face = nearest(detect(frame), head, w, h)
            position = face_position(face, w, h) if face is not None else None
            if position is not None and not gate(position, head):
                position = None
            if position is None:
                if not lost and now - last_seen > LOST_AFTER:
                    lost, sent = True, None
                    print("lost", flush=True)
                continue
            last_seen = now
            head = position
            # The resting head: where the viewer first sits, drifting slowly to where they sit now.
            if rest is None:
                rest = position
            else:
                k = min(1.0, dt / SETTLE)
                rest = tuple(r + (p - r) * k for r, p in zip(rest, position))
            eye = tuple(max(-1.0, min(1.0, f(v))) for f, v in zip(filters, eye_of(position, rest)))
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
