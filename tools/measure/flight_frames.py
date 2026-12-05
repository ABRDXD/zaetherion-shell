#!/usr/bin/env python3
"""GUI-thread work per frame during room switches (the orbit flight), sub-millisecond, from Qt's own frame events.

The 144 Hz gate for motion work (docs/B_MOTION_BUILD.md): at 144 Hz the GUI thread has 6.9 ms a frame, and
desktop_nav.py on the real screen counts the frames it misses, but needs the owner's hands off. This runs
anywhere (`tools/hidden_desktop.sh python3 tools/measure/flight_frames.py`, no screen needed) and reports what
the GUI thread spends on each frame, so a change can be checked before and after on any machine.

How: the fixture view's `qs` gets `--debug PORT` (a wrapper put first on the private PATH) and `qmlprofiler`
attaches, recording only the scene graph's frame events (no binding or JS instrumentation, so the profiler adds
next to nothing). Each frame's PolishAndSync event carries the polish and animation phases in nanoseconds; their
sum is the GUI thread's own work for that frame (sync is left out: it includes waiting for the render thread,
and so the vsync). The walk is the nine rooms, `--passes` times, each switch an orbit flight from the core's
`view.open page=…`, with `--dwell` seconds so each flight lands.

Report: frames with more than 1 ms of GUI work (the flights and room builds; a room at rest costs ~0.1 ms)
and their median, p95, and how many exceed 6.9 ms (144 Hz) and 10 ms. Exit 0 always; compare runs yourself,
back to back, since a loaded machine shifts every number.

    tools/hidden_desktop.sh python3 tools/measure/flight_frames.py [--source CHECKOUT] [--passes 2] [-o out.json]
"""
import argparse
import json
import os
import socket
from pathlib import Path
import subprocess
import sys
import tempfile
import time
import xml.etree.ElementTree as ET

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from tools.measure.fixture import PAGES, ROOT, private_core

WRAPPER = """#!/bin/sh
# The fixture view (qs -n --no-color -p <entry>) opens a QML debugger port; `qs list`/`qs kill` pass through.
for a in "$@"; do case "$a" in list|kill) exec {qs} "$@";; esac; done
exec {qs} --debug {port} "$@"
"""


def frame_work(trace: Path) -> list[tuple[float, float, float]]:
    """[(seconds from the trace's start, polish ms, animations ms)] per frame, from PolishAndSync events."""
    kinds, frames, start = {}, [], None
    for event, element in ET.iterparse(trace, events=("start", "end")):
        if event == "start":
            if element.tag == "trace":
                start = int(element.get("traceStart"))
            continue
        if element.tag == "event":
            kinds[int(element.get("index"))] = {child.tag: child.text for child in element}
            element.clear()
        elif element.tag == "range":
            kind = kinds.get(int(element.get("eventIndex")), {})
            if kind.get("type") == "SceneGraph" and kind.get("sgEventType") == "6":
                a = element.attrib
                frames.append(((int(a["startTime"]) - start) / 1e9, int(a.get("timing1", 0)) / 1e6, int(a.get("timing4", 0)) / 1e6))
            element.clear()
    return frames


def summary(frames, budget=6.9):
    work = sorted(polish + animations for _, polish, animations in frames)
    active = [w for w in work if w > 1.0]
    def at(values, p):
        return round(values[min(len(values) - 1, int(len(values) * p))], 2) if values else None
    return dict(frames=len(work), active=len(active), median_ms=at(active, 0.5), p95_ms=at(active, 0.95),
                max_ms=round(active[-1], 2) if active else None, over_budget=sum(w > budget for w in active),
                over_10ms=sum(w > 10 for w in active), active_sum_ms=round(sum(active)))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--source", type=Path, default=ROOT, help="checkout whose view is measured")
    parser.add_argument("--passes", type=int, default=2)
    parser.add_argument("--dwell", type=float, default=1.2, help="seconds on each room (a flight lasts ≤ 1 s)")
    parser.add_argument("--pages", default="", help="comma-separated rooms instead of all nine")
    parser.add_argument("--port", type=int, default=0, help="QML debug port (default: a free one, so a view left over from a failed run can't block it)")
    parser.add_argument("--cache-home", type=Path, help="persistent XDG_CACHE_HOME (warm QML compile cache)")
    parser.add_argument("--trace", type=Path, help="keep the .qtd trace here")
    parser.add_argument("--list", action="store_true", help="print every frame")
    parser.add_argument("--include", default="scenegraph",
                        help="qmlprofiler features (add javascript,binding to count calls; their timings are unreliable)")
    parser.add_argument("--output", "-o", type=Path)
    args = parser.parse_args()
    pages = args.pages.split(",") if args.pages else PAGES
    if not args.port:
        with socket.socket() as probe:
            probe.bind(("localhost", 0))
            args.port = probe.getsockname()[1]
    qs = subprocess.run(["sh", "-c", "command -v qs"], capture_output=True, text=True).stdout.strip() or "/usr/bin/qs"
    with tempfile.TemporaryDirectory(prefix="fart-flight-") as scratch:
        scratch = Path(scratch)
        (scratch / "bin").mkdir()
        wrapper = scratch / "bin/qs"
        wrapper.write_text(WRAPPER.format(qs=qs, port=args.port))
        wrapper.chmod(0o755)
        trace = args.trace or scratch / "trace.qtd"
        extra = dict(PATH=f"{scratch / 'bin'}:{os.defpath}", FART_KEEP_SHELL="1", FART_KEEP_MAPPED="0")
        with private_core(source=args.source, desktop=True, cache_home=args.cache_home, extra_env=extra) as fixture:
            fixture.request("view.open", page="home")
            fixture.wait_state(True, "home")
            time.sleep(2.0)
            profiler = subprocess.Popen(["qmlprofiler", "--interactive", "--include", args.include, "--attach", "localhost",
                                         "-p", str(args.port), "-o", str(trace)],
                                        stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, text=True)
            time.sleep(1.5)
            for _ in range(args.passes):
                for page in pages:
                    fixture.request("view.open", page=page)
                    fixture.wait_state(True, page)
                    time.sleep(args.dwell)
            # Stop recording, write the trace, quit; then let the view go.
            for command, wait in (("r", 4), ("o", 3), ("q", 0)):
                profiler.stdin.write(command + "\n")
                profiler.stdin.flush()
                time.sleep(wait)
            try:
                profiler.wait(timeout=10)
            except subprocess.TimeoutExpired:
                profiler.terminate()
            fixture.request("view.close")
            time.sleep(0.3)
        if not trace.exists():
            raise SystemExit("qmlprofiler wrote no trace (did the view open its debug port?)")
        frames = frame_work(trace)
    if args.list:
        for t, polish, animations in frames:
            work = polish + animations
            print(f"{t:8.3f}s polish {polish:6.2f} animations {animations:6.2f} gui {work:6.2f} {'#' * int(work)}")
    commit = subprocess.run(["git", "-C", str(args.source), "rev-parse", "--short", "HEAD"], capture_output=True, text=True).stdout.strip()
    report = dict(source=str(args.source).replace(str(Path.home()), "~", 1), commit=commit, passes=args.passes,
                  pages=list(pages), **summary(frames))
    rendered = json.dumps(report, indent=2) + "\n"
    if args.output:
        args.output.write_text(rendered)
    print(rendered, end="")


if __name__ == "__main__":
    main()
