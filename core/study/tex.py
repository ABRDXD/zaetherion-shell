"""TeXImage's renderer (STUDENT_PLAN S2, Z243): LaTeX source → an SVG, through MicroTeX, one at a time, cached.

`tex.render {source, size, color}` answers one of:
    {"state": "ready", "path", "width", "height"}  the SVG, drawn in `color` (the view's ink, #AARRGGBB or #RRGGBB)
    {"state": "empty"}                              nothing to draw
    {"state": "failed", "reason"}                   too-long, too-large, invalid, crashed, timed-out
    {"state": "unavailable"}                        no MicroTeX here
The view (view/ui/TeXImage.qml) shows the source in the mono face for anything but "ready", so a line never breaks.

**Needs (Z242):** MicroTeX's `LaTeX` in /opt/MicroTeX (`FART_MICROTEX` names another folder). It must run from that
folder (it reads ./res; elsewhere it crashes). Without it every render is "unavailable".

Renders are cached by a hash of the source, size and colour in `$XDG_CACHE_HOME/zaetherion/tex/`, and a failure is
remembered for the core's life, so a formula redrawn every frame runs MicroTeX once. MicroTeX exits 0 on a parse
error and writes an SVG with nothing drawn in it: that is "invalid". The cache holds the newest MAX_CACHED renders.
"""
from __future__ import annotations

import asyncio
import os
import re
from collections import OrderedDict
from pathlib import Path

from core.errors import OpError

DEFAULT_MICROTEX = Path("/opt/MicroTeX")
VERSION = "1"  # part of the hash: bump it when the arguments change, so old renders are left behind
MAX_SOURCE = 2000  # characters; past it the source shows as text
MAX_SVG = 1 << 20  # bytes; a formula drawn wider than any screen (thousands of glyphs) shows as text
TIMEOUT = 5.0  # seconds; MicroTeX takes ~30 ms for a line, ~160 ms for 400 terms
MAX_CACHED = 2000  # renders kept on disk (a line is ~15 kB)
MAX_FAILED = 256  # failures remembered
SIZES = (6, 200)  # text size in points
COLOUR = re.compile(r"#(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})")
SIZE_ATTRS = re.compile(rb'<svg\b[^>]*?\swidth="([\d.]+)"[^>]*?\sheight="([\d.]+)"')
DRAWN = re.compile(rb"<(?:path|use|rect|line|polyline|polygon|text)\b")


def cache_dir() -> Path:
    return Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "zaetherion" / "tex"


def microtex_dir() -> Path:
    return Path(os.environ.get("FART_MICROTEX") or DEFAULT_MICROTEX)


class TeX:
    def __init__(self, cache: Path | None = None, microtex: Path | None = None, timeout: float = TIMEOUT):
        self.cache = cache or cache_dir()
        self.microtex = microtex or microtex_dir()
        self.timeout = timeout
        self._turn = asyncio.Lock()  # one MicroTeX at a time
        self._failed: OrderedDict[str, str] = OrderedDict()

    @property
    def binary(self) -> Path:
        return self.microtex / "LaTeX"

    def available(self) -> bool:
        return self.binary.is_file() and os.access(self.binary, os.X_OK)

    @staticmethod
    def key(source: str, size: float, color: str) -> str:
        import hashlib  # on the first render: it loads OpenSSL, which the core needn't hold at rest (BUDGETS.md)
        return hashlib.sha256(f"{VERSION}\0{size:g}\0{color.lower()}\0{source}".encode()).hexdigest()[:32]

    async def render(self, source, size=20, color="#ff000000") -> dict:
        if not isinstance(source, str):
            raise OpError("bad-args", "source must be a string")
        if isinstance(size, bool) or not isinstance(size, (int, float)) or not SIZES[0] <= size <= SIZES[1]:
            raise OpError("bad-args", f"size must be {SIZES[0]}–{SIZES[1]} points")
        if not isinstance(color, str) or not COLOUR.fullmatch(color):
            raise OpError("bad-args", "color must be #RRGGBB or #AARRGGBB")
        if not source.strip():
            return {"state": "empty"}
        if len(source) > MAX_SOURCE:
            return {"state": "failed", "reason": "too-long"}
        if not self.available():
            return {"state": "unavailable"}
        key = self.key(source, size, color)
        if key in self._failed:
            return {"state": "failed", "reason": self._failed[key]}
        path = self.cache / f"{key}.svg"
        if ready := self._ready(path):
            return ready
        async with self._turn:
            if ready := self._ready(path):  # rendered while this one waited its turn
                return ready
            reason = await self._run(source, size, color, path)
        if reason:
            self._failed[key] = reason
            while len(self._failed) > MAX_FAILED:
                self._failed.popitem(last=False)
            return {"state": "failed", "reason": reason}
        self._prune()
        return self._ready(path) or {"state": "failed", "reason": "invalid"}

    @staticmethod
    def _ready(path: Path) -> dict | None:
        try:
            head = path.read_bytes()[:400]
        except OSError:
            return None
        match = SIZE_ATTRS.search(head)
        if not match:
            return None
        return {"state": "ready", "path": str(path), "width": float(match[1]), "height": float(match[2])}

    async def _run(self, source: str, size: float, color: str, path: Path) -> str | None:
        """Renders into `path`; None when it worked, else why not."""
        self.cache.mkdir(parents=True, exist_ok=True, mode=0o700)
        temp = path.with_suffix(".part.svg")
        argv = [str(self.binary), "-headless", f"-input={source}", f"-output={temp}", f"-textsize={size:g}",
                f"-foreground={color}", "-padding=0"]
        try:
            # MicroTeX prints its whole font table on every run: never read it.
            process = await asyncio.create_subprocess_exec(*argv, cwd=self.microtex, stdin=asyncio.subprocess.DEVNULL,
                                                           stdout=asyncio.subprocess.DEVNULL, stderr=asyncio.subprocess.DEVNULL)
        except OSError:
            return "crashed"
        try:
            code = await asyncio.wait_for(process.wait(), self.timeout)
        except asyncio.TimeoutError:
            process.kill()
            await process.wait()
            temp.unlink(missing_ok=True)
            return "timed-out"
        try:
            if code != 0:
                return "crashed"
            try:
                if temp.stat().st_size > MAX_SVG:
                    return "too-large"
                svg = temp.read_bytes()
            except OSError:
                return "crashed"
            if not SIZE_ATTRS.search(svg[:400]) or not DRAWN.search(svg):
                return "invalid"
            os.replace(temp, path)
            return None
        finally:
            temp.unlink(missing_ok=True)

    def _prune(self):
        try:
            renders = sorted(self.cache.glob("*.svg"), key=lambda p: p.stat().st_mtime)
        except OSError:
            return
        for old in renders[:max(0, len(renders) - MAX_CACHED)]:
            old.unlink(missing_ok=True)
