# The socket-level harness (built for Z226's C++ port; kept after it stopped, Z241)

Claude A, 23 November 2026. It was built so the C++ core (docs/CPP_CORE.md) could merge stage by stage only when it
behaved like the Python core over the socket. The port stopped at stage 1b on 27 Nov (Z241); the harness stays as
the core's socket-level tests: requests in, replies and events out, state files written. Test code only.
## Run it
- `python3 -m unittest discover -s tests -p "test_parity*.py"`: every scenario against one core (Python unless
  `FART_PARITY_CORE=/path/to/fartd-cpp`), plus the bookkeeping checks. About 11 s.
- Removed with the port (Z241; `git show cpp-port-stage-1b:tools/parity.py`): `tools/parity.py`, the two-core
  diff, and `tools/json_corpus.py` with its corpus.

## Files
| File | What |
|---|---|
| `tests/parity/harness.py` | `Core` (one core process on throwaway directories, fixture host) and `Peer` (one socket connection: `call`, `request`, `error`, `notify`, `subscribe`, `event`, `drain`, `until_closed`) |
| `tests/parity/normalise.py` | masks times, pids and memory as type tags (`<int>`, `<float>`), so `1` vs `1.0` still shows; random task and list ids become `t#1`, `l#1` in order of first sight |
| `tests/parity/scenarios.py` | the scenarios. Each one asserts what any core must do (`rec.equal`, `rec.same`, `rec.true`) and records what it saw (`rec.see`, `rec.file`) for the cross-core diff |
| `tests/parity/fakebin/qs` | a stand-in for Quickshell on the core's PATH (stage 2a scenarios): a "view" that says hello and records each spawn and every message it is sent in `fake-view.jsonl`; it draws nothing |
| `tests/parity/coverage.py` | what is still owed, by stage: ops, topics and the checks that aren't one op |
| `tests/test_parity.py`, `tests/test_parity_coverage.py` | the unittest entry points |

## What a core must offer the harness (any core binary given as `FART_PARITY_CORE`)
fartd-cpp has to honour these, exactly as `core/fartd.py` does, or the harness can't drive it:
- **Environment:** `FART_RUNTIME_DIR` (socket at `core.sock`, mode 0600), `FART_STATE_DIR`, `FART_CACHE_DIR`,
  `FART_HOST=fixture`, `FART_VIEW_ENTRY` (a path that doesn't exist: no view starts), `FART_MIRROR=0`, `TZ`.
- **The fixture host's log:** with `FART_FIXTURE_LOG` set, each host command the core would run is appended as one
  JSON array line, default JSON style (`["notify", "Timers", "⏰ Countdown finished"]`, `["dnd", "on"]`).
- **`FART_FIXTURE_EPOCH`** (epoch seconds, new 23 Nov): the core's wall clock starts there and runs at the real rate;
  boottime is untouched. Honoured **only with `FART_HOST=fixture`** (`fartd.fixture_epoch`; `test_parity`'s
  `FixtureClockGate`), so a stray variable can never move the desktop's clock. This is how the time-zone and DST
  scenarios pick their "now" without libfaketime.
- **Signals:** SIGTERM at any moment after the socket accepts gives a clean exit 0 and removes the socket.
- **`shutdown`** op: reply `{}`, exit 0, socket removed.

## Covered now (stages 0, 1 and 1b; 25 scenarios)
- **Protocol:** hello first, protocol and client checks, the view refused; `bad-request` for not-JSON, no op, a
  non-text op, non-object args, unpaired surrogates; `unknown-op`, `bad-args` (unknown or missing argument);
  notifications (no id, or `id: null`) answer nothing, success or failure; ids echoed whatever their JSON type;
  twenty pipelined requests answered in order; a frame split across writes; an unfinished last frame never
  answered; a line over 1 MiB closes that client only; a line just under is read; socket mode 0600.
- **Topics:** the 22 topics offered (read from the core's own `bad-args` message); snapshot keys and order for all,
  whole snapshots for ten; revs start at 0 and count changes; the event goes out before the reply that caused it;
  other subscribers get it, unsubscribed clients don't; a late subscriber gets the current rev.
- **Lifecycle:** `status` keys and order; RSS under 25 MiB; `shutdown`; SIGTERM.
- **Timers:** countdown start/pause/extend/reset/ack, its end notifies the host, bad lengths; stopwatch laps;
  pomodoro and its settings' validation; a paused countdown's elapsed survives a restart exactly and the file isn't
  rewritten.
- **Tasks:** every op and every validation error; the order rules (insert at index, move between lists, a removed
  list's tasks go home); remove then restore gives back the same task; `tasks.json` equals the snapshot; migration
  from `todo.json`; a restart rewrites no byte; ASCII escapes and compact separators; an invalid file is kept
  aside as `tasks.json.invalid`.
- **Sessions:** validation, one at a time, DND on and back off through the host, the debrief, the log line.
- **Island rest and clips settings:** validation, no event when nothing changes, kept across a restart.
- **Commands:** 34 command lines' whole replies (verbs, ambiguity, unknown verbs, durations, due words), the dates
  they give in Kolkata at 01:30, completion for eight prefixes, history order, prefix and limit.
- **Time zones and DST (Claude B's ask):** Europe/London's spring change (a session at 23:30 UTC on 29 March lands
  on the 30th: streak 1, best 2, where a fixed offset gives 3); New York's autumn change (streak and strip); due
  words on New York's change day, half an hour before the clocks go back.

## The view over the socket (Claude A, 27 Nov)
On a stand-in Quickshell (`tests/parity/fakebin/qs`). Written to give the port's stage 2a a target; kept as tests.
- `satellite_spawn_frontend_zaetherion`: a countdown's DONE spawns the view once, closed (no command): the control.
- `satellite_spawn_frontend_impasto` (Z249): the same under `FART_FRONTEND=impasto`.
- `satellite_spawn_frontend_dms` (Z240): under `FART_FRONTEND=dms` the same DONE spawns nothing and `view.state`
  stays `absent`.
- `view_command_via_key` (Z233): `view.open` from the CLI sends no `via`; `go media` typed in the view sends
  `via: "key"`; `go timers` from the CLI sends none.

## Not yet checked over the socket (tests/parity/coverage.py)
Grouped by the port's old stage labels; new core work adds a scenario or lists its op here:
2a view and ignite ops (`view.*`, `host.done`, `key.*`), a nested Hyprland run with the real view, spawn/reap timing;
2b the supervisor topic and **DMS's settings.json byte-equal after a bar off/on round-trip** (Claude B's ask);
3a sound and equaliser; 3b notifications, launcher, track and **regex ranks for inline and matching** (Claude B's
ask; the command corpus above covers command parsing now); 3c palette, wallpaper, presets, capture; 4 Overdrive,
journey, discovery, genealogy, sky, telemetry, **exhibit scores**. 65 of the 93 ops and 16 of the 22 topics are owed; 28 ops and 6
topics are covered.

## Found while building it (fixed on `a-parity`)
- **`tim 90s` started a 9-minute countdown.** The duration pattern let minutes go without their `m`, so `90s` read
  as 9 min 0 s, `45s` as 4 min 5 s (any seconds of two or more digits). The help text's own example. Fixed in
  `core/verbs/base.py`; `DurationTests` in `tests/test_core_command.py`.
- **A SIGTERM just after start killed the core outright** (exit -15, socket left behind): the socket listened
  before the signal handlers were installed. 1 in 5 quick stops before; 0 in 40 after the handlers moved first.
