"""The study log (STUDENT_PLAN S4, Z243): each finished focus phase of the pomodoro, with its subject.

One JSON line per phase in `study-log.jsonl` (the state dir), and one line in that day's daily note in the vault
(`Daily/YYYY-MM-DD.md`, "- 25 min Physics · rotational dynamics"), so Obsidian sees the history too.

**Needs (Z242):** the vault folder for the daily note; the core is given it by fartd only (`FART_VAULT`, default
~/Notes), so a core built in a test never writes to the owner's notes. A vault that doesn't exist gets no note (it is
never created here); the log is still written. Hooked onto core/timers.py's phase ends by core/app.py.
"""
from __future__ import annotations

from datetime import datetime
import json
import logging
import os
from pathlib import Path

log = logging.getLogger("fart.study")

# The owner's subjects (27 Nov 2026): Olympiad and JEE maths are kept apart ("completely different levels").
SUBJECTS = ("Physics", "Olympiad Maths", "JEE Maths", "Chemistry", "Astrophysics")
MAX_TOPIC = 80
LOG_NAME = "study-log.jsonl"
DAILY = "Daily"


def subject_arg(value) -> str | None:
    """A subject from the list (any case), or None; anything else is refused."""
    if value is None:
        return None
    if isinstance(value, str):
        for subject in SUBJECTS:
            if subject.lower() == value.strip().lower():
                return subject
    raise ValueError(f"subject must be one of {', '.join(SUBJECTS)}")


def topic_arg(value) -> str | None:
    if value is None:
        return None
    if not isinstance(value, str) or len(value) > MAX_TOPIC or any(ord(ch) < 32 or ord(ch) == 127 for ch in value):
        raise ValueError(f"topic must be text of at most {MAX_TOPIC} characters on one line")
    return value.strip() or None


def minutes(seconds: float) -> str:
    whole = round(seconds / 60)
    return f"{whole} min" if whole >= 1 else f"{round(seconds)} s"


class StudyLog:
    def __init__(self, state_dir: Path, vault: Path | None = None):
        self.path = state_dir / LOG_NAME
        self.vault = vault

    def focus_ended(self, end_ms: int, seconds: float, subject: str | None, topic: str | None):
        """One finished focus phase (its length, not counting pauses): a log line, then the daily note's line."""
        day = datetime.fromtimestamp(end_ms / 1000).astimezone().strftime("%Y-%m-%d")
        entry = {"day": day, "end": end_ms, "seconds": round(seconds, 3), "subject": subject, "topic": topic}
        try:
            with self.path.open("a", encoding="utf-8") as f:
                f.write(json.dumps(entry, ensure_ascii=False) + "\n")
        except OSError:
            log.exception("could not write %s", LOG_NAME)
        self._note(day, seconds, subject, topic)

    def _note(self, day: str, seconds: float, subject: str | None, topic: str | None):
        if self.vault is None or not self.vault.is_dir():
            return
        line = f"- {minutes(seconds)} {subject or 'focus'}" + (f" · {topic}" if topic else "") + "\n"
        note = self.vault / DAILY / f"{day}.md"
        try:
            note.parent.mkdir(exist_ok=True)
            # A note that doesn't end on a newline gets one, so the line never joins the owner's last line.
            ends_open = note.exists() and note.stat().st_size > 0 and not note.read_bytes().endswith(b"\n")
            fd = os.open(note, os.O_WRONLY | os.O_APPEND | os.O_CREAT, 0o644)
            with os.fdopen(fd, "a", encoding="utf-8") as f:
                f.write(("\n" if ends_open else "") + line)
        except OSError:
            log.exception("could not add to the daily note")

    def entries(self) -> list[dict]:
        """Every line that parses (a damaged line is skipped, never fatal)."""
        try:
            text = self.path.read_text(encoding="utf-8")
        except OSError:
            return []
        out = []
        for line in text.splitlines():
            try:
                value = json.loads(line)
            except ValueError:
                continue
            if isinstance(value, dict):
                out.append(value)
        return out
