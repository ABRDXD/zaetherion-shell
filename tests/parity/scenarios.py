"""Socket-level scenarios for the parity harness (Z226). Each one runs against any core: it checks what every core
must do (Record.equal and friends raise at once) and records what it saw (Record.see), so tools/parity.py can
compare two cores observation by observation.

A scenario declares the ops and topics it covers; tests/test_parity_coverage.py holds the registry to account.
"""
from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import stat
import time
from typing import Callable

from parity.harness import Core, CoreGone
from parity.normalise import Normaliser


@dataclass
class Scenario:
    name: str
    stage: str
    ops: tuple[str, ...]
    topics: tuple[str, ...]
    run: Callable
    core_args: dict = field(default_factory=dict)


SCENARIOS: dict[str, Scenario] = {}



def scenario(stage: str, ops=(), topics=(), **core_args):
    def wrap(fn):
        SCENARIOS[fn.__name__] = Scenario(fn.__name__, stage, tuple(ops), tuple(topics), fn, core_args)
        return fn
    return wrap


class Record:
    """Observations in order, normalised; failures name the step."""

    def __init__(self):
        self.seen: list[tuple[str, object]] = []
        self.normalise = Normaliser()

    def see(self, label: str, value):
        value = self.normalise(value)
        self.seen.append((label, value))
        return value

    def same(self, label: str, got, want):
        """Asserts equality but records only that it held: for values that differ run to run (times, bytes)."""
        self.see(label, got == want)
        if got != want:
            raise AssertionError(f"{label}: got {got!r}, want {want!r}")

    def file(self, label: str, data: bytes | None):
        """A state file: its parsed value (key order kept) and its text style, both normalised."""
        if data is None:
            return self.see(label, None)
        try:
            parsed = [json.loads(line) for line in data.splitlines()] if label.endswith(".jsonl") else json.loads(data)
        except ValueError:
            parsed = "<not JSON>"
        self.seen.append((label, {"value": self.normalise(parsed), "text": self.normalise.text(data)}))

    def equal(self, label: str, got, want):
        self.see(label, got)
        if got != want:
            raise AssertionError(f"{label}: got {got!r}, want {want!r}")

    def true(self, label: str, condition: bool, detail=None):
        self.see(label, bool(condition))
        if not condition:
            raise AssertionError(f"{label}: not true ({detail!r})" if detail is not None else f"{label}: not true")

    def lines(self) -> list[str]:
        return [f"{label}: {json.dumps(value, ensure_ascii=False, default=_plain)}" for label, value in self.seen]


def _plain(value):
    if isinstance(value, (set, frozenset)):
        return sorted(value, key=repr)
    if isinstance(value, bytes):
        return value.decode("utf-8", errors="backslashreplace")
    raise TypeError(type(value).__name__)


def run_scenario(sc: Scenario, which: str | None = None) -> tuple[Record, Core]:
    """Runs one scenario on a fresh core; returns its record (raises on a failed check)."""
    rec = Record()
    core = Core(which, **sc.core_args)
    try:
        core.start()
        sc.run(core, rec)
    except Exception as error:
        log = core.log()
        if log.strip():
            error.args = (f"{error.args[0] if error.args else error}\n--- {core.name} core log ---\n{log[-3000:]}",)
        raise
    finally:
        core.close()
    return rec, core


def epoch(*parts) -> float:
    """A UTC moment as epoch seconds: datetime(year, month, day, hour, minute)."""
    return datetime(*parts, tzinfo=timezone.utc).timestamp()


def ms(*parts) -> int:
    return round(epoch(*parts) * 1000)


TOPICS = ("genealogy", "timers", "tasks", "notifications", "overdrive", "session", "island", "widgets", "dock", "lock", "clips", "palette",
          "wallpaper", "equalizer", "launcher", "capture", "view", "presets", "core", "supervisor", "sfx", "journey",
          "discovery", "track", "ignite")


# ----------------------------------------------------------------------------------------------------------------
# Stage 0: the protocol itself


@scenario("0", ops=("hello",))
def protocol_hello(core, rec):
    peer = core.connect()
    rec.equal("before hello", peer.error("status"), "protocol")
    rec.equal("wrong protocol", peer.error("hello", client="cli", protocol=2), "protocol")
    rec.equal("unknown client kind", peer.error("hello", client="robot", protocol=1), "bad-args")
    rec.equal("hello without protocol", peer.error("hello", client="cli"), "bad-args")
    rec.equal("a view the core never spawned", peer.error("hello", client="view", protocol=1), "refused")
    rec.equal("still not welcome", peer.error("status"), "protocol")
    hello = peer.hello()
    rec.equal("hello's keys", list(hello), ["core"])
    rec.equal("core snapshot keys", list(hello["core"]), ["version", "protocol", "pid", "host", "startedAt"])
    rec.equal("protocol", hello["core"]["protocol"], 1)
    rec.equal("host", hello["core"]["host"], "fixture")
    rec.same("pid is the core's", hello["core"]["pid"], core.process.pid)
    rec.true("startedAt is epoch ms", abs(hello["core"]["startedAt"] - time.time() * 1000) < 60_000)
    rec.see("second hello", peer.call("hello", client="cli", protocol=1)["ok"])


@scenario("0", ops=("hello",))
def protocol_errors(core, rec):
    peer = core.client()
    peer.send_raw(b"not json\n")
    rec.equal("not JSON", peer.read(), {"id": None, "ok": False, "error": {"code": "bad-request", "message": "not JSON"}})
    peer.send_raw(b"[1,2]\n")  # valid JSON, but not a request: no id, so nothing comes back
    rec.equal("a JSON array answers nothing", peer.drain(0.3), [])
    for label, raw in (("no op", b'{"id":7}\n'), ("op not text", b'{"id":8,"op":5}\n'),
                       ("args not an object", b'{"id":9,"op":"status","args":[1]}\n'),
                       ("unpaired surrogate", b'{"id":10,"op":"task.add","args":{"text":"\\ud800"}}\n')):
        peer.send_raw(raw)
        reply = peer.read()
        rec.equal(label, (reply["ok"], reply["error"]["code"]), (False, "bad-request"))
        rec.see(f"{label} reply", reply)
    rec.equal("unknown op", peer.error("egg"), "unknown-op")
    rec.equal("unknown argument", peer.error("timer.start", kind="countdown", bogus=1), "bad-args")
    rec.equal("missing argument", peer.error("task.add"), "bad-args")
    # Requests without an id are notifications: nothing comes back, whether they work or fail.
    peer.notify("egg")
    peer.notify("status")
    peer.send({"id": None, "op": "status"})
    rec.equal("notifications answer nothing", peer.drain(0.3), [])
    rec.equal("and the line still works", peer.call("status")["ok"], True)
    # Ids are echoed as sent, whatever their type.
    for request_id in ("abc", 0, 2.5, [1], {"k": 1}):
        peer.send({"id": request_id, "op": "egg"})
        rec.equal(f"id {request_id!r} echoed", peer.read()["id"], request_id)


