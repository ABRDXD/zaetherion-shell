"""The motion language's grammar (view/cues/Grammar.js, Z247): every verb lands exactly at rest, so reduced motion
(which jumps to the endpoint) and still-at-rest hold in every direction and both forms."""
import json
import shutil
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import cuetest  # noqa: E402

SOURCE = ROOT / "view/cues/Grammar.js"
REST = dict(dx=0, dy=0, opacity=1, scale=1, turn=0, **{"from": 0, "to": 1})


@unittest.skipUnless(shutil.which("node"), "needs Node")
class GrammarTests(unittest.TestCase):
    def js(self, expression):
        body = "\n".join(line for line in SOURCE.read_text().splitlines() if not line.startswith(".pragma"))
        script = body + f"\nprocess.stdout.write(JSON.stringify({expression}));"
        return json.loads(subprocess.run(["node", "-e", script], capture_output=True, text=True, check=True).stdout)

    def at_rest(self, pose, where):
        for key, value in REST.items():
            self.assertAlmostEqual(pose[key], value, places=9, msg=f"{where}: {key}")

    def test_every_verb_lands_at_rest(self):
        poses = self.js("""(() => { const out = [];
            for (const d of ["", ...DIRECTIONS]) for (const f of [false, true]) for (const s of [1, -1]) for (const a of ["x", "y"]) {
              out.push([`${d} ${f} ${s} ${a} replace in@1`, replace(d, f, "in", 1, s, a, 40)]);
              out.push([`${d} ${f} ${s} ${a} replace out@0`, replace(d, f, "out", 0, s, a, 40)]);
              out.push([`${d} ${f} arrive@1`, arrive(d, f, 1, s * 0.5, -s, 60)]);
              out.push([`${d} ${f} emphasise@0`, emphasise(d, f, 0, 0, -1)]);
              out.push([`${d} ${f} emphasise@1`, emphasise(d, f, 1, 0, -1)]);
              out.push([`${d} ${f} respond@0`, respond(d, f, 0)]); }
            return out; })()""")
        for where, pose in poses:
            self.at_rest(pose, where)

    def test_easing_ends_and_fluid_overshoot_is_small(self):
        ends, peak = self.js("""[[0, 1].flatMap(t => [ease(false, false, t), ease(true, false, t), ease(false, true, t), ease(true, true, t)]),
            Math.max(...Array.from({length: 401}, (_, i) => ease(true, false, i / 400)))]""")
        self.assertEqual(ends, [0, 0, 0, 0, 1, 1, 1, 1])
        self.assertGreater(peak, 1.0)
        self.assertLess(peak, 1.03)

    def test_the_old_and_the_new_share_the_slot_without_overlap_in_a_cut(self):
        # Mid-cut, the old shows on one side of the seam and the new on the other: together exactly the whole slot.
        windows = self.js("""[1, -1].map(s => [replace("cut", false, "out", 0.4, s, "x", 40), replace("cut", false, "in", 0.4, s, "x", 40)]
            .map(p => [p.from, p.to]))""")
        for (out_from, out_to), (in_from, in_to) in windows:
            self.assertAlmostEqual(min(out_from, in_from), 0)
            self.assertAlmostEqual(max(out_to, in_to), 1)
            self.assertAlmostEqual(max(out_from, in_from), min(out_to, in_to))

    def test_carry_brings_the_new_from_the_side_of_the_change(self):
        start = self.js("""[replace("carry", true, "in", 0, 1, "x", 40).dx, replace("carry", true, "in", 0, -1, "x", 40).dx,
                            arrive("carry", false, 0, 0, -1, 60).dy]""")
        self.assertEqual(start[:2], [40, -40])
        self.assertEqual(start[2], -60)   # from above (the island): starts 60 px up

    def test_near_is_quick_and_far_travels(self):
        near, far, cap, leave = self.js("[duration(false, 4, 0), duration(false, 400, 0), duration(true, 1e6, 1), duration(false, 400, 0, true)]")
        self.assertLess(near, far)
        self.assertEqual(cap, 520)
        self.assertAlmostEqual(leave, far * 0.72, delta=1)


