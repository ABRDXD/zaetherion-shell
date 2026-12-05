# S6 · Study mode: the behaviour (Claude B, 3 December 2026)

STUDENT_PLAN S6: a mode beside Silent and Overdrive, with notices held (except alarms), the island showing the subject
and the focus timer, the launcher putting notes, formulas and problems first, and the owner's study look. The owner
wants it (27 Nov, question 4). Z243 still freezes **its look**. This page covers only what it does. Reviewed by three
egm reviewers (accuracy, design, scope) before it was built.

## Study mode is the `study` session

Sessions (M11, `core/sessions.py`) already do most of it. `study` is a preset, 2 h by default. While it runs:
- Do Not Disturb is on, and is put back at the end only if the session turned it on.
- Overdrive is held in Silent.
- The player starts if it's paused (only while the view is up).
- The launcher blocks the apps a session blocks (`launcher.py`, `session_active`).

A separate mode would copy every one of those rules, so Study mode is the running `study` session.

**Alarms (fixed, 13935aa, on `s0-seed`).** A session turns on Do Not Disturb, and the sound gate silenced every cue
under it. So a pomodoro's phase end, which is marked to sound during a session, was never heard in one. Now a
session's own cues (`pomodoro.phase`, `session.end`, `notify.critical`) sound through the Do Not Disturb it turned on.
A countdown (`timer.done`) is still quiet during any session (M11's rule, tested). That's the owner's call, see below.

## Built: the study look (`b-s6-study`)

- `sessions.LOOKS = {"study": "Study"}`. When a `study` session starts and a saved look is named **exactly** "Study"
  (no partial match, so "Physics study" doesn't count), the core records the look in place now (the wallpaper as its
  source picture, not a typeset plate's tinted copy) and what Study sets. The record is saved on disk with the
  session. Then Study is applied.
- When the session ends, on its own, by `session end`, or after a restart, each part comes back **only if it's still
  what Study put there**. A palette or wallpaper you changed by hand mid-session stays. A part Study left empty is never
  touched.
- After a restart the core doesn't know the host's wallpaper and theme until the view reports them. So it waits up
  to a minute for the host, then compares and puts parts back. It logs anything it couldn't put back. (The restart
  test found the first version treating the unknown wallpaper as "changed by hand".)
- A look never stops a session starting or ending (both hooks catch and log).
- With no look named Study, nothing changes. You make it like any other look: Wallpaper settings → save look, named Study.

## Dropped or later

- **A subject on the session:** dropped. A pomodoro already takes a subject and its timers snapshot carries it, so
  the island can show it from there.
- **The launcher's order** (notes, formulas, problems first while studying): waits for S1's launcher search (parked).
- **The island's study face and a Settings › Study row:** Astra's (frozen looks).

## For the owner

- **Should a countdown you set still ring during a study session?** Today it's silent in every session (M11).