@scenario("0", ops=("hello", "status"))
def protocol_pipelining(core, rec):
    peer = core.client()
    peer.send_raw(b"".join(json.dumps({"id": n, "op": "status" if n % 2 else "egg"}).encode() + b"\n" for n in range(1, 21)))
    replies = [peer.read() for _ in range(20)]
    rec.equal("replies in request order", [r["id"] for r in replies], list(range(1, 21)))
    rec.equal("each its own answer", [r["ok"] for r in replies], [n % 2 == 1 for n in range(1, 21)])
    # A frame split across writes is one request; an unfinished last frame is never answered.
    peer.send_raw(b'{"id":30,')
    time.sleep(0.1)
    peer.send_raw(b'"op":"status"}\n')
    rec.equal("split frame", peer.read()["id"], 30)
    peer.send_raw(b'{"id":31,"op":"status"}')
    peer.sock.shutdown(1)  # SHUT_WR: EOF with an incomplete frame
    rec.equal("incomplete last frame: nothing, then closed", peer.until_closed(), ([], True))


@scenario("0", ops=("hello",))
def protocol_limits(core, rec):
    peer = core.client()
    big = b'{"id":1,"op":"egg","args":{"pad":"' + b"x" * ((1 << 20) + 64) + b'"}}\n'
    try:
        peer.send_raw(big)
    except (BrokenPipeError, ConnectionResetError):
        pass
    rec.equal("a line over 1 MiB closes the client", peer.closed_by_core(3), True)
    other = core.client()
    rec.equal("the core still serves others", other.call("status")["ok"], True)
    near = b'{"id":2,"op":"egg","args":{"pad":"' + b"x" * ((1 << 20) - 200) + b'"}}\n'
    other.send_raw(near)
    rec.equal("a line just under 1 MiB is read", other.read()["error"]["code"], "unknown-op")
    mode = stat.S_IMODE(os.stat(core.socket_path).st_mode)
    rec.equal("socket is private", oct(mode), oct(0o600))


@scenario("0", ops=("hello", "subscribe", "unsubscribe"), topics=TOPICS)
def protocol_subscribe(core, rec):
    peer = core.client()
    reply = peer.call("subscribe", topics=["tasks", "nope"])
    rec.equal("unknown topic", reply["error"]["code"], "bad-args")
    offered = reply["error"]["message"].split("from ", 1)[1].split(", ")
    rec.equal("topics offered", sorted(offered), sorted(TOPICS))
    rec.equal("topics not a list", peer.error("subscribe", topics="tasks"), "bad-args")
    snap = peer.subscribe(*TOPICS)
    rec.equal("result keys", list(snap), ["snapshots", "revs"])
    rec.equal("every topic snapshotted", sorted(snap["snapshots"]), sorted(TOPICS))
    rec.equal("fresh revs are 0", set(snap["revs"].values()), {0})
    for topic in TOPICS:
        rec.see(f"snapshot {topic} keys", list(snap["snapshots"][topic]))
    for topic in ("timers", "tasks", "session", "island", "clips", "core", "supervisor", "view", "ignite", "track"):
        rec.see(f"snapshot {topic}", snap["snapshots"][topic])
    rec.equal("unsubscribe", peer.request("unsubscribe", topics=list(TOPICS)), {})
    rec.equal("unsubscribe with junk", peer.request("unsubscribe", topics="x"), {})


@scenario("0", ops=("hello", "subscribe", "unsubscribe", "task.add"), topics=("tasks",))
def protocol_events(core, rec):
    a, b, c = core.client(), core.client(), core.client()
    a.subscribe("tasks")
    b.subscribe("tasks")
    c.subscribe("tasks")
    c.request("unsubscribe", topics=["tasks"])
    # The event for a change goes out before the reply to the request that made it.
    a.send({"id": 1, "op": "task.add", "args": {"text": "one"}})
    first, second = a.read(), a.read()
    rec.equal("event before reply", (first.get("event"), second.get("id")), ("tasks", 1))
    rec.equal("event shape", list(first), ["event", "rev", "data"])
    rec.equal("rev counts changes", first["rev"], 1)
    rec.equal("others see it", b.event("tasks")["rev"], 1)
    a.request("task.add", text="two")
    rec.equal("next rev", a.event("tasks")["rev"], 2)
    rec.equal("unsubscribed hear nothing", c.drain(0.3), [])
    late = core.client()
    rec.equal("a late subscriber gets the current rev", late.subscribe("tasks")["revs"], {"tasks": 2})
    rec.see("event data", first["data"])


@scenario("0", ops=("hello", "status", "shutdown"))
def lifecycle(core, rec):
    peer = core.client()
    status = peer.request("status")
    rec.equal("status keys", list(status), ["core", "view", "timers", "tasks", "notifications", "overdrive", "session"])
    rec.equal("status core keys", list(status["core"]), ["pid", "rssKiB", "uptime", "host"])
    rec.see("status", status)
    rec.true("under the 25 MiB budget", status["core"]["rssKiB"] < 25 * 1024, status["core"]["rssKiB"])
    rec.equal("shutdown", peer.request("shutdown"), {})
    rec.equal("exits cleanly", core.process.wait(5), 0)
    rec.equal("socket removed", core.socket_path.exists(), False)
    core.start()
    core.stop()
    rec.equal("SIGTERM exits cleanly", core.process.returncode, 0)
    rec.equal("and removes the socket", core.socket_path.exists(), False)


# ----------------------------------------------------------------------------------------------------------------
# Stage 1: plain state


