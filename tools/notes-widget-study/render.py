"""Render the desktop notes studies from two synthetic entries."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageChops, ImageStat

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT))
from core.palette_catalog import catalogue


def sample(position, **options):
    return {"p": position, "palette": "crimson", **options}


def render(bundle, form, palettes):
    steps = 13 if form == "angular" else 36
    exposure = 14 if form == "angular" else 18
    sequence = [sample(i / steps) for i in range(steps + 1)]
    probes = [sample(1), sample(1, palette="ice"), sample(1),
              sample(1, missing=True), sample(1, occupied=True), sample(1),
              sample(1, compact=True), sample(0), sample(1), sample(1, compact=True, longCopy=True)]
    output = bundle / form
    output.mkdir()
    env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="software",
               WAYLAND_DISPLAY="", HYPRLAND_INSTANCE_SIGNATURE="",
               PIPEWIRE_RUNTIME_DIR=str(bundle / "absent"),
               DBUS_SESSION_BUS_ADDRESS="unix:path=/nonexistent/notes-fixture",
               DBUS_SYSTEM_BUS_ADDRESS="unix:path=/nonexistent/notes-fixture",
               XDG_CONFIG_HOME=str(bundle / "config"), XDG_CACHE_HOME=str(bundle / "cache"),
               XDG_STATE_HOME=str(bundle / "state"), XDG_RUNTIME_DIR=str(bundle),
               NOTES_PALETTES=json.dumps(palettes), NOTES_FORM=form, NOTES_OUTPUT=str(output),
               NOTES_FRAMES=json.dumps(sequence + probes))
    run = subprocess.run(["qs", "-n", "--no-color", "-p", str(bundle / "Study.qml")],
                         env=env, capture_output=True, text=True, timeout=30)
    log = run.stdout + run.stderr
    if run.returncode or any(msg in log for msg in ("ReferenceError", "TypeError", "Unable to assign", "Binding loop", "ERROR:")):
        raise RuntimeError(log)
    frames = []
    for idx in range(len(sequence) + len(probes)):
        with Image.open(output / f"{idx}.png") as shot:
            assert shot.size == (824, 398)
            frames.append(shot.convert("RGB"))
    normal = frames[:len(sequence)]
    hold, ice, restored, missing, empty, rebuilt, compact, direct_start, direct_end, long_copy = frames[len(sequence):]
    assert hold.tobytes() == restored.tobytes() == normal[-1].tobytes()
    assert len({im.tobytes() for im in (hold, ice, missing, empty, compact)}) == 5
    if form == "angular":
        assert len({im.tobytes() for im in normal}) >= 10
        # The writing has already changed at impact. Its body stays still thereafter.
        body = (171, 178, 459, 201)
        assert normal[0].crop(body).tobytes() != hold.crop(body).tobytes()
        assert all(im.crop(body).tobytes() == hold.crop(body).tobytes() for im in normal[5:])
    else:
        assert len({im.tobytes() for im in normal}) >= 30
    assert compact.tobytes() != long_copy.tobytes()
    for reference, repeated in [(hold, rebuilt), (normal[0], direct_start), (hold, direct_end)]:
        assert max(ImageStat.Stat(ImageChops.difference(reference, repeated)).rms) < 1
    normal[-1].save(HERE / f"{form}.png")
    missing.save(HERE / f"{form}-empty.png")
    long_copy.save(HERE / f"{form}-long.png")
    ice.save(HERE / f"{form}-ice.png")
    compact.save(HERE / f"{form}-compact.png")
    normal[0].save(HERE / f"{form}.webp", save_all=True, append_images=normal[1:],
                   duration=[1400] + [exposure] * (steps - 1) + [1600], lossless=True, loop=0)
    direct_start.save(HERE / f"{form}-reduced.webp", save_all=True, append_images=[direct_end],
                      duration=[1000, 1400], lossless=True, loop=0)
    print(f"{form}: {len(normal)} note change samples, hold, palette round trip, unavailable, unload/rebuild, compact and direct endpoints passed")


def main():
    with tempfile.TemporaryDirectory() as tmp:
        bundle = Path(tmp)
        for module in ("view", "core", "adapters"):
            (bundle / module).symlink_to(ROOT / module, target_is_directory=True)
        for source in HERE.glob("*.qml"):
            shutil.copyfile(source, bundle / source.name)
        shutil.copyfile(HERE.parent / "password-lock-study/Sky.qml", bundle / "Sky.qml")
        entries = catalogue(*(bundle / n for n in ("presets", "themes", "generated")))
        palettes = {k: entries["amoled:" + k]["colors"] for k in ("crimson", "ice")}
        for form in ("angular", "fluid"):
            render(bundle, form, palettes)


if __name__ == "__main__":
    main()
