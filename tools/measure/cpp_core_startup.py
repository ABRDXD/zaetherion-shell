"""Both cores' start-up time: from exec to the first `status` reply, cold and warm.

Same harness method as cpp_core_memory.py: each core through tests/parity/harness.py's layout (fixture host,
private directories, no view, no bus). The clock starts just before exec; the script then tries the socket every
0.5 ms and, once it accepts, sends `hello` and `status` pipelined; the clock stops when the status reply arrives.

Cold: before each run, every file the core read on a previous start is dropped from the page cache with
posix_fadvise(DONTNEED) (the executable, its mapped libraries, and for Python the interpreter, the core's sources
and bytecode and the standard library). No root needed. Pages another process still maps (Quickshell maps
libQt6Core and ICU on the desktop) can't be dropped this way, so cold here is "cold as on the desktop", not
"cold after boot". Warm: the same start right after the previous one.

Run: python3 -I tools/measure/cpp_core_startup.py "$PWD" core-cpp/build/fartd-cpp [--runs 10] (repository root).
"""
import argparse
import json
import os
import socket
import subprocess
import sys
import sysconfig
import time
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("repo", type=Path)
parser.add_argument("cpp")
parser.add_argument("--runs", type=int, default=10)
args = parser.parse_args()

REPO = args.repo.resolve()
sys.path.insert(0, str(REPO / "tests"))
from parity.harness import PROTOCOL, Core  # noqa: E402


def files_under(*roots):
    for root in roots:
        root = Path(root)
        if root.is_file():
            yield root
        elif root.is_dir():
            yield from (p for p in root.rglob("*") if p.is_file() and not p.is_symlink())


def mapped_files(pid):
    seen = set()
    for line in Path(f"/proc/{pid}/maps").read_text().splitlines():
        parts = line.split(maxsplit=5)
        if len(parts) == 6 and parts[5].startswith("/"):
            seen.add(parts[5])
    return seen


def evict(paths):
    for path in paths:
        try:
            fd = os.open(path, os.O_RDONLY)
        except OSError:
            continue
        try:
            os.posix_fadvise(fd, 0, 0, os.POSIX_FADV_DONTNEED)
        finally:
            os.close(fd)


def time_start(core):
    """Milliseconds from exec to the first status reply."""
    core._layout()
    log = core.log_path.open("ab")
    start = time.perf_counter_ns()
    core.process = subprocess.Popen(core.command, env=core.env, cwd="/", stdin=subprocess.DEVNULL,
                                    stdout=subprocess.DEVNULL, stderr=log, start_new_session=True)
    log.close()
    path = str(core.socket_path)
    while True:
        sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        try:
            sock.connect(path)
            break
        except (FileNotFoundError, ConnectionRefusedError):
            sock.close()
            if core.process.poll() is not None:
                raise RuntimeError(f"{core.name} exited with {core.process.returncode}:\n{core.log()}")
            if time.perf_counter_ns() - start > 10e9:
                raise RuntimeError(f"{core.name} did not open its socket in 10 s")
            time.sleep(0.0005)
    hello = {"id": 1, "op": "hello", "args": {"client": "cli", "protocol": PROTOCOL}}
    status = {"id": 2, "op": "status", "args": {}}
    sock.sendall((json.dumps(hello) + "\n" + json.dumps(status) + "\n").encode())
    buffer = b""
    sock.settimeout(10)
    while True:
        while b"\n" not in buffer:
            chunk = sock.recv(65536)
            if not chunk:
                raise RuntimeError(f"{core.name} closed the connection")
            buffer += chunk
        line, buffer = buffer.split(b"\n", 1)
        message = json.loads(line)
        if message.get("id") == 2:
            elapsed = (time.perf_counter_ns() - start) / 1e6
            if not message.get("ok"):
                raise RuntimeError(f"status failed: {message}")
            break
    files = mapped_files(core.process.pid)
    sock.close()
    core.close()
    return elapsed, files


def measure(which):
    extra = []
    if which is None:
        extra = [sys.executable, REPO / "core", REPO / "adapters", sysconfig.get_paths()["stdlib"]]
    _, files = time_start(Core(which))  # one uncounted start: learn what to evict, fill the caches
    cold, warm = [], []
    for _ in range(args.runs):
        evict(sorted(files) + [str(p) for p in files_under(*extra)])
        elapsed, files = time_start(Core(which))
        cold.append(elapsed)
    for _ in range(args.runs):
        warm.append(time_start(Core(which))[0])
    return cold, warm


def line(name, phase, values):
    ordered = sorted(values)
    median = (ordered[len(ordered) // 2 - 1] + ordered[len(ordered) // 2]) / 2 if len(ordered) % 2 == 0 \
        else ordered[len(ordered) // 2]
    raw = " ".join(f"{v:.1f}" for v in values)
    print(f"{name:21} {phase:5} median {median:6.1f}  min {ordered[0]:6.1f}  max {ordered[-1]:6.1f}  ms  [{raw}]")


for name, which in (("python core/fartd.py", None), ("fartd-cpp", args.cpp)):
    cold, warm = measure(which)
    line(name, "cold", cold)
    line(name, "warm", warm)