@scenario("1", ops=("timer.start", "timer.toggle", "timer.add", "timer.reset", "timer.ack"), topics=("timers",))
def timers_countdown(core, rec):
    peer = core.client()
    peer.subscribe("timers")
    rec.equal("bad kind", peer.error("timer.start", kind="egg"), "bad-args")
    rec.equal("no length", peer.error("timer.start", kind="countdown"), "bad-args")
    for bad in (0, -5, True, "5", 10 ** 9):
        reply = peer.call("timer.start", kind="countdown", seconds=bad)
        rec.see(f"seconds {bad!r}", reply.get("error", {}).get("code") or reply["result"]["countdown"]["duration"])
    snap = peer.request("timer.start", kind="countdown", seconds=1)
    rec.equal("running", (snap["countdown"]["running"], snap["countdown"]["duration"]), (True, 1.0))
    done = peer.event("timers", lambda d: d["countdown"]["done"] is not None, timeout=5)["data"]
    rec.see("done", done["countdown"])
    rec.equal("notified", core.wait_host_call(lambda c: c[0] == "notify"), ["notify", "Timers", "⏰ Countdown finished"])
    snap = peer.request("timer.ack", kind="countdown")
    rec.equal("ack: full and ready", (snap["countdown"]["done"], snap["countdown"]["running"], snap["countdown"]["elapsed"],
                                      snap["countdown"]["duration"]), (None, False, 0.0, 1.0))
    peer.request("timer.start", kind="countdown", seconds=600)
    snap = peer.request("timer.toggle", kind="countdown")
    rec.equal("paused", snap["countdown"]["running"], False)
    snap = peer.request("timer.add", kind="countdown", seconds=60)
    rec.equal("extended", snap["countdown"]["duration"], 660.0)
    rec.equal("only countdowns extend", peer.error("timer.add", kind="stopwatch", seconds=60), "bad-args")
    snap = peer.request("timer.reset", kind="countdown")
    rec.equal("reset", (snap["countdown"]["duration"], snap["countdown"]["running"]), (0.0, False))
    rec.equal("ack with nothing done", peer.request("timer.ack")["countdown"]["done"], None)
    rec.equal("bad ack kind", peer.error("timer.ack", kind="egg"), "bad-args")
    rec.see("host calls", core.host_calls())


@scenario("1", ops=("timer.start", "timer.toggle", "timer.lap", "timer.reset", "timer.configure"), topics=("timers",))
def timers_stopwatch_pomodoro(core, rec):
    peer = core.client()
    rec.equal("lap while idle adds nothing", peer.request("timer.lap")["stopwatch"]["laps"], [])
    peer.request("timer.start", kind="stopwatch")
    time.sleep(0.05)
    snap = peer.request("timer.lap")
    rec.equal("one lap", len(snap["stopwatch"]["laps"]), 1)
    rec.true("lap is a float", isinstance(snap["stopwatch"]["laps"][0], float))
    snap = peer.request("timer.toggle", kind="stopwatch")
    rec.equal("paused keeps laps", (snap["stopwatch"]["running"], len(snap["stopwatch"]["laps"])), (False, 1))
    rec.equal("reset clears laps", peer.request("timer.reset", kind="stopwatch")["stopwatch"]["laps"], [])
    snap = peer.request("timer.start", kind="pomodoro", focus=600)
    rec.equal("pomodoro", (snap["pomodoro"]["phase"], snap["pomodoro"]["duration"], snap["pomodoro"]["lengths"]["focus"]),
              ("focus", 600.0, 600.0))
    rec.see("pomodoro snapshot", snap["pomodoro"])
    for label, args in (("unknown setting", {"pomodoro": {"lunch": 60}}), ("too short", {"pomodoro": {"focus": 30}}),
                        ("cycles 0", {"pomodoro": {"cycles": 0}}), ("cycles 13", {"pomodoro": {"cycles": 13}}),
                        ("cycles float", {"pomodoro": {"cycles": 2.0}}), ("not an object", {"pomodoro": 5}),
                        ("sound not bool", {"sound": 1})):
        rec.equal(label, peer.error("timer.configure", **args), "bad-args")
    snap = peer.request("timer.configure", pomodoro={"break": 420, "cycles": 3}, sound=True)
    rec.equal("configured", (snap["config"]["pomodoro"], snap["config"]["sound"], snap["sound"]),
              ({"focus": 1500, "break": 420, "longBreak": 900, "cycles": 3}, True, True))
    rec.equal("the running phase keeps its length", snap["pomodoro"]["duration"], 600.0)
    snap = peer.request("timer.reset", kind="pomodoro")
    rec.equal("reset takes the new lengths", (snap["pomodoro"]["duration"], snap["pomodoro"]["lengths"]["break"]), (1500, 420))
    rec.see("snapshot", snap)


@scenario("1", ops=("timer.start", "timer.toggle", "timer.configure"), topics=("timers",))
def timers_survive_restart(core, rec):
    peer = core.client()
    peer.request("timer.configure", pomodoro={"focus": 1200})
    peer.request("timer.start", kind="countdown", seconds=300)
    time.sleep(0.2)
    paused = peer.request("timer.toggle", kind="countdown")["countdown"]
    peer.request("timer.start", kind="stopwatch")
    saved = core.state("timers.json")
    rec.file("timers.json", core.state_bytes("timers.json"))
    peer.close()
    core.restart()
    snap = core.client().subscribe("timers")["snapshots"]["timers"]
    rec.same("paused countdown kept exactly", (snap["countdown"]["running"], snap["countdown"]["elapsed"],
                                               snap["countdown"]["duration"]),
             (False, paused["elapsed"], 300.0))
    rec.equal("stopwatch still running", snap["stopwatch"]["running"], True)
    rec.equal("config kept", snap["config"]["pomodoro"]["focus"], 1200)
    rec.same("file untouched by the restart", core.state("timers.json"), saved)


# ----------------------------------------------------------------------------------------------------------------
# The student plan (Z243): the study log (core/study/log.py). The vault is ~/Notes in the harness's own home.


@scenario("study", ops=("timer.start",), topics=("timers",))
def study_log(core, rec):
    peer = core.client()
    peer.subscribe("timers")
    vault = core.home / "Notes"
    vault.mkdir()
    for label, args in (("unknown subject", {"subject": "Maths"}), ("subject not text", {"subject": 3}),
                        ("topic on two lines", {"subject": "Physics", "topic": "a\nb"})):
        rec.equal(label, peer.error("timer.start", kind="pomodoro", **args), "bad-args")
    rec.equal("only a pomodoro", peer.error("timer.start", kind="countdown", seconds=5, subject="Physics"), "bad-args")
    snap = peer.request("timer.start", kind="pomodoro", focus=1, subject="olympiad maths", topic="inequalities")
    rec.equal("subject tidied", (snap["pomodoro"]["subject"], snap["pomodoro"]["topic"]), ("Olympiad Maths", "inequalities"))
    peer.event("timers", lambda d: d["pomodoro"]["done"] is not None, timeout=5)
    deadline = time.monotonic() + 5
    while core.state_bytes("study-log.jsonl") is None and time.monotonic() < deadline:
        time.sleep(0.05)
    lines = [json.loads(line) for line in (core.state_bytes("study-log.jsonl") or b"").splitlines()]
    rec.equal("one line", len(lines), 1)
    entry = lines[0]
    rec.equal("the line", {k: entry[k] for k in ("seconds", "subject", "topic")},
              {"seconds": 1, "subject": "Olympiad Maths", "topic": "inequalities"})
    note = vault / "Daily" / f"{entry['day']}.md"
    rec.equal("the daily note", note.read_text() if note.exists() else None, "- 1 s Olympiad Maths · inequalities\n")  # under a minute: seconds
    peer.close()


