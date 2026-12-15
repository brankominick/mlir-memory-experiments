from __future__ import annotations

import math
import re
import unittest

from .. import registration, stats


class DecisionRuleTextTest(unittest.TestCase):
    """The constants in stats.py are the numbers in the registered sentence."""

    def setUp(self):
        self.text = registration.load().parameters["decision_rule"]

    def test_text_matches_harness_rule(self):
        self.assertEqual(self.text, registration.DECISION_RULE)

    def test_resamples(self):
        n = int(re.search(r"\(([\d,]+) resamples", self.text)[1].replace(",", ""))
        self.assertEqual(stats.BOOTSTRAP_RESAMPLES, n)

    def test_seed(self):
        self.assertEqual(stats.BOOTSTRAP_SEED, int(re.search(r"seed (\d+)\)", self.text)[1]))

    def test_level(self):
        self.assertEqual(stats.CI_LEVEL * 100, float(re.search(r"bootstrap (\d+)% CI", self.text)[1]))

    def test_statistic_is_the_median_of_paired_log_ratios(self):
        self.assertTrue(self.text.startswith("median per-round paired log-ratio"))


class ClassifyTest(unittest.TestCase):
    """faster if CI < -log(1+delta), slower if CI > +log(1+delta), null if CI inside, else inconclusive."""

    d = 0.02
    band = math.log1p(0.02)

    def test_faster(self):
        self.assertEqual(stats.classify((-0.1, -self.band - 1e-9), self.d), "faster")

    def test_slower(self):
        self.assertEqual(stats.classify((self.band + 1e-9, 0.1), self.d), "slower")

    def test_null_inside_band(self):
        self.assertEqual(stats.classify((-self.band / 2, self.band / 2), self.d), "null")

    def test_straddling_an_edge_is_inconclusive(self):
        self.assertEqual(stats.classify((-self.band / 2, self.band * 2), self.d), "inconclusive")
        self.assertEqual(stats.classify((-self.band * 2, self.band / 2), self.d), "inconclusive")

    def test_band_is_log1p_of_relative_delta(self):
        # A CI just inside log(1.02) but outside 0.02 itself: log1p, not delta, is the band.
        lo = -(0.02 - (0.02 - math.log1p(0.02)) / 2)
        self.assertLess(lo, -self.band)
        self.assertEqual(stats.classify((lo - 0.01, lo), self.d), "faster")

    def test_nan_is_inconclusive(self):
        self.assertEqual(stats.classify((float("nan"), 0.0), self.d), "inconclusive")


class PairingTest(unittest.TestCase):
    def rec(self, rnd, variant, wall):
        return {"round": rnd, "variant": variant, "wall_ns": wall}

    def test_every_round_is_paired(self):
        # Regression for the baseline's indentation bug, which paired only the last round.
        recs = [self.rec(r, v, w) for r in range(5) for v, w in (("ref", 100), ("m", 110 + r))]
        ratios, dropped = stats.paired_log_ratios(recs, "ref", "m")
        self.assertEqual(len(ratios), 5)
        self.assertEqual(dropped, [])
        self.assertAlmostEqual(ratios[0], math.log(110 / 100))

    def test_unpaired_round_is_dropped(self):
        recs = [self.rec(0, "ref", 100), self.rec(0, "m", 90), self.rec(1, "ref", 100)]
        ratios, dropped = stats.paired_log_ratios(recs, "ref", "m")
        self.assertEqual((len(ratios), dropped), (1, [1]))

    def test_duplicate_sample_raises(self):
        with self.assertRaises(ValueError):
            stats.paired_log_ratios([self.rec(0, "m", 1), self.rec(0, "m", 2)], "ref", "m")

    def test_ci_is_deterministic_and_brackets_the_median(self):
        xs = [math.log(1 + 0.01 * ((i * 7) % 11 - 5)) for i in range(126)]
        a, b = stats.bootstrap_median_ci(xs), stats.bootstrap_median_ci(xs)
        self.assertEqual(a, b)
        med = stats.summarize(xs, [], 0.02)["median_log_ratio"]
        self.assertLessEqual(a[0], med)
        self.assertGreaterEqual(a[1], med)

    def test_detailed_pairing_separates_zero_from_filtered_drops(self):
        recs = [
            {"round": 0, "variant": "ref", "l1d_ld_miss": 100, "ok": True},
            {"round": 0, "variant": "m", "l1d_ld_miss": 110, "ok": True},
            {"round": 1, "variant": "ref", "l1d_ld_miss": 0, "ok": True},
            {"round": 1, "variant": "m", "l1d_ld_miss": 50, "ok": True},
            {"round": 2, "variant": "ref", "l1d_ld_miss": 100, "ok": False},
            {"round": 2, "variant": "m", "l1d_ld_miss": 100, "ok": True},
        ]
        ratios, d_filt, d_zero = stats.paired_log_ratios_detailed(
            recs, "ref", "m", field="l1d_ld_miss", keep=lambda r: r["ok"]
        )
        self.assertEqual(len(ratios), 1)
        self.assertEqual(d_filt, [2])
        self.assertEqual(d_zero, [1])

    def test_delta_rel_from_bias_log_exact_unit_conversion(self):
        # Floor at 2% for tiny bias.
        self.assertEqual(stats.delta_rel_from_bias_log(0.001), 0.02)
        # For larger bias, log(1 + delta_rel) must equal 1.5 * bias_log exactly.
        bias_log = 0.05
        d_rel = stats.delta_rel_from_bias_log(bias_log)
        self.assertAlmostEqual(math.log1p(d_rel), 1.5 * bias_log, places=12)

    def test_block_bootstrap_deterministic(self):
        xs = [math.log(1 + 0.01 * ((i * 5) % 9 - 4)) for i in range(126)]
        c1 = stats.block_bootstrap_median_ci(xs, block_size=6)
        c2 = stats.block_bootstrap_median_ci(xs, block_size=6)
        self.assertEqual(c1, c2)
        self.assertLessEqual(c1[0], c1[1])


if __name__ == "__main__":
    unittest.main()