@unittest.skipUnless(shutil.which("node"), "needs Node")
class CarryTraitTests(GrammarTests):
    """Carry's traits (owner, 1 Dec: weight, "physically there"): weight lands a little past rest and settles exactly;
    a jolt's response peaks near 1 and ends at 0."""
    def test_weight_lands_past_rest_and_settles(self):
        for fluid in (False, True):
            curve = self.js(f"Array.from({{length: 1001}}, (_, i) => ease({str(fluid).lower()}, false, i / 1000, true))")
            self.assertEqual(curve[-1], 1)
            self.assertGreater(max(curve), 1.03)
            self.assertLess(max(curve), 1.06)
            out = self.js(f"replace('carry', {str(fluid).lower()}, 'out', 1, 1, 'x', 100, true)")
            self.assertLess(out["opacity"], 0.5)
            self.at_rest(self.js(f"replace('carry', {str(fluid).lower()}, 'in', 1, 1, 'x', 100, true)"), "weight in")

    def test_every_curve_starts_and_ends_exactly(self):
        """Exactly 0 and 1, not 2e-16: the island read a weighted reveal's rounding as a hover and laid its title
        under the clock (owner's screenshot, 1 Dec)."""
        ends = self.js("""[false, true].flatMap(f => [false, true].flatMap(d => [false, true].flatMap(w =>
            [null, {wind: 1, squash: 1, depth: 1, snap: 1}].flatMap(ch => [ease(f, d, 0, w, ch), ease(f, d, 1, w, ch)]))))""")
        self.assertEqual(ends, [0, 1] * (len(ends) // 2))

    def test_every_trait_lands_exactly_at_rest(self):
        """The owner's pick (2 Dec: all of them): with wind, squash, depth and snap on, carry's moves end with no
        stretch, no lift and no shrink left over, so nothing looks lifted or squashed at rest."""
        rest = dict(REST, sx=1, sy=1, elevation=0)
        poses = self.js("""(() => { const ch = {wind: 1, squash: 1, depth: 1, snap: 1}, out = [];
            for (const f of [false, true]) for (const w of [false, true]) for (const s of [1, -1]) for (const a of ["x", "y"]) {
              out.push([`${f} ${w} ${s} ${a} replace in@1`, replace("carry", f, "in", 1, s, a, 40, w, ch)]);
              out.push([`${f} ${w} ${s} ${a} replace out@0`, replace("carry", f, "out", 0, s, a, 40, w, ch)]);
              out.push([`${f} ${w} ${s} arrive@1`, arrive("carry", f, 1, s * 0.5, -s, 60, w, ch, 1)]); }
            return out; })()""")
        for where, pose in poses:
            for key, value in rest.items():
                self.assertEqual(pose[key], value, f"{where}: {key}")

    def test_jolt_ends_at_rest(self):
        for fluid in ("false", "true"):
            curve = self.js(f"Array.from({{length: 1001}}, (_, i) => felt({fluid}, i / 1000))")
            self.assertEqual(curve[0], 0)
            self.assertAlmostEqual(curve[-1], 0, places=12)
            self.assertAlmostEqual(max(curve), 1, delta=0.02)


@unittest.skipUnless(shutil.which("qs"), "Quickshell is not installed")
class LanguagePartsTests(unittest.TestCase):
    def test_parts_move_land_and_hold_still(self):
        """Replace, Arrive and Glide in every direction and form: move while seen, land, keep the old value in its own
        layer; reduced motion and a hidden window land at once; "" swaps as today; nothing moves at rest."""
        output = cuetest.run("LanguageTest.qml")
        self.assertIn("CUE_DONE", output, output[-2000:])
        self.assertEqual([line for line in output.splitlines() if "CUE_FAIL" in line], [])
        self.assertGreaterEqual(output.count("CUE_PASS"), 45)
        self.assertTrue(cuetest.settled(output), output[-2000:])


class SurfaceMotionTests(unittest.TestCase):
    def test_surfaces_move_their_way_and_land(self):
        """Surfaces brought into the language whose own tests don't reach their motion (tools/cuetest/SurfacesTest.qml):
        each moves the way of its change, lands at rest, and lands at once under reduced motion."""
        output = cuetest.run("SurfacesTest.qml")
        self.assertIn("CUE_DONE", output, output[-2000:])
        self.assertEqual([line for line in output.splitlines() if "CUE_FAIL" in line], [])
        self.assertGreaterEqual(output.count("CUE_PASS"), 41)
        self.assertTrue(cuetest.settled(output), output[-2000:])


if __name__ == "__main__":
    unittest.main()
