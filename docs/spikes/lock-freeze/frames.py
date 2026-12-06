# frames.py DIR : label each recorded frame of DIR/rec.mkv (1920x1080 scaled to 480x270), one line per run of like frames:
# desk/lock (the lock's magenta band at the top), G green desktop or K black ground, and the white bar's x while it holds.
import subprocess, sys
W, H = 480, 270
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", sys.argv[1] + "/rec.mkv", "-vf", f"scale={W}:{H}:flags=neighbor",
                      "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
n = len(raw) // (W * H * 3)
def px(f, x, y):
    i = (f * W * H + y * W + x) * 3
    return raw[i], raw[i + 1], raw[i + 2]
def kind(c):
    r, g, b = c
    if r > 200 and b > 200 and g < 60: return "M"   # lock band
    if g > 120 and r < 60: return "G"               # desktop green
    if max(c) < 30: return "K"                      # black
    return "?"
runs, prev = [], None
for f in range(n):
    band, ground = kind(px(f, 240, 5)), kind(px(f, 240, 250))
    row = [x for x in range(W) if min(px(f, x, 100)) > 220]  # the white bar at y 400
    bar = row[0] if row else None
    lab = ("lock" if band == "M" else "desk") + "/" + ground
    if prev and prev[0] == lab and (lab.startswith("desk") or prev[2] == bar):
        prev[1] += 1
    else:
        prev = [lab, 1, bar, f]; runs.append(prev)
for lab, cnt, bar, first in runs:
    print(f"frames {first:4d}+{cnt:<4d} {lab:10s} bar x={bar}")
# The join: the white bar in the last live frames, in the first lock frame, and whether the lock held it still.
first = next((f for f in range(n) if kind(px(f, 240, 5)) == "M"), None)
bar = lambda f: next((x for x in range(W) if min(px(f, x, 100)) > 220), None)
if first:
    held = all(bar(f) == bar(first) for f in range(first, min(n, first + 200)) if kind(px(f, 240, 5)) == "M")
    print(f"join: live bars {[bar(f) for f in range(max(0, first - 6), first)]} -> lock {bar(first)}, held {held}")
