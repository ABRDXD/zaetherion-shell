# Student plan: a daily driver engineered for a student · from 26 November 2026

**The owner, 26 Nov:** "since i am a student, i need notepad, obsidian integration, i use LaTeX, i will also be
preparing for JEE later in like 1 year, and i want to equip my whole ZAETHERION into the most engineered for
students UI while also being a daily driver." They study for olympiads now, JEE in about a year, and
computational astrophysics. They picked all four parts of a student kit (notes + Obsidian, a study log, a formula
and constants sheet, a problem tracker).

**Status: behind-the-scenes parts started 27 Nov (Z243, the freeze half-lifted); the looks wait for P1–P4.**
The queue is in HANDOFF (27 Nov, Claude A → Claude B). Before that: it waited for the polish freeze (Z232). The owner asked for it to be
written down, not built yet. Decision Z238 records the direction. Z239 (same day) allows Python where it speeds
development. The C++ port stopped at stage 1b (Z241), so the core parts below are plain Python, owed to no one.

## What "engineered for a student" means here

These rules decide every choice below:
1. **Capture in under a second, from anywhere.** A thought, a formula or a problem goes in with one key, without
   opening a room, and lands where it belongs.
2. **Maths is first-class.** LaTeX renders wherever text does: notes, the launcher, formula cards, the island.
3. **The owner's files stay the owner's.** Notes, formulas and problems are plain Markdown in an Obsidian vault,
   readable without ZÆTHERION and syncable or `git`-able. Our own state (the study log) is plain text too.
4. **Offline and fast.** No accounts, no network, nothing slower than the island.
5. **A daily driver first.** Study tools never get in the way of ordinary use. They live in their rooms and in a
   **Study mode** (below), not across every surface.
6. **The definition of done (POLISH_PLAN) applies.** Shared parts and roles, catalogued in both forms on both
   palettes, every state change moving. Nothing here gets its own set of parts.

## What there is to build on

| Need | Already here |
|---|---|
| Rendering LaTeX | **MicroTeX** is installed (`illogical-impulse-microtex-git`). `/opt/MicroTeX/LaTeX -headless -input=… -output=x.svg -textsize=… -foreground=#AARRGGBB -background=… -padding=… -maxwidth=…`, **run from `/opt/MicroTeX`** (it finds its fonts there; from elsewhere it writes nothing). Measured 26 Nov: Gauss's law + Stefan–Boltzmann + a Planck integral in **35 ms**, real TeX fonts, palette colours. It's an outside tool like `grim`, so the C++ core's "Qt only" rule (CPP_CORE) holds. It covers maths mode, not whole documents (no TikZ, no packages). |
| A notepad | DMS's notepad again since Z237. HANDOFF (26 Nov, `3b3da37`) lists what the owner wants in **our own**: Markdown styled while typing, LaTeX that renders (`\(…\)`, `\[…\]`, `$…$`, `$$…$$`), auto-closing pairs, word completion, Ctrl+B/I, lists that continue. |
| Sums, units | The launcher's inline calc and units (`core/inline.py`, Z27/Z28): `ast`-parsed sums and conversions in eight dimensions. |
| Focus time | Timers' pomodoro (`core/timers.py`, both cores since stage 1), the Focus room, the island's session face, quiet notices. |
| Lists with due dates | Tasks (`core/tasks.py`, both cores since stage 1) and its room. |
| Keys from anywhere | `zaetherion:` global shortcuts (Z208) → core verbs. |
| A terminal, editors | kitty, nvim; `xdg-terminal-exec` since Z237. |

Not installed: Obsidian, a TeX distribution (no `pdflatex` or `tectonic`), `pandoc`, a PDF reader.

## The parts, in the order to build them

### S1 · The vault and the notepad (the biggest daily win)
- **Vault:** one folder setting (Settings › Study), defaulting to `~/Notes`. Any folder of `.md` files works.
  Obsidian finds it as a vault when installed, and `obsidian://open?vault=…&file=…` opens a note in it.
