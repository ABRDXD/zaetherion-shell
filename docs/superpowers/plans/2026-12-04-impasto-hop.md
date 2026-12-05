# Impasto hop: one key and two words Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Hop between ZÆTHERION and Impasto with no friction: Super+Ctrl+Shift+I, `impasto` alone, `zaetherion` alone.

**Architecture:** Everything goes through the existing `tools/frontend <name>` (Z240/Z249); nothing new decides how to switch.
The key is two Hyprland binds in the live Lua (one per branch of the frontend choice). The words are a one-line guard in the
repo's `zaetherion` wrapper and a fish function, kept in the repo and linked into `~/.config/fish/functions`.

**Tech Stack:** Hyprland 0.57 Lua config, POSIX sh, fish, Python unittest.

**Spec:** the design agreed in chat with the owner, 4 Dec 2026 (recorded as DECISIONS Z252 in Task 3).

## Global Constraints
- Super+Ctrl+Shift+Z keeps its jobs (ZÆTHERION⇄DMS; Impasto→ZÆTHERION).
- Impasto's own files (`~/.config/quickshell`, `~/.local/bin/impasto`) are not edited.
- Back up every live config before editing; check with `luac -p`, a stand-in `hl` run, `hyprctl configerrors`.
- Commits as ABRSDXD, no Co-Authored-By line. Not pushed.

## Review Focus
- `impasto timer start 25m` (any words) must still reach Impasto's own tool, arguments intact. Pinned in Task 2.
- `zaetherion status` (any words) must still reach the CLI. Pinned in Task 2.
- Typing the shell already running must not restart anything (`tools/frontend` answers "already"). Covered by test_frontend.
- On DMS the I key must go to Impasto (the else branch loads ours). Pinned in Task 1's stub run.
- On Impasto, Impasto's own binds must not already use Super+Ctrl+Shift+I. Checked by grep in Task 1.

---

### Task 1: The key
**Files:** Modify live `~/.config/hypr/zaetherion.lua` (Impasto branch: I → `tools/frontend zaetherion`) and
`~/.config/hypr/zaetherion/keybinds.lua` (beside the Z bind: I → `tools/frontend impasto`). Backups `.pre-z252-2026-12-04`.
- [ ] Bind; `luac -p` both; stand-in `hl` run per saved frontend (zaetherion, dms, impasto) lists exactly one
      `SUPER + CTRL + SHIFT + I` with the expected target; `hyprctl configerrors` prints nothing.

### Task 2: The words
**Files:** Modify `zaetherion` (repo root): no arguments → `exec tools/frontend zaetherion`. Create
`session/fish/functions/impasto.fish`: no arguments → `tools/frontend impasto`, else `command impasto $argv`. Link it into
`~/.config/fish/functions/`. Test: `tests/test_frontend_words.py`.
- [ ] Failing tests: with a stand-in `tools/frontend` that records its argv, bare `zaetherion` records `zaetherion`;
      `zaetherion status` doesn't touch the stand-in; fish `impasto` records `impasto`; `impasto timer start 25m` reaches a
      stand-in `impasto` with `timer start 25m`.
- [ ] Implement; tests pass; full suite passes.

### Task 3: Record and merge
- [ ] DECISIONS Z252, HANDOFF entry; commit; fast-forward `s0-seed` (main checkout clean for these paths).