@scenario("1", ops=("task.add", "task.update", "task.move", "task.remove", "task.restore", "list.add", "list.rename",
                    "list.remove"), topics=("tasks",))
def tasks_ops(core, rec):
    peer = core.client()
    for label, args in (("empty", {"text": "  "}), ("not text", {"text": 5}), ("too long", {"text": "x" * 1001}),
                        ("bad due", {"text": "a", "due": "tomorrow"}), ("not a date", {"text": "a", "due": "2026-02-30"}),
                        ("bad time", {"text": "a", "due": "2026-02-03T25:00"}), ("index -1", {"text": "a", "index": -1}),
                        ("index bool", {"text": "a", "index": True}), ("index float", {"text": "a", "index": 1.0})):
        rec.equal(label, peer.error("task.add", **args), "bad-args")
    rec.equal("no such list", peer.error("task.add", text="a", list="lnope"), "not-found")
    rec.equal("1000 characters is fine", len(peer.request("task.add", text="y" * 1000)["task"]["text"]), 1000)
    a = peer.request("task.add", text="  alpha  ", due="2026-12-01")["task"]
    rec.see("added", a)
    rec.equal("trimmed", a["text"], "alpha")
    b = peer.request("task.add", text="beta", due="2026-12-01T09:30", index=0)["task"]
    shop = peer.request("list.add", name="Shop")["list"]
    rec.see("list", shop)
    c = peer.request("task.add", text="milk", list=shop["id"])["task"]
    rec.equal("order", [t["text"] for t in peer.subscribe("tasks")["snapshots"]["tasks"]["tasks"]],
              ["beta", "y" * 1000, "alpha", "milk"])
    done = peer.request("task.update", id=a["id"], done=True)["task"]
    rec.true("doneAt set", isinstance(done["doneAt"], int))
    rec.equal("undone", peer.request("task.update", id=a["id"], done=False)["task"]["doneAt"], None)
    rec.equal("done not bool", peer.error("task.update", id=a["id"], done=1), "bad-args")
    rec.equal("clear due", peer.request("task.update", id=a["id"], due=None)["task"]["due"], None)
    rec.equal("unknown change", peer.error("task.update", id=a["id"], colour="red"), "bad-args")
    rec.equal("no such task", peer.error("task.update", id="t00000000", text="x"), "not-found")
    moved = peer.request("task.update", id=b["id"], list=shop["id"])["task"]
    rec.equal("moved list", moved["list"], shop["id"])
    rec.see("move", peer.request("task.move", id=c["id"], index=5))
    rec.equal("bad move index", peer.error("task.move", id=c["id"], index=-2), "bad-args")
    removed = peer.request("task.remove", id=c["id"])
    rec.see("removed", removed)
    rec.equal("restore conflict first", peer.error("task.restore", task=a), "conflict")
    rec.equal("restore junk", peer.error("task.restore", task={"id": "x"}), "bad-args")
    restored = peer.request("task.restore", task=removed["task"], index=removed["index"])["task"]
    rec.equal("restored as it was", restored, removed["task"])
    rec.equal("rename", peer.request("list.rename", id=shop["id"], name=" Shopping ")["list"]["name"], "Shopping")
    rec.equal("long name", peer.error("list.rename", id=shop["id"], name="n" * 65), "bad-args")
    rec.equal("default stays", peer.error("list.remove", id="default"), "conflict")
    rec.equal("list removed", peer.request("list.remove", id=shop["id"]), {})
    final = peer.subscribe("tasks")["snapshots"]["tasks"]
    rec.equal("tasks moved home", {t["list"] for t in final["tasks"]}, {"default"})
    rec.see("final", final)
    rec.equal("file matches the snapshot", {k: v for k, v in core.state("tasks.json").items() if k != "version"}, final)


@scenario("1", ops=("task.add",), topics=("tasks",),
          seed={"todo.json": [{"content": " one ", "done": False}, {"content": "two", "done": True}, {"content": ""},
                              {"done": True}, "junk"]})
def tasks_migrate_and_bytes(core, rec):
    peer = core.client()
    rows = peer.subscribe("tasks")["snapshots"]["tasks"]["tasks"]
    rec.equal("migrated", [(t["text"], t["done"], t["created"]) for t in rows], [("one", False, None), ("two", True, None)])
    peer.request("task.add", text="naïve ☕ “quotes” \\ back \u2028 line")
    peer.close()
    before = core.state_bytes("tasks.json")
    rec.file("tasks.json", before)
    rec.true("ASCII escapes, compact", before.isascii() and b", " not in before and b": " not in before)
    core.restart()
    core.client().subscribe("tasks")
    rec.same("a restart rewrites nothing", core.state_bytes("tasks.json"), before)
    rec.equal("todo.json left alone", core.state("todo.json")[1], {"content": "two", "done": True})


@scenario("1", topics=("tasks",), seed={"tasks.json": "{not json"})
def tasks_invalid_file(core, rec):
    rows = core.client().subscribe("tasks")["snapshots"]["tasks"]
    rec.equal("fresh lists", rows, {"lists": [{"id": "default", "name": "Tasks"}], "tasks": []})
    rec.equal("kept aside", core.state_bytes("tasks.json.invalid"), b'"{not json"')


