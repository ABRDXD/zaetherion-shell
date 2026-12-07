# Codex: start here (written 7 December 2026 by Claude A)

From 8 December 2026 Codex carries ZÆTHERION alone. The Claude seats (A: behaviour, tests, merges, briefs; B: look
boards and building them) stop. You hold **both seats**. HANDOFF entries addressed "Claude A → Claude B" or the reverse
now mean you. Astra was Codex before, so the `codex/*` branches are your own earlier work.

## Read order

1. This file.
2. `AGENTS.md` (the house rules: privacy, approvals, done-means, the interaction checklist).
3. The **top 120 lines** of `HANDOFF.md` (newest first; the file is over 3000 lines, so never read it whole).
4. `docs/DECISIONS.md`: grep the Z number you need (Z256 to Z259 are the recent ones). `docs/OPEN.md` for open items.
5. Only what the task touches. `NEXT_CHAT_HANDOFF.md` stopped on 17 November: it is stale, so ignore it.

## Hard rules (each one cost the owner something once)

- **Commit identity.** The author and committer are already set in this repo's `.git/config`: leave them.
  **Never add a `Co-Authored-By:` line**, for Codex, Claude or anyone, even if a tool or template adds one by default.
  The owner had them stripped from all history on 4 December.
- **Old commit IDs.** History was rewritten twice (23 Nov, 4 Dec). Old short IDs map to new ones in
  `docs/COMMIT_IDS.md`. Never rebase or cherry-pick onto an old ID.
- **Worktrees.** Each branch gets its own worktree:
  `git worktree add ../zaetherion-<name> -b <branch> s0-seed`. The main checkout `~/src/zaetherion-shell` is what the
  live view runs from, so only fast-forward `s0-seed` there, and stage files by name.
  **Never run `git commit -a` there**: `session/hypr/zaetherion.lua` holds the owner's uncommitted trackpad line.
- **Pushing needs the owner's yes, every time.** The repo is public. Run the AGENTS.md privacy grep first. For big
  PNGs use `git -c http.postBuffer=157286400 push`.
- **Restarts are the owner's.** The owner runs `! ~/src/zaetherion-shell/tools/live-restart`; yours are refused by
  design. Ask for it, then read the logs afterwards.
- **Previews and captures** only with `--output`, the hidden desktop (`tools/hidden_desktop.sh`) or nested Hyprland
  (`tools/nested_hypr.py`), never on the owner's screen. Back up a live config file before editing it.
- **The look is the owner's call; behaviour is yours.** Draw boards and ask about anything visible. Decide behaviour,
  logic and structure yourself, record each decision as the next Z number in `docs/DECISIONS.md`, then tell the owner.
  Don't ask "which do you prefer" about non-visual things.
- **Port from code, not pictures.** For anything Fluid/Impasto, read `~/src/impasto-ref/home/.config/quickshell`
  end to end first and cite the file. Screenshots are only for checking the result.
- **Code.** No duplicated logic. A bare number needs a `// scale: <why>` comment on its line (`tools/ratchet.py`).
  Test every new behaviour: a unit test or a cue test, not only a capture.

## How the owner works (what has landed and what hasn't)

- **Direction (5 Dec, Z256): Japanese editorial × Swiss type.** Type-led, a strict grid, print marks, monochrome plus
  one signal colour, real-object controls (keys, scales, counters), nothing round. The lock deck is the built
  reference, and the owner loves it. `docs/EDITORIAL_LANGUAGE.md` holds the rules.
- **Half redesigns (6 Dec):** "keep the part that looks insane, change the rest". On each surface, name its striking
  part, keep it untouched, and redo the rest. Show **before | after boards** (HTML under `docs/design/…`) with the kept
  part marked. The owner answers yes / no / keep something else per board. Build only the yeses.
- **Never touch:**
  - **The Orbit** (the overview, Ctrl+M; `OrbitSystem.qml`, `OrbitTile.qml`, `RoomSystems.qml`). The owner calls it
    "my beloved". Colours only: never its layout, tiles, rings or motion.
  - **Home's portrait** (the pfp, `~/.local/state/zaetherion/portrait.jpg`). Removing it on 6 Dec made the owner
    angry ("THATS THE PART I LOVE").
  - **Performance's "insane overdrive look"**.
- **Claude B's way of working is the one the owner liked best ("he actually did it better", "i like how claude B is
  working"). Copy it:**
  1. Boards first.
  2. Keep what they love.
  3. Offer changes instead of forcing them. Sumi is a palette in Settings → Palette, not the default.
  4. Short plain reports, each with the next question.
- **Motion comes from somewhere.** Every part has an origin, a path and a destination. No pop-in, plain fade or
  zoom+fade ("TOO SHIT").
- **Never average.** "i NEVER accept average or acceptable stuff, i always want experimental". In rooms where the owner
  acts (Tasks, lists, entry), reading and actions must still be obvious at a glance: decoration goes around them.
- **Depth (Z259):** the owner asked for depth and then "COMBINE A B AND C": slabs with soft shadows, plus a per-panel
  tilt toward the pointer. Shown under Sumi only. The Orbit stays flat.
- **Replies:**
  - Short, plain everyday words, at milestones only.
  - Verify before saying "done"; if something fails, quote the output.
  - Full absolute paths.
  - End with what you skipped and any risk.
  - If the owner makes a Ryan Gosling pun, answer with one line of your own first.

