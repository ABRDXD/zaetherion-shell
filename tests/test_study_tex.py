"""TeXImage's renderer (STUDENT_PLAN S2, core/study/tex.py): one MicroTeX at a time, cached by hash, every failure
an answer the view can show as text. Against a fake MicroTeX (tests/fakemicrotex), and the rough days against the
real one when /opt/MicroTeX is installed."""
import asyncio
from pathlib import Path
import tempfile
import time
import unittest

from core.errors import OpError
from core.study import tex as texmod
from core.study.tex import TeX

FAKE = Path(__file__).resolve().parent / "fakemicrotex"
REAL = texmod.DEFAULT_MICROTEX


class FakeMicroTeX(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.dir = Path(temp.name)
        self.log = self.dir / "runs.log"
        import os
        self.env = {"FAKE_MICROTEX_LOG": str(self.log)}
        self._saved = {k: os.environ.get(k) for k in self.env}
        os.environ.update(self.env)
        self.addCleanup(self._restore)
        self.tex = TeX(cache=self.dir / "tex", microtex=FAKE, timeout=1.0)

    def _restore(self):
        import os
        for k, v in self._saved.items():
            if v is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = v

    def runs(self):
        return self.log.read_text().splitlines() if self.log.exists() else []

    async def test_renders_once_then_from_the_cache(self):
        first = await self.tex.render(r"\int_0^1 x^2\,dx", 20, "#ffe0e0e0")
        self.assertEqual(first["state"], "ready", first)
        self.assertTrue(Path(first["path"]).is_file())
        self.assertTrue(first["path"].startswith(str(self.dir / "tex")))
        self.assertGreater(first["width"], 0)
        self.assertIn('fill="#ffe0e0e0"', Path(first["path"]).read_text())  # the view's ink reached MicroTeX
        again = await TeX(cache=self.dir / "tex", microtex=FAKE).render(r"\int_0^1 x^2\,dx", 20, "#ffe0e0e0")
        self.assertEqual(again, first)  # a new core finds it on disk
        self.assertEqual(len(self.runs()), 1)
        other = await self.tex.render(r"\int_0^1 x^2\,dx", 20, "#ff101010")  # another ink is another render
        self.assertNotEqual(other["path"], first["path"])
        self.assertEqual(len(self.runs()), 2)

    async def test_one_at_a_time_and_the_same_formula_once(self):
        results = await asyncio.gather(*(self.tex.render(s, 20) for s in ["a", "b", "a", "c", "a"]))
        self.assertEqual([r["state"] for r in results], ["ready"] * 5)
        self.assertEqual(sorted(self.runs()), ["'a'", "'b'", "'c'"])

    async def test_failures_are_answers_and_remembered(self):
        for source, reason in [(r"\frac{", "invalid"), ("CRASH", "crashed"), ("HUGE", "too-large"),
                               ("x" * (texmod.MAX_SOURCE + 1), "too-long")]:
            self.assertEqual(await self.tex.render(source), {"state": "failed", "reason": reason}, source[:20])
        count = len(self.runs())
        self.assertEqual((await self.tex.render(r"\frac{"))["reason"], "invalid")
        self.assertEqual(len(self.runs()), count)  # not run again
        self.assertEqual(list((self.dir / "tex").glob("*")), [])  # nothing half-written left behind

    async def test_a_hung_render_times_out_and_the_next_one_runs(self):
        started = time.monotonic()
        self.assertEqual(await self.tex.render("SLOW"), {"state": "failed", "reason": "timed-out"})
        self.assertLess(time.monotonic() - started, 5)
        self.assertEqual((await self.tex.render("y"))["state"], "ready")

    async def test_empty_and_unavailable(self):
        for source in ["", "   ", "\n"]:
            self.assertEqual(await self.tex.render(source), {"state": "empty"})
        missing = TeX(cache=self.dir / "tex", microtex=self.dir / "nowhere")
        self.assertFalse(missing.available())
        self.assertEqual(await missing.render("x^2"), {"state": "unavailable"})
        self.assertFalse((self.dir / "tex").exists())  # nothing created until a render runs

    async def test_bad_arguments(self):
        for args in [(5,), ("x", 0), ("x", 500), ("x", True), ("x", "20"), ("x", 20, "red"), ("x", 20, "#12345"),
                     ("x", 20, None)]:
            with self.assertRaises(OpError, msg=args):
                await self.tex.render(*args)

    async def test_the_cache_keeps_the_newest(self):
        self.addCleanup(setattr, texmod, "MAX_CACHED", texmod.MAX_CACHED)
        texmod.MAX_CACHED = 3
        for n in range(5):
            await self.tex.render(f"x_{n}")
            time.sleep(0.01)
        self.assertEqual(len(list((self.dir / "tex").glob("*.svg"))), 3)

    def test_source_starting_with_a_dash_is_still_input(self):
        # One argv entry `-input=…`: a source can't become another option.
        self.assertEqual(asyncio.run(self.tex.render("-output=/etc/passwd"))["state"], "ready")
        self.assertFalse(Path("/etc/passwd").read_text().startswith("<?xml"))


@unittest.skipUnless((REAL / "LaTeX").is_file(), "MicroTeX is not installed in /opt/MicroTeX")
class RealMicroTeX(unittest.IsolatedAsyncioTestCase):
    """The rough days (STUDENT_PLAN S2) on the real renderer: huge, invalid, Devanagari, empty."""

    async def asyncSetUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.tex = TeX(cache=Path(temp.name) / "tex", microtex=REAL)

    async def test_rough_days(self):
        ok = await self.tex.render(r"\int_0^1 x^2\,dx", 20, "#ffe0e0e0")
        self.assertEqual(ok["state"], "ready", ok)
        self.assertTrue("rgb(87.843137%" in Path(ok["path"]).read_text(), "the ink (#e0e0e0 is 87.84%) reached MicroTeX")
        self.assertEqual((await self.tex.render(r"\text{गति} = \frac{d}{t}"))["state"], "ready")
        self.assertEqual(await self.tex.render(r"\frac{"), {"state": "failed", "reason": "invalid"})
        huge = "+".join(f"x_{{{i}}}^{{{i}}}" for i in range(150))  # ~1,900 characters, megabytes of SVG
        self.assertEqual(await self.tex.render(huge), {"state": "failed", "reason": "too-large"})
        self.assertEqual(await self.tex.render(""), {"state": "empty"})


if __name__ == "__main__":
    unittest.main()