- **Our notepad** (HANDOFF `3b3da37`'s list is the spec): live Markdown; LaTeX through `TeXImage` (S2); the source
  shows while the caret is inside a formula; auto-pairs; completion from the vault's words; Ctrl+B/I; lists
  continue. Obsidian-compatible on disk: `[[wiki links]]` kept, front matter kept, `$…$` / `$$…$$` written as typed.
- **Quick capture:** a key opens a one-line capture over anything. Enter appends to today's daily note
  (`Daily/2026-11-26.md`, Obsidian's default); Shift+Enter opens the full note.
- **Search:** the launcher's `/term` searches note names and text (`rg`, run on demand), and opens the note.
- **Where:** the view (QML + `FileView`, like ATGCL's preference). The vault is files, so the core needn't hold it.
  The only core change is the capture key's verb (both cores).

### S2 · LaTeX everywhere (`TeXImage`, one shared part)
- `view/ui/TeXImage.qml`: source + size + colour in, a rendered SVG out. Cached by hash in
  `$XDG_CACHE_HOME/zaetherion/tex/`. Renders through MicroTeX in a `Process`, one at a time and off the main thread.
  It takes the palette's ink, so it follows ATGCL and both forms.
- If it fails or MicroTeX is missing, it shows the source in the mono face and never breaks the line around it.
- It's used by the notepad, formula cards, launcher rows (`=\int_0^1 x^2 dx`, rendered under the value) and the
  island (one formula pinned while studying).
- Catalogued with rough days: an enormous formula, an invalid one, one in Devanagari text, an empty one.

### S3 · Constants and formulas (cheap, used every day)
- **Constants in the launcher's calc:** `c`, `G`, `h`, `hbar`, `kB`, `NA`, `e`, `me`, `mp`, `eps0`, `mu0`, `sigma`
  (Stefan–Boltzmann), `R`, `g`, plus astronomy's `Msun`, `Rsun`, `Lsun`, `AU`, `pc`, `ly`, `yr`. CODATA 2018 exact
  values where exact. `G*Msun/AU^2` just works. A row shows the constant's name, value and unit.
- **Units:** add `pc`, `AU`, `ly`, `eV`/`keV`/`MeV`, `erg`, `Å`, `Jy`, `solar mass`, `solar luminosity` to the
  tables, so `1 pc to ly` and `5 MeV to J` work.
- **Formula cards:** notes in the vault's `Formulas/` folder (one formula each, a title, tags such as
  `#mechanics`). The launcher finds them by title or tag, shows them rendered (S2), and copies either the LaTeX or
  the rendered picture.
- **Core:** constants and units are in `inline.py`.

### S4 · Study log
- The Focus timer gets a **subject** (owner's list; default Physics, Maths, Chemistry, Astrophysics), chosen on
  start, shown on the island during the session.
- Each finished focus phase appends one line to `study-log.jsonl` (state dir) and a line to that day's daily note
  ("- 25 min Physics · rotational dynamics"), so Obsidian sees the history too.
- The Focus room shows this week per subject, the streak, and the subject you're behind on.
- **Core:** timers (both cores, stage 1 done): a `subject` on the pomodoro, the log written on phase end. Parity
  test included.

### S5 · Problem tracker
- A problem is a line in the vault's `Problems/` note per topic, or a note of its own: source ("INPhO 2024 Q3"),
  topic, status (solved / stuck / revisit) and the next review date in front matter.
- Revisits on a fixed ladder (1, 3, 7, 21, 60 days; "stuck" resets it). Due problems show in the Tasks room and,
  once a day, on the island.
- Quick capture (S1) takes `p INPhO 2024 Q3 #rotation stuck`.
- **Core:** reminders reuse tasks' due dates (both cores). The vault stays the record.

### S6 · Study mode (the daily-driver guard)
A mode beside Silent and Overdrive: notices held (except alarms), the island shows the subject and the focus
timer, the launcher puts notes, formulas and problems first, and the wallpaper and palette can switch to the
owner's study look. Off, ZÆTHERION is the ordinary desktop. Owner's pick whether this is wanted.

### Later: the JEE year and computational astrophysics (each is the owner's call)
- **JEE:** the exam date on Home (a countdown in days); a mock-test timer (3 h, sections, no notices); a syllabus
  map (chapters per subject, coloured by study time and problems solved, fed by S4 and S5).
- **Astrophysics:** a launcher verb for a Python/Jupyter session in a project folder; arXiv `astro-ph` new
  listings in the Inbox (network: opt-in); a units-aware calc already comes from S3.
- **PDFs:** a reader for papers and question banks (`zathura` or `sioyek`; an install, so the owner's OK).
- **Whole documents in LaTeX:** `tectonic` (one binary, an install) behind a "compile" verb, if notes outgrow maths mode.

## Who does what
- **Claude B:** the vault, `TeXImage`'s behaviour, parsing, the core verbs, tests and their
  socket-level scenarios.
- **Astra:** the looks: the notepad surface (a room or a panel), formula cards, the study week, Study mode's look.
  Mocks go to the owner first.
- **Owner:** picks; the vault's folder and the subject list; whether to install Obsidian, a PDF reader, tectonic.

## Questions for the owner (before S1 starts)
1. Is the vault `~/Notes`, or another folder? Will you install Obsidian?
2. Should our notepad open `.md` files instead of DMS's notepad once it's ready (Z237 hands them to DMS today)?
3. Your subject list for the study log.
4. Is Study mode (S6) wanted, or should the tools just live in their rooms?
5. Which comes first after the freeze: this plan, the frontend switch, or the C++ port's next stage?
6. Z239 lets new work start in Python. Does the C++ port still carry on to the end (stage 6), or only as far as
   it pays (memory, start-up time)?

## Owner's answers (27 November 2026, to Claude A)
1. **Vault:** `~/Notes`, the existing folder (its one subfolder of exam notes joins the vault). Obsidian is
   already installed (`/usr/bin/obsidian`), so `obsidian://` links can open notes now.
2. **`.md` files open in our notepad** once it's ready (replacing Z237's hand-off to DMS's notepad then).
3. **Subjects:** Physics, Olympiad Maths, JEE Maths, Chemistry, Astrophysics. Olympiad and JEE maths are kept
   apart ("those two are on completely different levels").
4. **Study mode (S6): wanted.**
5. **After the freeze, the C++ port comes first**, then this plan. (27 Nov: the port stopped, Z241, so this plan comes first.)
6. **The port goes only as far as it pays** (memory, start-up time), not necessarily to stage 6. See docs/CPP_CORE.md.