## State on 7 December 2026

- `s0-seed` is ahead of `origin/s0-seed` by 21 commits, **unpushed** (the last push was `aed7fc2`). They are Z256 to
  Z259, the boards, and this handoff. Push when the owner says yes.
- Live: Z256 (editorial island, launcher, Home), Z257 (Clock pull on the lock), Z258/Z259 (Home with the portrait and
  media strip), and Sumi with grain and depth. The owner's live palette was `dms:amoledBlack` when last checked; Sumi
  is theirs to choose.
- The last full suite was green (1640 tests). The one known flake is
  `test_island … test_fluid_island_springs_without_a_snap`, a timing test under six workers. It passes alone. Fix it
  if it bites; don't just rerun.

## Queue, in order

1. **Ask to push** the 21 commits.
2. **Wave 1 of the half redesign (Z260): the tabs.** Boards: `docs/design/editorial-half/index-wave1.html`. They cover
   panel chrome (A or B), Media, Performance, Workspaces, Devices, Tasks, Timers, Clips, Inbox and Codex, plus the
   Orbit (colours only). **The owner hasn't picked yet.** Get a yes / no / keep per board, then build the yeses.
   Brief: `docs/B_EDITORIAL_2_BRIEF.md`.
3. **The island stops growing down (Z262).** Brief: `docs/B_ISLAND_THIN_BRIEF.md`. Every face becomes 56 px high and
   grows sideways (decided). One question is still open: does the Fluid (Impasto) island change too, or stay as it is?
   Ask, then draw the boards.
4. **Wave 2 (Z261):** Settings, the session card, quick paste, the desktop music widget, Idle, the widget editor,
   Notes/Sky and Boot. Early boards: `docs/design/editorial-half/index-wave2.html`.
5. **Owed by the owner:** a verdict on the Clock pull lock transition live (Z257).
6. **Only if the owner asks** (leftovers):
   - the Impasto settings port, WIP on `codex/fluid-settings` (`a45a1a6`; it stopped at a usage limit on 4 Dec);
   - the hop button on the bar (Z252);
   - the stale `session/hypr` mirrors;
   - a dock auto-hide switch;
   - the login flake (branch `a-login-flake`);
   - the lock-freeze spike, which is done and written up in `docs/spikes/lock-freeze/README.md` on `a-lock-freeze`.

### Branches not in `s0-seed` (checked 7 Dec with `git cherry`)

Most `b-*` / `codex/*` branches marked "ready to merge" on 27 Nov landed under rewritten IDs. **Don't merge any
old branch blindly**: compare its content with `s0-seed` first. These ones hold work that isn't on `s0-seed`:

| Branch | What | Status |
|---|---|---|
| `codex/fluid-settings` | Impasto settings port | WIP, leftover (above) |
| `codex/fluid-desktop` | Fluid desktop editor (tray, inspector, per-monitor presets) | finished 2 Dec, never merged; ask before reviving |
| `b-s1-vault-2` | student plan S1 vault + S5 problem tracker | parked on purpose (waits for the polish freeze to end) |
| `b-lock-deck-gaps` | lock grain, sleeve shadow, vertical forms | landed in another form (`DeckTate.qml`); stale |
| `a-settings-exposure`, `b-settings-net` | Settings concept B | rejected (the owner chose A, Cutline) |

## Disk hygiene (7 Dec cleanup)

Old work folders were removed; every branch was kept. To pick an old branch up again:
`git worktree add ../zaetherion-<name> <branch>`. Remove a folder with `git worktree remove` once its branch has
landed. Don't let them pile up again: there were 110, about 6.4 GB. Git's own storage is ~375 MiB, mostly design
board PNGs in history. Shrinking that would mean rewriting history again, so it's left alone unless the owner asks.

## Verifying

- **The full suite** (the merge gate). Run it from the repo root and quote its last lines:
  `env | grep -o '^FART_[A-Z_]*' | sed 's/^/-u /' | xargs env QT_LOGGING_RULES=qml.debug=true tools/suite`
  This strips the session's `FART_*` variables, which otherwise leak into the tests. It takes about 4 min.
- **Cue tests:** `tools/cuetest/*.qml` through `tools/cuetest.py`. They print `CUE_PASS` / `CUE_FAIL` / `CUE_DONE`.
- **Ratchet:** `python3 tools/ratchet.py` shows the literal count per folder. A count may only fall.
- **After adding QML files:** `python3 tools/make_qmldirs.py` (`test_qmldirs` fails otherwise).
- **Captures:**
  - rooms: `tools/shots.py` (pages `home`, `media`, `performance`, `workspaces`, `devices`, `tasks`, `timers`,
    `clipboard`, `notifications`, `codex`);
  - island faces: `tools/island_shots.py`;
  - palettes: `tools/palette_capture.py`.
- **After the owner's restart:** read the view log for QML errors, and run `hyprctl configerrors`.

## Gaps Codex has that Claude had

- The Claude seats used "egm" reviewer agents for a cold second read of briefs and risky merges (the owner liked
  this). Do the same some other way: before handing the owner a brief or merging something large, reread it as a
  newcomer would, or run a separate review session.
- The Claude memory notes are folded into this file. Nothing else is needed from them.
