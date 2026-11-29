"""Render the desktop music studies from a synthetic track and timed lyrics."""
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


def frame(t, cue, **options):
    return dict(t=t, cue=cue, palette="crimson") | options


def render(bundle, form, palettes):
    # Timed lyric transition at 0.6 s. Paused samples retain the source position.
    duration = 0.40 if form == "angular" else 0.52
    frames = []
    for n in range(37):
        t = n/20
        u = max(0, min(1, (t-0.6)/duration))
        phase = 1-(1-u)**3 if form == "angular" else u*u*(3-2*u)
        frames.append(frame(t, 1+phase))
    frames.append(frame(1.8, 2, paused=True))
    animated = len(frames)
    cases = [
        frame(1.8, 2, paused=True), frame(1.8, 2, palette="ice"), frame(1.8, 2),
        frame(1.8, 2, noLyrics=True), frame(1.8, 2, noTrack=True), frame(1.8, 2, noArt=True),
        frame(1.8, 2, occupied=True), frame(1.8, 2),
        frame(0.6, 1), frame(0.6, 2), frame(0.6, 2),
    ]
    output = bundle/form
    output.mkdir()
    env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QT_QUICK_BACKEND="software",
               XDG_CONFIG_HOME=str(bundle/"config"), XDG_CACHE_HOME=str(bundle/"cache"),
               XDG_STATE_HOME=str(bundle/"state"), XDG_RUNTIME_DIR=str(bundle),
               WAYLAND_DISPLAY="", HYPRLAND_INSTANCE_SIGNATURE="", PIPEWIRE_RUNTIME_DIR=str(bundle/"absent"),
               DBUS_SESSION_BUS_ADDRESS="unix:path=/nonexistent/music-fixture",
               DBUS_SYSTEM_BUS_ADDRESS="unix:path=/nonexistent/music-fixture",
               MUSIC_FRAMES=json.dumps(frames+cases), MUSIC_PALETTES=json.dumps(palettes),
               MUSIC_FORM=form, MUSIC_OUTPUT=str(output))
    run = subprocess.run(["qs","-n","--no-color","-p",str(bundle/"Study.qml")], env=env,
                         capture_output=True, text=True, timeout=20)
    log = run.stdout+run.stderr
    if run.returncode or any(msg in log for msg in ("ReferenceError","TypeError","Unable to assign","Binding loop","ERROR:")):
        raise RuntimeError(log)
    shots=[]
    for i in range(len(frames)+len(cases)):
        with Image.open(output/f"{i}.png") as im:
            assert im.size == (824,398)
            shots.append(im.convert("RGB"))
    sampled = shots[animated:]
    assert sampled[0].tobytes() == shots[animated-1].tobytes()
    assert sampled[1].tobytes() != sampled[2].tobytes() == shots[animated-2].tobytes()
    assert sampled[6].tobytes() != sampled[7].tobytes()
    # Qt's software text rasterizer can change edge coverage when glyphs are
    # recreated. Bound this separately from the exact palette and hold checks.
    restored = ImageChops.difference(sampled[2], sampled[7])
    assert max(ImageStat.Stat(restored).rms) < 1, restored.getbbox()
    assert sampled[8].tobytes() != sampled[9].tobytes() == sampled[10].tobytes()
    assert len({im.tobytes() for im in sampled[2:6]}) == 4
    shots[0].save(HERE/f"{form}.png")
    sampled[1].save(HERE/f"{form}-ice.png")
    shots[0].save(HERE/f"{form}.webp",save_all=True,append_images=shots[1:animated],
                  duration=[50]*(animated-1)+[1150],lossless=True,loop=0)
    sampled[8].save(HERE/f"{form}-reduced.webp",save_all=True,append_images=[sampled[9]],
                    duration=[900,1200],lossless=True,loop=0)


def main():
    with tempfile.TemporaryDirectory() as tmp:
        bundle=Path(tmp)
        for module in ("view","core","adapters"):
            (bundle/module).symlink_to(ROOT/module,target_is_directory=True)
        for qml in HERE.glob("*.qml"):
            shutil.copyfile(qml,bundle/qml.name)
        shutil.copyfile(HERE.parent/"password-lock-study/Sky.qml",bundle/"Sky.qml")
        entries=catalogue(*(bundle/n for n in ("presets","themes","generated")))
        palettes={k:entries["amoled:"+k]["colors"] for k in ("crimson","ice")}
        for form in ("angular","fluid"):
            render(bundle,form,palettes)


if __name__ == "__main__":
    main()
