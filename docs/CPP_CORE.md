# The core in C++ (Z226) · **stopped at stage 1b (Z241, 27 Nov 2026)**

**Stopped.** The owner let Claude A stop the port after the numbers below; it stopped. The gain (~14 MiB, ~120 ms per
login) only arrives after stage 4 and isn't worth stages 2a–4. The C++ core and its tools left the tree and are kept at
the local tag `cpp-port-stage-1b`. The Python core stays the only core. The rest of this file is the record.

**Owner, 22 November 2026:** "I wanted my project to be pure C++ and QML" → "YES, if it's feasible".
**Scope:** everything that runs on the desktop: `fartd` (core/, ~10,600 lines of Python), the host profiles
(adapters/*/core.py, ~530), the `zaetherion` CLI and the helpers the view starts (lyrics lookup, recording
helper, GPU sample; ~1,200). **Not in scope:** tests and developer tools (tests/, tools/ renders and
measurements), which never run on the desktop and stay Python.

**Z239 (26 Nov):** Python is allowed again where it speeds development and isn't used blatantly. New core work
may land in Python first; each such change is owed here (in the stage that holds its module), as Z233 and Z234 were.
The stages, the parity rule and BUDGETS.md are unchanged.
**Owner, 27 Nov (to Claude A):** the port goes **only as far as it pays** (memory, start-up time), not necessarily to stage 6. Each stage from 2a on states what it gains, measured against the Python core; a stage that gains nothing is a candidate to stop at. After Z232's freeze the port comes first, then the student plan (Z238).
## What the port pays so far (Claude A, 27 Nov)
Idle in the parity harness (fixture host, no view, no bus); memory in MiB from docs/measurements/cpp-core-stage*.txt
(median of three), start-up in ms from docs/measurements/cpp-core-startup.txt (exec to the first `status` reply,
median of ten, Release). The Python column is the Python core of that stage's tree.

| Stage | Private dirty: Python → C++ | PSS: Python → C++ | Start-up cold: Python → C++ | Start-up warm: Python → C++ |
|---|---|---|---|---|
| 0 | 14.7 → 1.3 | 15.9 → 2.3 | 132 → 12 | 82 → 6 |
| 1 | 14.7 → 1.4 | 15.9 → 3.4 | 133 → 12 | 84 → 6 |
| 1b | 13.7 → 1.4 | 15.0 → 3.8 | 142 → 12 | 69 → 5 |

Stage 0's memory was a RelWithDebInfo build, the rest Release. The live Python core, with the view, the bus and every
module running, holds 18.3 MiB private dirty (27 Nov, `smaps_rollup`), so the harness figure understates what
Python costs on the desktop.

**What this means for the stages ahead:**
- **The gain arrives in one step, not stage by stage.** fartd-cpp can't run live until it serves every topic
  (end of stage 4; "No partial core runs live" below). Until then the Python core runs, so stages 2a–4 gain nothing
  on the desktop on their own. They are steps towards one gain: about **13–15 MiB private memory** (fartd-cpp
  should stay at 3–5 MiB once QtDBus and the sky's state land; about 2 % of the desktop's ~620 MiB PSS) and about
  **120 ms off the core's cold start**, once per login and once per live-restart. The view's own cold open is
  ~1,070 ms, so that start-up gain is real but small, and never on the path of opening a room.
- **Corrected the same day: the CLI is not a per-use cost.** Super+` runs `zaetherion key down|up`, which already
  takes a fast path before the CLI's imports (`key_edge`, COLDSTART.md): ~27 ms per edge, 15 runs, of which bare
  `python3` is 12 ms. The ~160 ms first written here was `./zaetherion --help`, the full path, which no key or
  desktop action runs. A C++ client would save ~15 ms per edge.

| Stage | Expected gain on its own | Worth it? |
|---|---|---|
| 2a view supervision | none live; it is needed for stage 4's gain | yes, if the port goes on to stage 4 |
| 2b DMS supervision | none live; same | yes, same |
| 3a sound | none live; same | yes, same |
| 3b bus and launcher | none live; native QtDBus later also retires the resident `busctl monitor` (1.2 MiB PSS live) | yes, same |
| 3c pictures | none live; the core part is needed for stage 4. Typeset needs QtGui and pixel parity with PIL; it runs on demand, so it gains no memory or start-up | the core part yes; **typeset no** (stays Python under Z239) |
| 4 sky and Overdrive | the whole gain: ~13–15 MiB and ~120 ms cold start, once stage 6 switches over | **yes: the gain is here** |
| 5 CLI and helpers | CLI: ~15 ms per key edge (corrected; the key path is already fast). Lyrics tool, recording helper, GPU sample, `fart_next`, `dms_quiet`: run on demand or once per login, no resident memory | **no** (the CLI's "yes" rested on the wrong figure) |
| 6 default + fallback week | turns stage 4's gain on | yes |

**Recommendation for the owner (Claude A, not a decision):** the numbers say go to **stage 4 and switch over at
stage 6, plus stage 5's CLI** (the CLI part rested on the wrong figure above), and stop there. Leave typeset (3c), the lyrics tool, the recording helper, the GPU
sample, `fart_next` and `dms_quiet` (5) in Python: they never stay resident, so porting them gains no memory or
start-up time. If ~14 MiB and ~120 ms per login aren't worth stages 2a–4 to you, the other honest stopping point
is **now, after 1b**: the gain up to stage 4 only arrives at the end, so stopping halfway buys nothing.

**Owed so far under Z239:** `FART_FRONTEND=dms` (Z240): no satellite spawns of the view (`Core._satellite_spawn`), at
stage 2a with view supervision. Pinned, with Z233's `via`, as stage 2a parity scenarios that Python passes and
fartd-cpp is expected to fail until 2a raises `CPP_DONE` (docs/PARITY_HARNESS.md, "Pinned ahead of the port").

## Feasible: what was checked (22 November)
- Toolchain on the machine: g++ 16, CMake 4, Ninja, Qt 6.12 with Core, Network, DBus and Sql (the Qt
  Quickshell runs on). No new install needed.
- The Python core uses the standard library only (asyncio, json, socket, subprocess, pathlib, re, datetime,
  struct, fcntl). Each has a QtCore equivalent: QLocalServer/QLocalSocket, QJsonDocument, QProcess, QTimer,
  QSocketNotifier (PSI), QFileSystemWatcher, QtDBus (notifications), QStandardPaths.
- The view talks to the core in JSON lines over a Unix socket (core/protocol.py, PROTOCOL 1). A C++ core that
  speaks the same lines needs **no QML change**.
- Not a speed project: `fartd` is ~20 MiB PSS of ~620 and mostly asleep. The aim is one language family.
  Each stage must still meet BUDGETS.md and is measured against the Python core.

## How: side by side, one stage at a time
`core-cpp/` (CMake, Qt6 Core/Network/DBus, C++20) builds `fartd-cpp`. `FART_CORE=cpp` makes the session start
it instead of `core/fartd.py`; the Python core stays the default until the last stage.

**Parity harness first** (built 23 Nov: docs/PARITY_HARNESS.md; what fartd-cpp must offer it, e.g. the
fixture log and `FART_FIXTURE_EPOCH`, is listed there). Of 147 test files, 8 drive the core over its socket; 43 import Python modules
directly. Stage 0 turns the core's behaviour into socket-level checks (requests in, replies and topic events
out, state files written), run against **both** cores. A stage merges only when both cores pass it.

| Stage | What moves | Done when |
|---|---|---|
| 0 | `core-cpp/` skeleton, build, protocol server; **the JSON writer** (below); parity harness and socket-level checks for every topic; `session-start` and `live-restart` know both cores (they match `core/fartd.py` by path today) | both cores answer `hello`; harness green on Python; JSON writer equal to Python's on a corpus |
| 1 | foundations and plain state: protocol, store, errors, command parsing and verbs (base, lines, modes, timers, tasks, clips, island), topics, clock, timers, tasks, sessions, clips, island | parity green; state files byte-compatible |
| 1b | plain state added after stage 1 merged: widgets (desktop widget layout, 24 Nov); **carry Z234 (25 Nov):** the face's ink accepts `auto` and defaults to it, `widgets.json` is version 2, and a version 1 file's `"original"` ink becomes `"auto"` (copper and tide stay) (core/widgets.py; test_core_widgets) | parity green; widgets.json byte-compatible. **Done 26 Nov** (`src/widgets.*`): 4 scenarios, 60 observations equal; memory in docs/measurements/cpp-core-stage1b.txt |
| 2a | view supervision: view.py, guards (spawn, reap, restart, PSI), hostcalls, ignite; **carry Z233 (25 Nov):** `view.command` takes `via` (only `"key"`, else bad-args) and room verbs run from the view (`source == "view"`) send `via: "key"` (core/view.py, core/command.py `Context.room`; tests in test_core_view / test_core_command) | parity + nested restart checks (the restart race and host-call deadlock fixes keep their tests) |
| 2b | DMS supervision: supervisor.py, dms_bar (writes the owner's DMS settings: byte-equal), the login `fits` check | parity + `supervisor_check.py`; bar off/on round-trip leaves DMS's file byte-equal |
| 3a | sound: host profiles, sfx, equalizer, eq_chain | parity; no live actuation in tests |
| 3b | the bus and the launcher: notifications, notification_mirror, track (both read `busctl monitor`: keep busctl for parity, native QtDBus later), launcher, matching, inline | parity; `launcher_keycheck.py`; matching ranks equal on a corpus |
| 3c | pictures: capture (Z221/Z222), wallpaper, palette, palette_catalog, presets, typeset; adapters/common's helpers | parity; capture nested check |
| 4 | the sky and Overdrive: sky, skywatch, weather, journey, genealogy, telemetry, orrery, quiet, buses, overdrive, exhibit, discovery | parity; sky figures and exhibit scores equal to the Python core's |
| 5 | `zaetherion` CLI (small C++ client), lyrics tool, recording helper, GPU sample, `fart_next` (update), `dms_quiet` (run at every login), typeset generator (tools/typeset, PIL today) | CLI verbs equal; lyrics cache format unchanged (Z220); typeset plates pixel-equal or owner-approved |
| 6 | `fartd-cpp` becomes the default; the Python core stays one week as the fallback, then goes | a week live without falling back |

## Claude B's review (23 November): what changed above and why
- **Unplaced modules now have a stage.** The first table left out about twenty: app (the glue, grows each stage),
  store, errors, the verbs package (818 lines), buses, clips, dms_bar, host, hostcalls, ignite, island, matching,
  notification_mirror, orrery, palette, palette_catalog, presets, quiet, track, typeset. `inline` moves to 3b beside
  the launcher it serves.
- **Stages 2 and 3 split.** 2 had the two riskiest jobs (keeping the view alive, keeping DMS alive) in one merge;
  3 was ~2,600 lines across audio, DBus and images. Smaller merges, same order.
- **Scope gaps (desktop-run, not in the first list):** `tools/dms_quiet.py` (session-start runs `fits` at every
  login), `tools/fart_next.py` (FART's update command opens it), `adapters/common/*.py` (imported by the core),
  `tools/typeset` (the Typeset button and `wall typeset`). One-off Serpantinum cutover tools (`clock_hook.py`,
  `tools/cutover.py`) stay Python as developer tools.
- **Typeset needs QtGui** (images, fonts, drawing; PIL today). QtGui is already installed (Quickshell runs on it),
  so no new install, but it breaks "Core/Network/DBus only". Proposal: a separate `zaetherion-typeset` binary links
  QtGui; `fartd-cpp` stays Core/Network/DBus.
- **The JSON writer is stage 0 work.** QJsonDocument can't give byte-compatible files: it sorts keys (Python keeps
  insertion order), writes `1.0` as `1`, escapes differently (store.py writes ASCII escapes; protocol.py and
  dms_bar.py don't), and has no `indent=2` in Python's shape. Exhibit's score is seeded from a SHA-256 of Python's
  `sort_keys` JSON, so its digits must match Python's `repr` exactly. Plan: a small ordered JSON value with int and
  float kept apart, Python's float repr (shortest round-trip digits, Python's exponent rules) and Python's `round`
  semantics, checked against a corpus Python writes.
- **Other parity traps to test on purpose:** local time and DST (datetime vs QDateTime; run parity under a fixed
  TZ and across a DST change), regexes (Python `re` vs PCRE2 in inline, matching, command parsing), subprocess
  exit and kill timing (asyncio vs QProcess) in guards and the supervisor.
- **No partial core runs live.** Until stage 4 is done the C++ core lacks topics, so from stage 2a on, each stage
  also runs the real view against it in a nested Hyprland. The owner's first live trial (`FART_CORE=cpp`, opt-in)
  is after stage 4, well before stage 6's week.

## Rules
- Same socket protocol, same topic snapshots, same state and cache files. The view never knows which core runs.
- No new runtime dependency beyond Qt 6 Core/Network/DBus (AGENTS.md: a dependency needs a concrete benefit).
- Each stage: full suite, parity on both cores, RSS/PSS/private dirty measured, a code review, then merged.
- **Who:** Claude B leads the port (core, CLI and adapters are Claude B's); Claude A wrote the parity harness.
  Since 24 November (owner: Claude A moves to another project) Claude B also measures and merges, so each stage
  gets a separate code-review pass before it merges. Astra and the owner see no change.
- **Started** 23 November (owner: "you carry on"); the focus-tracker decision (Z225) and Astra's review of the
  22 November builds are both done (24 November).
