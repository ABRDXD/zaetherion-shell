"""Hand-overs (docs/UI_CRAFT.md: what persists stays put): through a keyboard step, Settings opening and closing, a
click switch and the orbit, the panel's persistent parts never jump while visible and never pop in or out.

Measured frame by frame offscreen (tests/fixtures/handover/Handover.qml, slowed 4x), in both forms. Found and fixed
on 25 Nov: the index ribbon teleported 1,220 px across the room on a keyboard step, and popped out and back around
every flight.
"""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from smoke import prepare  # noqa: E402

PARTS = ("panelHeader", "indexRibbon", "panelFooter", "cmdline")
PHASES = ("keystep", "settings-open", "settings-close", "click-switch", "orbit-open", "orbit-close")


def frames(output):
    rows = []
    for line in output.splitlines():
        if "HO " not in line:
            continue
        parts = line.split("HO ", 1)[1].split()
        values = {p.split(":")[0]: [float(x) for x in p.split(":")[1].split(",")] for p in parts[2:] if not p.endswith(":-")}
        rows.append((parts[0], int(parts[1]), values))
    return rows


def problems(rows, jump=20, pop=0.5):
    found = []
    for a, b in zip(rows, rows[1:]):
        for part, now in b[2].items():
            before = a[2].get(part)
            if before is None:
                continue
            seen = before[4] > 0.05 and now[4] > 0.05
            if seen and max(abs(before[i] - now[i]) for i in range(4)) > jump:
                found.append(f"{b[0]} +{b[1]} ms: {part} jumped")
            if abs(before[4] - now[4]) > pop:
                found.append(f"{b[0]} +{b[1]} ms: {part} popped {before[4]:.2f} -> {now[4]:.2f}")
    return found


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
class Handover(unittest.TestCase):
    def measure(self, form):
        with tempfile.TemporaryDirectory(prefix="zaetherion-handover-") as tmp:
            base = Path(tmp)
            env, _, _ = prepare(base, (ROOT / "tests/fixtures/handover/Handover.qml").read_text())
            runtime = base / "runtime"
            runtime.mkdir(mode=0o700)
            env.update(XDG_RUNTIME_DIR=str(runtime), FORM=form)
            run = subprocess.run(["qs", "--no-color", "--log-rules", "qml.debug=true", "-p", env["FART_VIEW_ENTRY"]],
                                 env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=90)
        self.loops = [l for l in (run.stdout + run.stderr).splitlines() if "Binding loop" in l]
        return frames(run.stdout + run.stderr)

    def check(self, form):
        rows = self.measure(form)
        # The ribbon's stand and its fade once set each other while hidden (live log, 29 Nov).
        self.assertEqual(self.loops, [])
        self.assertEqual(sorted(set(r[0] for r in rows) & set(PHASES)), sorted(PHASES), "a phase didn't run")
        self.assertTrue(all(set(PARTS) <= set(r[2]) for r in rows if r[0] in PHASES), "a part went missing")
        self.assertEqual(problems(rows), [])

    def test_angular(self):
        self.check("angular")

    def test_fluid(self):
        self.check("fluid")

    def test_the_check_sees_a_jump_and_a_pop(self):
        row = lambda phase, t, x, o: (phase, t, {"indexRibbon": [x, 0, 60, 600, o]})
        self.assertEqual(len(problems([row("a", 0, 1260, 1), row("a", 16, 40, 1)])), 1)   # visible teleport
        self.assertEqual(problems([row("a", 0, 1260, 0), row("a", 16, 40, 0)]), [])        # moved while hidden
        self.assertEqual(len(problems([row("a", 0, 40, 0), row("a", 16, 40, 1)])), 1)      # popped in


if __name__ == "__main__":
    unittest.main()
