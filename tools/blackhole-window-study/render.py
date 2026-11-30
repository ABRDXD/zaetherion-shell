#!/usr/bin/env python3
"""Render the off-axis black hole from six eye positions on a hidden desktop: tools/blackhole-window-study/render.py <out dir>.

Straight on, left, right, above, below, and down-right, over a grid standing in for the Medium. Writes 0..5.png and sheet.png."""
import os, shutil, subprocess, sys
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
out = Path(sys.argv[1]).resolve()
out.mkdir(parents=True, exist_ok=True)
# qs resolves qs.view.* against the file's own folder, so the study runs from the repo root.
probe = ROOT / ".blackhole-window-study.qml"
shutil.copy2(HERE / "Study.qml", probe)
try:
    subprocess.run([str(ROOT / "tools/hidden_desktop.sh"), "qs", "-n", "--no-color", "-p", str(probe)],
                   env=dict(os.environ, BH_OUT=str(out)), check=True, timeout=60)
finally:
    probe.unlink()
shots = [Image.open(out / f"{i}.png").convert("RGB").resize((480, 300)) for i in range(6)]
sheet = Image.new("RGB", (1440, 600))
for i, im in enumerate(shots):
    sheet.paste(im, ((i % 3) * 480, (i // 3) * 300))
sheet.save(out / "sheet.png")
print(out / "sheet.png")
