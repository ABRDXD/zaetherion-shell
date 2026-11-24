"""Offscreen Idle studies with the same palette selection input used by the native view."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT))
from core.palette_catalog import catalogue


def frame(sample, reason="active", palette="ice", reduced=False):
    return dict(sample=sample, reason=reason, palette=palette, reduced=reduced)


def render(bundle, entry, form, palettes, frames):
    output = bundle / form
    output.mkdir()
    env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="software",
               XDG_CONFIG_HOME=str(bundle / "config"), XDG_CACHE_HOME=str(bundle / "cache"),
               XDG_STATE_HOME=str(bundle / "state"), XDG_RUNTIME_DIR=str(bundle),
               WAYLAND_DISPLAY="", HYPRLAND_INSTANCE_SIGNATURE="",
               DBUS_SESSION_BUS_ADDRESS="unix:path=/nonexistent/idle-fixture",
               DBUS_SYSTEM_BUS_ADDRESS="unix:path=/nonexistent/idle-fixture",
               IDLE_FRAMES=json.dumps(frames), IDLE_PALETTES=json.dumps(palettes),
               IDLE_FORM=form, IDLE_OUTPUT=str(output))
    run = subprocess.run(["qs", "-n", "--no-color", "-p", str(entry)], env=env,
                         capture_output=True, text=True, timeout=18)
    log = run.stdout + run.stderr
    if run.returncode or any(msg in log for msg in (
            "ReferenceError", "TypeError", "Unable to assign", "Binding loop", "failed to load")):
        raise RuntimeError(log)
    captures = []
    for i in range(len(frames)):
        with Image.open(output / f"{i}.png") as capture:
            assert capture.size == (1080, 620)
            captures.append(capture.convert("RGB"))
    return captures


def main():
    with tempfile.TemporaryDirectory() as directory:
        bundle = Path(directory)
        for module in ("view", "adapters", "core"):
            (bundle / module).symlink_to(ROOT / module, target_is_directory=True)
        for source in HERE.glob("*.qml"):
            shutil.copyfile(source, bundle / source.name)
        # Use catalogue colours only. Empty paths keep installed and generated themes private.
        entries = catalogue(*(bundle / key for key in ("presets", "themes", "generated")))
        palettes = {key: entries["amoled:"+key]["colors"] for key in ("ice", "crimson")}
        for form in ("angular", "fluid"):
            duration = 510 if form == "fluid" else 400
            count = round(duration / 25)
            def eased(i):
                t = i / count
                return 4*t**3 if t < 0.5 else 1-(-2*t+2)**3/2
            frames = [frame(0)]
            frames += [frame(eased(i), "media") for i in range(1, count+1)]
            frames += [frame(1-eased(i)) for i in range(1, count+1)]
            motion_end = len(frames)
            frames += [frame(0, palette="crimson"), frame(0), frame(-1, "media", reduced=True),
                       frame(-1, "app", reduced=True), frame(-1, "caffeine", reduced=True)]
            shots = render(bundle, bundle / "IdleStudy.qml", form, palettes, frames)
            assert shots[motion_end].tobytes() != shots[0].tobytes()
            assert shots[motion_end+1].tobytes() == shots[0].tobytes()
            assert shots[motion_end+2].tobytes() == shots[count].tobytes()
            shots[0].save(HERE / f"{form}-ice.png")
            shots[motion_end].save(HERE / f"{form}-crimson.png")
            times = [1000]+[duration//count]*count*2
            times[count] = 1300
            shots[0].save(HERE / f"{form}-hold.webp", save_all=True,
                          append_images=shots[1:motion_end], lossless=True, duration=times, loop=0)


if __name__ == "__main__":
    main()