@scenario("1", ops=("session.start", "session.end", "session.dismiss"), topics=("session",))
def sessions(core, rec):
    peer = core.client()
    peer.subscribe("session")
    for label, args in (("bad name", {"preset": "Focus!"}), ("unknown without length", {"preset": "nap"}),
                        ("too short", {"preset": "nap", "seconds": 59}), ("too long", {"preset": "nap", "seconds": 12 * 3600 + 1}),
                        ("bool length", {"preset": "nap", "seconds": True})):
        rec.equal(label, peer.error("session.start", **args), "bad-args")
    rec.equal("nothing to end", peer.error("session.end"), "not-found")
    snap = peer.request("session.start", preset="nap", seconds=600)
    rec.see("started", snap)
    rec.equal("active", (snap["active"]["preset"], snap["active"]["seconds"]), ("nap", 600))
    rec.equal("one at a time", peer.error("session.start", preset="focus"), "conflict")
    rec.equal("DND on", core.wait_host_call(lambda c: c[0] == "dnd"), ["dnd", "on"])
    rec.file("session.json", core.state_bytes("session.json"))
    time.sleep(0.2)
    snap = peer.request("session.end")
    rec.see("ended", snap)
    rec.equal("debrief", (snap["active"], snap["last"]["preset"], snap["last"]["completed"]), (None, "nap", False))
    rec.equal("DND back off", core.wait_host_call(lambda c: c == ["dnd", "off"]), ["dnd", "off"])
    rec.equal("dismissed", peer.request("session.dismiss")["last"], None)
    rec.equal("logged", [e["preset"] for e in map(json.loads, core.state_bytes("sessions.jsonl").splitlines())], ["nap"])
    rec.file("sessions.jsonl", core.state_bytes("sessions.jsonl"))
    rec.see("host calls", core.host_calls())


@scenario("1", ops=("island.rest", "clips.set"), topics=("island", "clips"))
def island_and_clips(core, rec):
    peer = core.client()
    peer.subscribe("island", "clips")
    rec.equal("bad mode", peer.error("island.rest", item="power", mode="never"), "bad-args")
    rec.equal("bad item", peer.error("island.rest", item="toaster", mode="always"), "bad-args")
    rec.equal("unread only for inbox", peer.error("island.rest", item="power", mode="unread"), "bad-args")
    snap = peer.request("island.rest", item="inbox", mode="unread")
    rec.equal("rest", snap["rest"]["inbox"], "unread")
    rec.equal("event", peer.event("island")["data"]["rest"]["inbox"], "unread")
    peer.request("island.rest", item="inbox", mode="unread")
    rec.equal("no change, no event", [m for m in peer.drain(0.3) if m.get("event") == "island"], [])
    for key, value in (("rows", 3), ("rows", 11), ("rows", True), ("rows", 6.0), ("enterPastes", 1), ("showImages", "no"),
                       ("colour", "red")):
        rec.equal(f"clips {key}={value!r}", peer.error("clips.set", key=key, value=value), "bad-args")
    rec.equal("clips rows", peer.request("clips.set", key="rows", value=10), {"enterPastes": False, "rows": 10, "showImages": True})
    peer.request("clips.set", key="enterPastes", value=True)
    rec.file("island.json", core.state_bytes("island.json"))
    rec.file("clips.json", core.state_bytes("clips.json"))
    peer.close()
    core.restart()
    snap = core.client().subscribe("island", "clips")["snapshots"]
    rec.equal("kept", (snap["island"]["rest"]["inbox"], snap["clips"]["rows"], snap["clips"]["enterPastes"]), ("unread", 10, True))


# ----------------------------------------------------------------------------------------------------------------
# Stage 1b: the desktop widgets' layout (core/widgets.py)


def _reply(peer, op, **args):
    """The whole reply minus its id: error codes *and* messages, so both cores must word them the same."""
    reply = peer.call(op, **args)
    reply.pop("id", None)
    return reply


@scenario("1b", ops=("widgets.place", "widgets.layout", "widgets.reset", "widgets.show", "widgets.board"), topics=("widgets",))
def widgets_ops(core, rec):
    peer = core.client()
    rec.see("fresh", peer.subscribe("widgets")["snapshots"]["widgets"])
    rec.equal("nothing written yet", core.state_bytes("widgets.json"), None)
    good = {"monitor": "eDP-1", "column": 2, "span": 8, "y": 0.5, "angle": 0}
    for label, change in (("unknown widget", {"widget": "lamp"}), ("widget not text", {"widget": 5}),
                          ("widget none", {"widget": None}), ("widget a list", {"widget": [1]}),
                          ("widget a dict", {"widget": {"a": 1}}), ("monitor spaces", {"monitor": "eDP 1"}),
                          ("monitor long", {"monitor": "M" * 65}), ("monitor number", {"monitor": 5}),
                          ("monitor empty", {"monitor": ""}), ("monitor non-ASCII", {"monitor": "écran"}),
                          ("span 2", {"span": 2}), ("span 13", {"span": 13}), ("off the grid", {"column": 10, "span": 3}),
                          ("column -1", {"column": -1}), ("y over", {"y": 1.5}), ("y under", {"y": -0.01}),
                          ("y text", {"y": "0.5"}), ("y bool", {"y": True}), ("angle 181", {"angle": 181}),
                          ("angle float", {"angle": 1.0}), ("column bool", {"column": True}),
                          ("column float", {"column": 2.0}), ("span huge", {"span": 10 ** 30}), ("y huge", {"y": 10 ** 30}),
                          ("y null", {"y": None})):
        rec.see(label, _reply(peer, "widgets.place", **{**good, **change}))
    rec.see("missing arg", _reply(peer, "widgets.place", monitor="eDP-1", column=2, span=8, y=0.5))
    placed = peer.request("widgets.place", **{**good, "y": 0.123456, "angle": -180})
    rec.see("placed, y rounded", placed)
    rec.equal("an event", peer.event("widgets")["data"]["monitors"], placed["monitors"])
    rec.see("y 1 as int", peer.request("widgets.place", **{**good, "monitor": "HDMI-A-1", "y": 1, "column": 0, "span": 12}))
    peer.event("widgets")
    peer.request("widgets.place", **{**good, "monitor": "HDMI-A-1", "y": 1.0, "column": 0, "span": 12})
    rec.equal("the same pose is no change", [m for m in peer.drain(0.3) if "event" in m], [])
    rec.file("after places", core.state_bytes("widgets.json"))
    for label, name in (("empty", ""), ("spaces", "   "), ("33 characters", "x" * 33), ("control", "a\x01b"),
                        ("not text", 5), ("null", None)):
        rec.see(f"layout {label}", _reply(peer, "widgets.layout", name=name))
    rec.see("new layout, stripped, copies", peer.request("widgets.layout", name="  Study ☕  "))
    rec.see("32 characters with emoji", peer.request("widgets.layout", name="é" * 31 + "☕"))
    rec.see("back to Default", peer.request("widgets.layout", name="Default"))
    peer.drain(0.3)
    peer.request("widgets.layout", name="Default")
    rec.equal("the current layout is no change", [m for m in peer.drain(0.3) if "event" in m], [])
    for n in range(9):
        peer.request("widgets.layout", name=f"L{n}")
    rec.see("a 13th layout", _reply(peer, "widgets.layout", name="L9"))
    for n in range(14):  # eDP-1 and HDMI-A-1 are there: 16 in all
        peer.request("widgets.place", **{**good, "monitor": f"DP-{n}"})
    rec.see("a 17th monitor", _reply(peer, "widgets.place", **{**good, "monitor": "DP-99"}))
    rec.see("a known monitor still moves", peer.request("widgets.place", **{**good, "monitor": "DP-3", "angle": 45}))
    rec.see("show not bool", _reply(peer, "widgets.show", on=1))
    rec.see("hidden", peer.request("widgets.show", on=False))
    rec.see("shown", peer.request("widgets.show", on=True))
    rec.see("reset an untouched face", peer.request("widgets.reset"))
    block = {"key": "volume", "id": "volume", "col": 2, "row": 0, "size": "2x1"}
    for label, blocks in (("board not a list", "x"), ("a key twice", [block, block]), ("col 8", [{**block, "col": 8}]),
                          ("row bool", [{**block, "row": True}]), ("size 9x9", [{**block, "size": "9x9"}]),
                          ("key with a space", [{**block, "key": "a b"}]), ("49 blocks", [{**block, "key": f"k{i}"} for i in range(49)])):
        rec.see(label, _reply(peer, "widgets.board", blocks=blocks))
    rec.see("a board arranged", peer.request("widgets.board", blocks=[block]))
    rec.see("an empty board", peer.request("widgets.board", blocks=[]))
    rec.see("the default again", peer.request("widgets.board"))
    peer.close()
    rec.file("widgets.json", core.state_bytes("widgets.json"))


