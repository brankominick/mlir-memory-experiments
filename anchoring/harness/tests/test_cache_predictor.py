from __future__ import annotations

import csv
from pathlib import Path
import tempfile
import unittest

from .. import cache_predictor as cp


def _write_synthetic_m3_stride_csv(path: Path) -> None:
    """Write a synthetic Apple-M3-like stride.csv (L1D=128 KiB, L2=16 MiB)."""
    rows = []
    chase_ns = {
        16 << 10: 1.0,
        32 << 10: 1.0,
        64 << 10: 1.02,
        128 << 10: 1.05,
        256 << 10: 3.8,
        1 << 20: 4.5,
        8 << 20: 6.2,
        16 << 20: 8.5,
        32 << 20: 45.0,
        64 << 20: 82.0,
    }
    accesses = 1_000_000
    for fp, ns in chase_ns.items():
        rows.append({
            "op": "chase", "footprint_bytes": fp, "stride_bytes": 128, "rep": 0,
            "accesses": accesses, "wall_ns": int(ns * accesses),
            "cycles": int(ns * accesses * 3.8), "instructions": accesses,
            "l1d_ld_miss": int(accesses * (0.001 if fp <= 128 << 10 else 0.95)),
            "l1d_st_miss": 0, "l1d_tlb_miss": 0, "counters": 1,
        })
        # Contiguous load (stride 4 B): ~0.25 ns across all footprints; ~1/32 miss/load
        rows.append({
            "op": "load", "footprint_bytes": fp, "stride_bytes": 4, "rep": 0,
            "accesses": accesses, "wall_ns": int(0.25 * accesses),
            "cycles": int(0.25 * accesses * 3.8), "instructions": accesses,
            "l1d_ld_miss": int(0.03 * accesses), "l1d_st_miss": 0, "l1d_tlb_miss": 0, "counters": 1,
        })
        # Strided load (stride 256 B): L1 ~0.25 ns (0.03 miss), L2 ~0.55 ns (0.85 miss), beyond-L2 ~2.5 ns (0.98 miss)
        if fp <= 128 << 10:
            s_ns, s_miss = 0.25, 0.03
        elif fp <= 16 << 20:
            s_ns, s_miss = 0.55, 0.85
        else:
            s_ns, s_miss = 2.50, 0.98
        rows.append({
            "op": "load", "footprint_bytes": fp, "stride_bytes": 256, "rep": 0,
            "accesses": accesses, "wall_ns": int(s_ns * accesses),
            "cycles": int(s_ns * accesses * 3.8), "instructions": accesses,
            "l1d_ld_miss": int(s_miss * accesses), "l1d_st_miss": 0, "l1d_tlb_miss": 0, "counters": 1,
        })
    fields = ["op", "footprint_bytes", "stride_bytes", "rep", "accesses", "wall_ns",
              "cycles", "instructions", "l1d_ld_miss", "l1d_st_miss", "l1d_tlb_miss", "counters"]
    with open(path, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)


class CachePredictorTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.csv_path = Path(self.tmp.name) / "stride.csv"
        _write_synthetic_m3_stride_csv(self.csv_path)
        self.profile = cp.MachineProfile.from_stride_csv(self.csv_path)

    def tearDown(self):
        self.tmp.cleanup()

    def test_infers_l1_and_l2_capacities_from_stride_csv(self):
        self.assertEqual(self.profile.l1d_bytes, 128 << 10)
        self.assertEqual(self.profile.l2_bytes, 16 << 20)
        self.assertEqual(self.profile.regime_for(64 << 10), "L1")
        self.assertEqual(self.profile.regime_for(1 << 20), "L2")
        self.assertEqual(self.profile.regime_for(32 << 20), "beyond-L2")

    def test_packing_wins_in_l2_and_beyond_l2_despite_extra_allocs(self):
        # k1_matmul_transposed-pack at K=8192 (4 MiB working set -> L2):
        # eliminates ~100M strided accesses while adding 4 packed buffers (~10 MB intermediate).
        ref = cp.BoundaryMetrics(noncontig_volume=100_663_296, contig_volume=0,
                                 intermediate_bytes=0, num_buffer_alloc=0)
        meas = cp.BoundaryMetrics(noncontig_volume=1_310_720, contig_volume=100_663_296,
                                  intermediate_bytes=10_485_760, num_buffer_alloc=4)
        pred = cp.predict_span(self.profile, ref, meas, working_set_bytes=4 << 20)
        self.assertEqual(pred["regime"], "L2")
        self.assertEqual(pred["runtime"], "faster")
        self.assertEqual(pred["l1d_ld_miss"], "faster")
        # At K=65536 (32 MiB -> beyond-L2), strided penalty dominates strongly -> faster on both!
        ref_big = cp.BoundaryMetrics(noncontig_volume=805_306_368, contig_volume=0,
                                     intermediate_bytes=0, num_buffer_alloc=0)
        meas_big = cp.BoundaryMetrics(noncontig_volume=10_485_760, contig_volume=805_306_368,
                                      intermediate_bytes=41_943_040, num_buffer_alloc=4)
        pred_big = cp.predict_span(self.profile, ref_big, meas_big, working_set_bytes=32 << 20)
        self.assertEqual(pred_big["regime"], "beyond-L2")
        self.assertEqual(pred_big["runtime"], "faster")
        self.assertEqual(pred_big["l1d_ld_miss"], "faster")

    def test_l1_strided_contrast_is_null(self):
        # In L1 (64 KiB), strided_ns == stream_ns and strided_miss_rate == stream_miss_rate -> null.
        plain = cp.BoundaryMetrics(noncontig_volume=786_432, contig_volume=786_432,
                                   intermediate_bytes=0, num_buffer_alloc=0)
        trans = cp.BoundaryMetrics(noncontig_volume=1_572_864, contig_volume=0,
                                   intermediate_bytes=0, num_buffer_alloc=0)
        pred = cp.predict_span(self.profile, plain, trans, working_set_bytes=64 << 10)
        self.assertEqual(pred["regime"], "L1")
        self.assertEqual(pred["runtime"], "null")
        self.assertEqual(pred["l1d_ld_miss"], "null")

    def test_unfused_extra_intermediate_is_slower(self):
        # Removing a 96 MiB intermediate buffer in beyond-L2 (k2_transpose_add-fold): faster.
        ref = cp.BoundaryMetrics(noncontig_volume=25_165_824, contig_volume=50_331_648,
                                 intermediate_bytes=100_663_296, num_buffer_alloc=1)
        meas = cp.BoundaryMetrics(noncontig_volume=25_165_824, contig_volume=25_165_824,
                                  intermediate_bytes=0, num_buffer_alloc=0)
        pred = cp.predict_span(self.profile, ref, meas, working_set_bytes=96 << 20)
        self.assertEqual(pred["regime"], "beyond-L2")
        self.assertEqual(pred["runtime"], "faster")
        self.assertEqual(pred["l1d_ld_miss"], "faster")

    def test_l1_strided_miss_rate_clamped_against_noise_inversion(self):
        # Even if noisy L1 calibration measures strided_miss_rate < stream_miss_rate,
        # strided accesses must never predict fewer misses than contiguous streams.
        noisy_profile = cp.MachineProfile(
            l1d_bytes=128 << 10,
            l2_bytes=16 << 20,
            stream_ns={"L1": 0.25, "L2": 0.25, "beyond-L2": 0.25},
            strided_ns={"L1": 0.25, "L2": 0.55, "beyond-L2": 2.50},
            stream_miss_rate={"L1": 0.0004, "L2": 0.025, "beyond-L2": 0.025},
            strided_miss_rate={"L1": 0.000008, "L2": 0.97, "beyond-L2": 0.999},
        )
        plain = cp.BoundaryMetrics(noncontig_volume=786_432, contig_volume=786_432,
                                   intermediate_bytes=0, num_buffer_alloc=0)
        trans = cp.BoundaryMetrics(noncontig_volume=1_572_864, contig_volume=0,
                                   intermediate_bytes=0, num_buffer_alloc=0)
        pred = cp.predict_span(noisy_profile, plain, trans, working_set_bytes=64 << 10)
        self.assertEqual(pred["runtime"], "null")
        self.assertEqual(pred["l1d_ld_miss"], "null")


if __name__ == "__main__":
    unittest.main()
