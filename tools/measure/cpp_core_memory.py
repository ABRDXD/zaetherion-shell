"""Both cores' memory, by docs/measurements/cpp-core-stage1.txt's method plus each later stage's workload (1b: widgets).

Each core through tests/parity/harness.py (fixture host, private dirs, no view, no bus); one client subscribed to
core, tasks, timers, session and widgets; /proc/<pid>/smaps_rollup after 1 s idle, then after the workload.
Run: python3 -I tools/measure/cpp_core_memory.py "$PWD" core-cpp/build/fartd-cpp (from the repository root).
"""
import sys
import time
from pathlib import Path

REPO, CPP = Path(sys.argv[1]), sys.argv[2]
sys.path.insert(0, str(REPO / "tests"))
from parity.harness import Core  # noqa: E402

FIELDS = ("Rss", "Pss", "Private_Dirty", "Shared_Clean")


def smaps(pid):
    out = {}
    for line in Path(f"/proc/{pid}/smaps_rollup").read_text().splitlines():
        key, _, value = line.partition(":")
        if key in FIELDS:
            out[key] = int(value.split()[0])
    return out


def workload(peer):
    for n in range(200):
        peer.request("task.add", text=f"task {n}", due="2026-12-01")
    peer.request("timer.start", kind="countdown", seconds=600)
    peer.request("timer.start", kind="stopwatch")
    peer.request("session.start", preset="nap", seconds=600)
    for n in range(500):
        peer.request("cmd.run", line="tim 25" if n % 2 else "task x !fri")
    # Widgets: 12 layouts (Default left empty, 11 new ones with 16 monitors each), then 400 moves.
    for layout in range(11):  # plus Default: 12, the limit
        peer.request("widgets.layout", name=f"Layout {layout}")
        for monitor in range(16):
            peer.request("widgets.place", monitor=f"DP-{monitor}", column=monitor % 9, span=3, y=monitor / 16, angle=monitor)
    for n in range(400):
        peer.request("widgets.place", monitor=f"DP-{n % 16}", column=n % 9, span=3, y=(n % 100) / 100, angle=n % 180)
    # 10,000 pipelined requests, 100 at a time: unread replies past the core's slow-client limit drop the line.
    for batch in range(100):
        for n in range(100):
            peer.send({"id": 10_000 + batch * 100 + n, "op": "status", "args": {}})
        for _ in range(100):
            while "id" not in peer.read():
                pass


def run(which):
    core = Core(which)
    try:
        core.start()
        peer = core.client()
        peer.subscribe("core", "tasks", "timers", "session", "widgets")
        time.sleep(1)
        idle = smaps(core.process.pid)
        workload(peer)
        time.sleep(1)
        return idle, smaps(core.process.pid)
    finally:
        core.close()


for name, which in (("python core/fartd.py", None), ("fartd-cpp", CPP)):
    runs = [run(which) for _ in range(3)]
    for phase, index in (("idle", 0), ("after the workload", 1)):
        cells = "  ".join(f"{k} " + "/".join(f"{r[index][k]:5d}" for r in runs) for k in FIELDS)
        print(f"{name:21} {phase:19} {cells}")