# A version 1 file with everything a hand or an old core could leave: the old "original" ink, a float hour, junk
# layouts past the limits, bad monitors and poses, an unknown widget, and a y that rounds on load.
_WIDGETS_V1 = {
    "shown": "yes",
    "layout": "Study",
    "layouts": {
        "Study": {"eDP-1": {"clock": {"column": 1, "span": 10, "y": 0.123456, "angle": 5}, "lamp": {"column": 0}},
                  "bad monitor!": {"clock": {"column": 1, "span": 10, "y": 0.5, "angle": 0}},
                  "HDMI-A-1": {"clock": {"column": 11, "span": 3, "y": 0.5, "angle": 0}},
                  "DP-1": {"clock": {"column": 0, "span": 12, "y": True, "angle": 0}},
                  "DP-2": "not poses"},
        "a\u0001b": {}, "": {}, "x" * 33: {}, "Fine ☕": [],
        **{f"L{n}": {"DP-9": {"clock": {"column": n % 9, "span": 3, "y": 0, "angle": -180}}} for n in range(14)},
    },
    "face": {"hours": 24.0, "spacing": "wide", "ink": "original", "date": "short", "extra": 1},
}


@scenario("1b", ops=("widgets.place", "widgets.reset"), topics=("widgets",), seed={"widgets.json": _WIDGETS_V1})
def widgets_load_and_bytes(core, rec):
    peer = core.client()
    rec.see("loaded", peer.subscribe("widgets")["snapshots"]["widgets"])
    rec.equal("loading writes nothing", core.state_bytes("widgets.json"), json.dumps(_WIDGETS_V1).encode())
    rec.see("a float hour is still the default face", peer.request("widgets.reset"))
    peer.request("widgets.place", monitor="eDP-1", column=0, span=3, y=0.25, angle=-1)
    peer.close()
    before = core.state_bytes("widgets.json")
    rec.file("widgets.json", before)
    core.restart()
    rec.see("after a restart", core.client().subscribe("widgets")["snapshots"]["widgets"])
    rec.same("a restart rewrites nothing", core.state_bytes("widgets.json"), before)


@scenario("1b", topics=("widgets",), seed={"widgets.json": {"version": 2, "face": {"ink": "original", "hours": 12}}})
def widgets_version_two_keeps_original_ink(core, rec):
    rec.see("ink kept", core.client().subscribe("widgets")["snapshots"]["widgets"]["face"])


@scenario("1b", topics=("widgets",), seed={"widgets.json": "[" * 100000})
def widgets_nested_too_deep(core, rec):
    # Python's json.loads raised RecursionError here and the core stopped at start (store.read_json now calls it invalid).
    rec.see("defaults", core.client().subscribe("widgets")["snapshots"]["widgets"])


@scenario("1b", topics=("widgets",), seed={"widgets.json": "{not json"})
def widgets_invalid_file(core, rec):
    rec.see("defaults", core.client().subscribe("widgets")["snapshots"]["widgets"])
    rec.equal("left as it is", core.state_bytes("widgets.json"), b"{not json")



@scenario("1b", ops=("dock.pin", "dock.unpin", "dock.move"), topics=("dock",))
def dock_pins(core, rec):
    peer = core.client()
    rec.see("first run: the default pins", peer.subscribe("dock")["snapshots"]["dock"])
    rec.equal("nothing written yet", core.state_bytes("dock.json"), None)
    for label, value in (("id not text", 5), ("id empty", ""), ("id with a space", "a b"), ("id with a slash", "a/b"),
                         ("id 129 characters", "a" * 129), ("id null", None)):
        rec.see(f"pin {label}", _reply(peer, "dock.pin", id=value))
        rec.see(f"unpin {label}", _reply(peer, "dock.unpin", id=value))
    rec.see("pin an app the list doesn't hold", _reply(peer, "dock.pin", id="nowhere"))
    rec.see("pin a pinned app is no change", peer.request("dock.pin", id="kitty"))
    rec.see("move an unpinned app", _reply(peer, "dock.move", id="nowhere", to=0))
    for label, to in (("to -1", -1), ("to past the end", 3), ("to bool", True), ("to float", 1.0), ("to text", "1")):
        rec.see(f"move {label}", _reply(peer, "dock.move", id="kitty", to=to))
    rec.see("the terminal first", peer.request("dock.move", id="kitty", to=0))
    rec.equal("an event", peer.event("dock")["data"]["pins"], ["kitty", "firefox", "org.gnome.Nautilus"])
    peer.request("dock.move", id="kitty", to=0)
    peer.request("dock.unpin", id="nowhere")
    rec.equal("the same place and an unpinned app are no change", [m for m in peer.drain(0.3) if "event" in m], [])
    rec.see("the file manager unpinned", peer.request("dock.unpin", id="org.gnome.Nautilus"))
    peer.close()
    before = core.state_bytes("dock.json")
    rec.file("dock.json", before)
    core.restart()
    rec.see("after a restart", core.client().subscribe("dock")["snapshots"]["dock"])
    rec.same("a restart rewrites nothing", core.state_bytes("dock.json"), before)


