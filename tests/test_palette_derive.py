"""ATGCL, auto-generated colours (audit F21, view/ui/Derive.js; Design uses it while the palette says `generated`): from a background
and an accent alone, every derived role keeps its text at 4.5:1 (view/ui/Contrast.js's rule) on every surface it
sits on, lines reach 3:1 against the background, surfaces step away from the background in the right direction on
dark and light grounds, and OKLCH round-trips."""
import json
from pathlib import Path
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]

# (background, accent) of published themes (their `base` and `blue`), dark and light, plus pure extremes.
GROUNDS = {
    "Mocha": ("#1e1e2e", "#89b4fa"), "Latte": ("#eff1f5", "#1e66f5"), "Flexoki Light": ("#fffcf0", "#205ea6"),
    "Rose Pine Dawn": ("#faf4ed", "#286983"), "Nord": ("#2e3440", "#81a1c1"), "Gruvbox": ("#282828", "#83a598"),
    "GitHub Light": ("#ffffff", "#0969da"), "black": ("#000000", "#ffffff"), "white": ("#ffffff", "#ffcc00"),
}


def node_lib() -> str:
    """Contrast.js, then Derive.js, as plain Node code (their QML `.pragma` and `.import` lines dropped)."""
    plain = lambda name: "\n".join(line for line in (ROOT / "view/ui" / name).read_text().splitlines()
                                   if not line.startswith((".pragma", ".import")))
    return plain("Contrast.js") + "\nconst Contrast = { contrast, readable, TEXT_CONTRAST };\n" + plain("Derive.js")


def derive_all():
    lib = node_lib()
    script = lib + f'''
        const grounds = {json.dumps(GROUNDS)};
        const out = {{}};
        for (const [name, [bg, accent]] of Object.entries(grounds)) {{
            const d = derive(bg, accent);
            const on = (fg, gs) => Math.min(...gs.map(g => contrast(fg, g)));
            const all = [d.background, d.surface, d.surfaceRaised];
            out[name] = {{ d, l: [d.background, d.surface, d.surfaceRaised, d.line].map(c => oklch(c).l),
                text: ["text", "textMuted", "textFaint"].map(k => on(d[k], all)),
                onSelected: contrast(d.textOnSelected, d.selected), onHover: contrast(d.textOnHover, d.hover),
                line: contrast(d.line, d.background), again: JSON.stringify(derive(bg, accent)) === JSON.stringify(d) }};
        }}
        out.roundTrip = ["#1e1e2e", "#eff1f5", "#89b4fa", "#ff0000", "#00ff00", "#0000ff", "#777777"]
            .map(h => {{ const c = oklch(h); return fromOklch(c.l, c.c, c.h) === h; }});
        out.gamut = fromOklch(0.7, 0.4, 150);
        console.log(JSON.stringify(out));'''
    run = subprocess.run(["node", "-e", script], capture_output=True, text=True, timeout=30, cwd=ROOT)
    if run.returncode:
        raise AssertionError(run.stderr)
    return json.loads(run.stdout)


@unittest.skipUnless(shutil.which("node"), "needs Node")
class PaletteDerivation(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.said = derive_all()

    def test_every_text_role_reads_on_every_surface(self):
        for name in GROUNDS:
            with self.subTest(name):
                r = self.said[name]
                for value in r["text"]:
                    self.assertGreaterEqual(value, 4.5)
                self.assertGreaterEqual(r["onSelected"], 4.5)
                self.assertGreaterEqual(r["onHover"], 4.5)

    def test_lines_reach_three_to_one(self):
        for name in GROUNDS:
            with self.subTest(name):
                self.assertGreaterEqual(self.said[name]["line"], 3.0)

    def test_surfaces_step_away_from_the_background(self):
        for name in GROUNDS:
            with self.subTest(name):
                r = self.said[name]
                bg, surface, raised, line = r["l"]
                steps = [surface - bg, raised - surface, line - raised] if r["d"]["dark"] else \
                    [bg - surface, surface - raised, raised - line]
                for step in steps:
                    self.assertGreater(step, 0)
                self.assertNotEqual(r["d"]["hover"], r["d"]["surface"])

    def test_dark_and_light_are_told_apart(self):
        self.assertTrue(self.said["Mocha"]["d"]["dark"])
        self.assertFalse(self.said["Latte"]["d"]["dark"])

    def test_deterministic_and_in_gamut(self):
        for name in GROUNDS:
            self.assertTrue(self.said[name]["again"], name)
        self.assertEqual(self.said["roundTrip"], [True] * 7)
        self.assertRegex(self.said["gamut"], r"^#[0-9a-f]{6}$")  # an impossible chroma comes back in sRGB

    def test_white_on_black_stays_grey(self):
        d = self.said["black"]["d"]
        for role in ("surface", "surfaceRaised", "line", "hover", "text", "textMuted", "textFaint"):
            self.assertEqual(len({d[role][1:3], d[role][3:5], d[role][5:7]}), 1, (role, d[role]))
        self.assertNotEqual(d["surface"], "#000000")  # near black, the floor keeps a surface visible

    def test_a_ground_that_already_reads_keeps_its_accent(self):
        self.assertEqual(self.said["Mocha"]["d"]["selected"], "#89b4fa")
        self.assertEqual(self.said["Flexoki Light"]["d"]["selected"], "#205ea6")


if __name__ == "__main__":
    unittest.main()
