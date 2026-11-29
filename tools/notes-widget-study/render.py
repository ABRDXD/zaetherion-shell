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
    steps = 24 if form == "angular" else 36
    exposure = 20 if form == "angular" else 18
    sequence = [sample(i / steps) for i in range(steps + 1)]
    probes = [sample(1), sample(1, palette="ice"), sample(1),
              sample(1, missing=True), sample(1, occupied=True), sample(1),
              sample(1, compact=True), sample(0), sample(1), sample(1, compact=True, longCopy=True)]
    compact_motion = [frame | {"compact": True} for frame in sequence] if form == "angular" else []
    light_probe = [sample(1, palette="light-fixture")] if form == "angular" else []
    samples = sequence + probes + light_probe + compact_motion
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
               NOTES_FRAMES=json.dumps(samples))
    run = subprocess.run(["qs", "-n", "--no-color", "-p", str(bundle / "Study.qml")],
                         env=env, capture_output=True, text=True, timeout=30)
    log = run.stdout + run.stderr
    if run.returncode or any(msg in log for msg in ("ReferenceError", "TypeError", "Unable to assign", "Binding loop", "ERROR:")):
        raise RuntimeError(log)
    if form == "angular":
        check = subprocess.run(["qs", "-n", "--no-color", "-p", str(bundle / "NativeCheck.qml")],
                               env=env, capture_output=True, text=True, timeout=10)
        result = check.stdout + check.stderr
        if check.returncode or "NOTES_PASS" not in result or any(
            msg in result for msg in ("ReferenceError", "TypeError", "Unable to assign", "Binding loop", "ERROR:")
        ):
            raise RuntimeError(f"Native check exited {check.returncode}\n{result}")
        print(next(line for line in result.splitlines() if "NOTES_PASS" in line))
    frames = []
    for idx in range(len(samples)):
        with Image.open(output / f"{idx}.png") as shot:
            assert shot.size == (824, 398)
            frames.append(shot.convert("RGB"))
    normal = frames[:len(sequence)]
    hold, ice, restored, missing, empty, rebuilt, compact, direct_start, direct_end, long_copy = frames[len(sequence):len(sequence) + len(probes)]
    assert hold.tobytes() == restored.tobytes() == normal[-1].tobytes()
    assert len({im.tobytes() for im in (hold, ice, missing, empty, compact)}) == 5
    if form == "angular":
        # With the cursor between title and writing, the two regions belong to
        # different entries. A little later only the second line is still old.
        title = (176, 116, 448, 151)
        first = (172, 183, 451, 199)
        second = (172, 215, 451, 230)
        def matches(i, reference, box):
            return normal[i].crop(box).tobytes() == reference.crop(box).tobytes()
        for box in (title, first, second):
            assert not matches(0, hold, box)
        assert any(matches(i, hold, title) and matches(i, normal[0], first) for i in range(1,steps))
        assert any(matches(i, hold, first) and matches(i, normal[0], second) for i in range(1,steps))
        light = frames[len(sequence) + len(probes)]
        assert light.getpixel((225, 90)) == (246, 244, 238)
        light.save(HERE / "angular-light.png")
        small = [im.crop((235, 102, 589, 295)) for im in frames[-len(compact_motion):]]
        assert len({im.tobytes() for im in small}) >= 20
        small[0].save(HERE / "angular-compact.webp", save_all=True, append_images=small[1:],
                      duration=[1100] + [exposure] * (steps - 1) + [1500], lossless=True, loop=0)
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
        palettes["light-fixture"] = dict(palettes["ice"], islandBackground="#f6f4ee",
                                         text="#171921", accent="#244587", background="#ffffff")
        for form in ("angular", "fluid"):
            render(bundle, form, palettes)


if __name__ == "__main__":
    main()