@scenario("1b", ops=("dock.show",), topics=("dock",))
def dock_shown(core, rec):
    # Z254: the desktop menu's Hide dock / Show dock, kept with the pins.
    peer = core.client()
    rec.equal("on at first", peer.subscribe("dock")["snapshots"]["dock"]["shown"], True)
    for label, value in (("on as text", "no"), ("on as a number", 0), ("on null", None)):
        rec.see(f"show {label}", _reply(peer, "dock.show", on=value))
    rec.see("off", peer.request("dock.show", on=False))
    rec.equal("an event", peer.event("dock")["data"]["shown"], False)
    peer.request("dock.show", on=False)
    rec.equal("off again is no change", [m for m in peer.drain(0.3) if "event" in m], [])
    peer.close()
    core.restart()
    rec.equal("still off after a restart", core.client().subscribe("dock")["snapshots"]["dock"], {"pins": ["firefox", "org.gnome.Nautilus", "kitty"], "shown": False})


@scenario("1b", topics=("dock",), seed={"dock.json": {"version": 1, "pins": ["kitty", "kitty", 5, "a b", "gone"]}})
def dock_saved_pins_cleaned(core, rec):
    # Repeats and bad ids go; an app that has gone keeps its place.
    rec.see("cleaned", core.client().subscribe("dock")["snapshots"]["dock"])


@scenario("1b", topics=("dock",), seed={"dock.json": "{not json"})
def dock_invalid_file(core, rec):
    rec.see("defaults", core.client().subscribe("dock")["snapshots"]["dock"])
    rec.equal("left as it is", core.state_bytes("dock.json"), b"{not json")


# Lines that never open the view (a bare room verb would try to spawn it). Each reply is compared whole.
COMMAND_LINES = (
    "", "   ", "?", "t", "zzz", "TIM 25", "tim 90s", "tim 45s", "tim 1h30", "tim 1m30s", "tim 2h10m15s", "tim 5x",
    "tim 25 26", "tim lap", "tim pause", "tim stop", "sw", "sw now", "focus", "focus 50", "focus 50 60", "tim focus 30",
    "task buy milk !tomorrow", "task call mum !fri", "task plan !+3d", "task trip !+2w", "task x !2026-02-30",
    "task y !someday", "task @Tasks z !today", "task  spaced   words  ", "isl", "island rest power never",
    "island rest inbox unread", "task " + "w" * 1001,
)


@scenario("1", ops=("cmd.run", "cmd.complete", "cmd.history"), topics=("tasks", "timers"),
          tz="Asia/Kolkata", env={"FART_FIXTURE_EPOCH": str(epoch(2026, 11, 23, 20, 0))})
def commands(core, rec):
    # 23 Nov 20:00 UTC is 24 Nov 01:30 in Kolkata (a Tuesday): the verbs' "today" is the local one.
    peer = core.client()
    for line in COMMAND_LINES:
        reply = peer.call("cmd.run", line=line)
        rec.see(f"run {line[:40]!r}", reply.get("result", reply.get("error")))
    dues = [t["due"] for t in peer.subscribe("tasks")["snapshots"]["tasks"]["tasks"]]
    rec.equal("local dates", dues, ["2026-11-25", "2026-11-27", "2026-11-27", "2026-12-08", "2026-11-24", None])
    for bad in ({"line": 5}, {"line": "x" * 5000}, {"line": "?", "record": "yes"}, {"line": "?", "fallthrough": 1}):
        rec.see(f"cmd.run {list(bad)}", peer.error("cmd.run", **bad))
    for text in ("", "t", "ta", "tim ", "task bu", "is", "zz", "?"):
        rec.see(f"complete {text!r}", peer.request("cmd.complete", text=text))
    peer.request("cmd.run", line="tim 25", record=True)
    peer.request("cmd.run", line="tim  5", record=True)
    peer.request("cmd.run", line="tim 25", record=True)
    rec.equal("history, newest last", peer.request("cmd.history")["lines"], ["tim 5", "tim 25"])
    rec.equal("history prefix", peer.request("cmd.history", prefix="tim 2")["lines"], ["tim 25"])
    rec.see("history limit", peer.request("cmd.history", limit=1))


# The DST trap: Europe/London went to summer time at 01:00 UTC on 29 March 2026. A session at 23:30 UTC on the
# 29th is 00:30 on the 30th locally; the two before it (27th, 28th, still GMT) stay on their own days. A core that
# applies one fixed offset to every timestamp gets a three-day streak instead of 1 (best 2).
@scenario("1", topics=("session",), tz="Europe/London", env={"FART_FIXTURE_EPOCH": str(epoch(2026, 3, 30, 11, 0))},
          seed={"sessions.jsonl": "".join(json.dumps({"preset": "focus", "start": ms(2026, 3, d, 23, 30), "seconds": 1200}) + "\n"
                                          for d in (27, 28, 29)) + "not json\n" + json.dumps({"preset": 5}) + "\n"})
def time_zone_dst(core, rec):
    streak = core.client().subscribe("session")["snapshots"]["session"]["streak"]
    rec.equal("streak across the DST change", (streak["current"], streak["best"]), (1, 2))
    rec.equal("strip, 17th to 30th March", streak["minutes"], [0] * 10 + [20, 20, 0, 20])


# New York left summer time at 06:00 UTC on 1 November 2026. "Now", 04:30 UTC on the 2nd, is 23:30 EST on 1 Nov.
# Sessions: 03:30 UTC on the 1st is 23:30 EDT on 31 Oct; 05:30 UTC is 01:30 EDT on 1 Nov; 04:30 UTC on the 2nd is
# 23:30 EST on 1 Nov. A core using today's offset (EST) for all of them still agrees; one using EDT puts the last on
# 2 November and makes "today" the 2nd.
@scenario("1", topics=("session",), tz="America/New_York", env={"FART_FIXTURE_EPOCH": str(epoch(2026, 11, 2, 4, 30))},
          seed={"sessions.jsonl": "".join(json.dumps({"preset": "deep", "start": ms(2026, 11, d, h, 30), "seconds": 900}) + "\n"
                                          for d, h in ((1, 3), (1, 5), (2, 4)))})
def time_zone_dst_fall(core, rec):
    streak = core.client().subscribe("session")["snapshots"]["session"]["streak"]
    rec.equal("streak", (streak["current"], streak["best"]), (2, 2))
    rec.equal("strip ends 31 Oct, 1 Nov", streak["minutes"][-2:], [15, 30])


@scenario("1", ops=("cmd.run",), topics=("tasks",), tz="America/New_York",
          env={"FART_FIXTURE_EPOCH": str(epoch(2026, 11, 1, 5, 30))})
def time_zone_due_on_dst_day(core, rec):
    # 05:30 UTC on 1 Nov is 01:30 EDT, half an hour before the clocks go back: "today" is 1 November.
    peer = core.client()
    for line in ("task a !today", "task b !tomorrow", "task c !sun", "task d !+1w"):
        peer.request("cmd.run", line=line)
    dues = [t["due"] for t in peer.subscribe("tasks")["snapshots"]["tasks"]["tasks"]]
    rec.equal("dates", dues, ["2026-11-01", "2026-11-02", "2026-11-08", "2026-11-08"])


@scenario("1", topics=("core",), env={"FART_FIXTURE_EPOCH": "1000000000"})
def fixture_clock(core, rec):
    started = core.client().subscribe("core")["snapshots"]["core"]["startedAt"]
    rec.true("the fixture clock moves the core's wall clock", abs(started - 1_000_000_000_000) < 30_000, started)


# ----------------------------------------------------------------------------------------------------------------
# The view, over the socket (Claude A, 27 Nov): Z240's satellites under DMS and Z233's `via`.
# tests/parity/fakebin/qs stands in for Quickshell: a "view" that only records what it is sent.

FAKE_PATH = f"{Path(__file__).resolve().parent / 'fakebin'}:{os.environ.get('PATH', os.defpath)}"


def fake_view_log(core) -> list[dict]:
    path = core.runtime / "fake-view.jsonl"
    return [json.loads(line) for line in path.read_text().splitlines()] if path.exists() else []


def wait_fake_view(core, predicate, timeout: float = 5.0) -> list[dict]:
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        log = fake_view_log(core)
        if predicate(log):
            return log
        time.sleep(0.02)
    raise AssertionError(f"the fake view's log never matched: {fake_view_log(core)!r}")


def spawns(log) -> int:
    return sum("spawned" in entry for entry in log)


def view_commands(log) -> list[dict]:
    return [entry["got"]["data"] for entry in log if entry.get("got", {}).get("event") == "view.command"]


@scenario("2a", ops=("timer.start",), env={"PATH": FAKE_PATH})
def satellite_spawn_frontend_zaetherion(core, rec):
    # The control for the next scenario: with ZÆTHERION's own frontend, a countdown's DONE spawns the view closed.
    peer = core.client()
    peer.request("timer.start", kind="countdown", seconds=1)
    core.wait_host_call(lambda call: call[0] == "notify")
    log = wait_fake_view(core, lambda log: spawns(log) >= 1)
    rec.equal("spawned once", spawns(log), 1)
    rec.equal("spawned closed (no command)", view_commands(log), [])


@scenario("2a", ops=("timer.start",), env={"PATH": FAKE_PATH, "FART_FRONTEND": "dms"})
def satellite_spawn_frontend_dms(core, rec):
    # Z240: under FART_FRONTEND=dms, DMS's own frontend runs and the core never wakes our view by itself.
    peer = core.client()
    peer.request("timer.start", kind="countdown", seconds=1)
    core.wait_host_call(lambda call: call[0] == "notify")
    time.sleep(1.5)  # the control spawns well within this
    rec.equal("no spawn", spawns(fake_view_log(core)), 0)
    rec.equal("view still absent", peer.request("status")["view"]["state"], "absent")


@scenario("2a", ops=("timer.start",), env={"PATH": FAKE_PATH, "FART_FRONTEND": "impasto"})
def satellite_spawn_frontend_impasto(core, rec):
    # Z249: under FART_FRONTEND=impasto, Impasto's own frontend runs: the same.
    satellite_spawn_frontend_dms(core, rec)


@scenario("2a", ops=("cmd.run",),
          env={"PATH": FAKE_PATH, "FAKE_VIEW_SEND": json.dumps([["cmd.run", {"line": "go media"}]])})
def view_command_via_key(core, rec):
    # Z233: a room verb typed in the view sends `via: "key"` (the short path); the CLI's keeps the flight.
    peer = core.client()
    peer.request("view.open", page="home")
    log = wait_fake_view(core, lambda log: any(c.get("via") for c in view_commands(log)))
    peer.request("cmd.run", line="go timers")
    log = wait_fake_view(core, lambda log: len(view_commands(log)) >= 3)
    rec.equal("commands the view got", view_commands(log), [
        {"action": "open", "page": "home", "from": None},
        {"action": "open", "page": "media", "from": None, "via": "key"},
        {"action": "open", "page": "timers", "from": None},
    ])


# ----------------------------------------------------------------------------------------------------------------
# The student plan (Z243): TeXImage's renderer (core/study/tex.py), against tests/fakemicrotex

FAKE_MICROTEX = str(Path(__file__).resolve().parents[1] / "fakemicrotex")


@scenario("study", ops=("tex.render",), env={"FART_MICROTEX": FAKE_MICROTEX})
def tex_render(core, rec):
    peer = core.client()
    ready = peer.request("tex.render", source=r"\int_0^1 x^2\,dx", size=20, color="#ffe0e0e0")
    rec.equal("ready", ready["state"], "ready")
    path = Path(ready["path"])
    rec.equal("in the cache", path.parent, core.home / "cache/zaetherion/tex")
    rec.true("drawn in the ink", 'fill="#ffe0e0e0"' in path.read_text())
    rec.equal("again, the same file", peer.request("tex.render", source=r"\int_0^1 x^2\,dx", size=20, color="#ffe0e0e0"), ready)
    rec.equal("invalid", peer.request("tex.render", source="\\frac{"), {"state": "failed", "reason": "invalid"})
    rec.equal("empty", peer.request("tex.render", source="  "), {"state": "empty"})
    for label, args in (("source not text", {"source": 5}), ("size 0", {"source": "x", "size": 0}),
                        ("colour a name", {"source": "x", "color": "red"})):
        rec.equal(label, peer.error("tex.render", **args), "bad-args")
    peer.close()


@scenario("study", ops=("tex.render",), env={"FART_MICROTEX": "/nonexistent"})
def tex_render_without_microtex(core, rec):
    # Z242: without MicroTeX every render says so, and TeXImage shows the source.
    rec.equal("unavailable", core.client().request("tex.render", source="x^2"), {"state": "unavailable"})


__all__ = ["SCENARIOS", "Scenario", "Record", "run_scenario", "CoreGone", "TOPICS"]
