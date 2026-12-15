from __future__ import annotations

import copy
import csv
import json
from pathlib import Path
import tempfile
import unittest

from .. import calibrate, inputs, r_checks, registration, report, score, signal_rule, static
from .test_registration import make_registration


def _make_clean_run(
    run_dir: Path,
    variants: list[str],
    *,
    rounds: int = 12,
    wall_by_v: dict[str, int] | None = None,
    l1d_by_v: dict[str, int] | None = None,
    blocked: bool = False,
    order_l1d_mult: float = 1.0,
) -> tuple[dict, list[dict]]:
    run_dir.mkdir(parents=True, exist_ok=True)
    wall_by_v = wall_by_v or {v: 1_000_000 for v in variants}
    l1d_by_v = l1d_by_v or {v: 100_000 for v in variants}

    header = {
        "schema": "anchor-bench/v1",
        "status": "complete",
        "driver": {"path": "anchor-bench", "sha256": "d" * 64},
        "rounds": rounds,
        "schedule": "blocked (FAULT)" if blocked else "interleaved-balanced-latin",
        "inputs_unchanged": True,
        "core_probe": {"start": {"verdict": "performance"}, "end": {"verdict": "performance"}},
        "thermal_gate": {"active": True, "timeouts": 0, "min_ghz": 3.70},
        "variants": [
            {"id": v, "dylib": f"d/{v}.dylib", "sha256": "a" * 64, "correctness": "bit-exact"}
            for v in variants
        ],
    }

    samples = []
    seq = 0
    if blocked:
        for v in variants:
            for r in range(rounds):
                w = wall_by_v[v]
                samples.append({
                    "seq": seq, "round": r, "variant": v, "reps": 1,
                    "wall_ns": w, "cycles": int(w * 3.85), "instructions": w,
                    "l1d_ld_miss": l1d_by_v[v], "l1d_st_miss": 100, "l1d_tlb_miss": 10,
                    "papi_l1_dcm": 0, "papi_l2_dcm": 0, "papi_l3_tcm": 0,
                    "minflt": 0, "counters": 1,
                })
                seq += 1
    else:
        for r in range(rounds):
            order = variants if r % 2 == 0 else list(reversed(variants))
            for pos, v in enumerate(order):
                w = wall_by_v[v]
                l1d = int(l1d_by_v[v] * (order_l1d_mult if pos == 1 else 1.0))
                samples.append({
                    "seq": seq, "round": r, "variant": v, "reps": 1,
                    "wall_ns": w, "cycles": int(w * 3.85), "instructions": w,
                    "l1d_ld_miss": l1d, "l1d_st_miss": 100, "l1d_tlb_miss": 10,
                    "papi_l1_dcm": 0, "papi_l2_dcm": 0, "papi_l3_tcm": 0,
                    "minflt": 0, "counters": 1,
                })
                seq += 1

    (run_dir / "header.json").write_text(json.dumps(header))
    with open(run_dir / "samples.csv", "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(samples[0].keys()))
        w.writeheader()
        w.writerows(samples)
    return header, samples


class RChecksNegativeControlTest(unittest.TestCase):
    """Every canonical check R1-R7 passes on clean data and fails on its paired fault."""

    def test_r1_through_r7_pass_and_paired_controls_fail(self):
        with tempfile.TemporaryDirectory() as tmp:
            rdir = Path(tmp) / "clean"
            hdr, samps = _make_clean_run(rdir, ["v0", "v1"], rounds=20)
            prep = {"tools": {"anchor-bench": {"sha256": "d" * 64}}}
            sums = {"d/v0.dylib": "a" * 64, "d/v1.dylib": "a" * 64}

            clean = r_checks.check_run(rdir, prepared_manifest=prep, dylib_sums=sums)
            self.assertTrue(clean["valid"], clean)

            # R1: non-bit-exact variant
            h1 = copy.deepcopy(hdr)
            h1["variants"][0]["correctness"] = "MISMATCH"
            self.assertIn("R1", r_checks.check_run(rdir, prepared_manifest=prep, dylib_sums=sums, header_override=h1)["failed"])

            # R2 control: excessive minor page faults
            s2 = copy.deepcopy(samps)
            for s in s2[:5]:
                s["minflt"] = 10
            self.assertIn("R2", r_checks.check_run(rdir, prepared_manifest=prep,
            dylib_sums=sums, samples_override=s2)["failed"])

            # R2 control: dead configurable PMCs (all 0 despite counters == 1)
            s2_dead = copy.deepcopy(samps)
            for f in ("l1d_ld_miss", "l1d_st_miss", "l1d_tlb_miss",
                      "papi_l1_dcm", "papi_l2_dcm", "papi_l3_tcm"):
                s2_dead[0][f] = 0
            self.assertIn("R2", r_checks.check_run(rdir, prepared_manifest=prep,
            dylib_sums=sums, samples_override=s2_dead)["failed"])

            # R3 control: >=5% below 3.589 GHz (exact 5% boundary: 2/40 == 0.05)
            s3 = copy.deepcopy(samps)
            for s in s3[:2]:
                s["cycles"] = int(s["wall_ns"] * 3.10)
            self.assertIn("R3", r_checks.check_run(rdir, prepared_manifest=prep,
            dylib_sums=sums, samples_override=s3)["failed"])

            # R3 positive boundary: <5% below 3.589 GHz (1/40 == 0.025 must pass)
            s3_ok = copy.deepcopy(samps)
            s3_ok[0]["cycles"] = int(s3_ok[0]["wall_ns"] * 3.10)
            self.assertNotIn("R3", r_checks.check_run(rdir, prepared_manifest=prep,
            dylib_sums=sums, samples_override=s3_ok)["failed"])

            # R4: dylib hash mismatch
            h4 = copy.deepcopy(hdr)
            h4["variants"][0]["sha256"] = "b" * 64
            self.assertIn("R4", r_checks.check_run(rdir, prepared_manifest=prep, dylib_sums=sums, header_override=h4)["failed"])

            # R5: efficiency core verdict
            h5 = copy.deepcopy(hdr)
            h5["core_probe"]["end"]["verdict"] = "efficiency"
            self.assertIn("R5", r_checks.check_run(rdir, prepared_manifest=prep, dylib_sums=sums, header_override=h5)["failed"])

            # R6: blocked schedule
            bdir = Path(tmp) / "blocked"
            _make_clean_run(bdir, ["v0", "v1"], rounds=20, blocked=True)
            self.assertIn("R6", r_checks.check_run(bdir, prepared_manifest=prep, dylib_sums=sums)["failed"])

            # R7: >5% thermal gate timeouts
            h7 = copy.deepcopy(hdr)
            h7["thermal_gate"]["timeouts"] = 2
            self.assertIn("R7", r_checks.check_run(rdir, prepared_manifest=prep, dylib_sums=sums, header_override=h7)["failed"])


class CalibrateAndScoreTest(unittest.TestCase):
    def test_order_confound_is_caught_by_calibrate(self):
        with tempfile.TemporaryDirectory() as tmp:
            # Clean balanced A/A passes.
            clean_dir = Path(tmp) / "aa-clean"
            _make_clean_run(clean_dir, ["aa.a", "aa.b"], rounds=24, order_l1d_mult=1.0)
            rep_clean = calibrate.analyze_aa_run(clean_dir, "M64_N96_K1024", "primary", ("wall_ns", "l1d_ld_miss"))
            self.assertTrue(rep_clean["passed"], rep_clean)

            # 10% 2nd-slot carryover confound (reproducing the K=1024 bug) MUST fail order check!
            conf_dir = Path(tmp) / "aa-confounded"
            _make_clean_run(conf_dir, ["aa.a", "aa.b"], rounds=24, order_l1d_mult=1.10)
            rep_conf = calibrate.analyze_aa_run(conf_dir, "M64_N96_K1024", "primary", ("wall_ns", "l1d_ld_miss"))
            self.assertFalse(rep_conf["metrics"]["l1d_ld_miss"]["pass_order"])
            self.assertFalse(rep_conf["passed"])

    def test_large_aa_bias_cannot_self_pass_via_delta_inflation(self):
        with tempfile.TemporaryDirectory() as temp:
            bias_dir = Path(temp) / "aa-biased"
            _make_clean_run(
                bias_dir, ["aa.a", "aa.b"], rounds=24,
                l1d_by_v={"aa.a": 500_000, "aa.b": 300_000},
                order_l1d_mult=1.0,
            )
            rep = calibrate.analyze_aa_run(bias_dir, "ROWS384_COLS640", "secondary", ("wall_ns", "l1d_ld_miss"))
            l1d = rep["metrics"]["l1d_ld_miss"]
            self.assertTrue(l1d["measurable"])
            self.assertFalse(l1d["within_delta_cap"])
            self.assertFalse(l1d["pass_equivalence"])
            self.assertFalse(rep["passed"])

    def test_low_count_l1d_routed_to_unmeasurable(self):
        with tempfile.TemporaryDirectory() as temp:
            low_dir = Path(temp) / "aa-low"
            _make_clean_run(
                low_dir, ["aa.a", "aa.b"], rounds=24,
                l1d_by_v={"aa.a": 5000, "aa.b": 3000},
                order_l1d_mult=1.10,
            )
            rep = calibrate.analyze_aa_run(low_dir, "ROWS48_COLS80", "secondary", ("wall_ns", "l1d_ld_miss"))
            l1d = rep["metrics"]["l1d_ld_miss"]
            self.assertFalse(l1d["measurable"])
            self.assertIn("50000", l1d["unmeasurable_reason"])
            self.assertTrue(rep["passed"])

    def test_holm_ranks_by_pvalue_and_separates_null_from_noise(self):
        def _paired_samples(meas_walls: list[int], ref_wall: int = 1_000_000) -> list[dict]:
            rows = []
            seq = 0
            for rnd, mw in enumerate(meas_walls):
                for vid, w in (("ref", ref_wall), ("meas", mw)):
                    rows.append({
                        "seq": seq, "round": rnd, "variant": vid, "reps": 1,
                        "wall_ns": w, "cycles": int(w * 3.85), "instructions": w,
                        "l1d_ld_miss": 100_000, "l1d_st_miss": 100, "l1d_tlb_miss": 10,
                        "papi_l1_dcm": 0, "papi_l2_dcm": 0, "papi_l3_tcm": 0,
                        "minflt": 0, "counters": 1,
                    })
                    seq += 1
            return rows

        # 1. Noisy cell: large median (+0.113) but wide bimodal spread crossing 0 (high p-value).
        noisy_samps = _paired_samples([1_120_000] * 13 + [950_000] * 11)
        # 2. Tight null cell: all ratios in [-0.001, +0.001], well inside +/-log(1.02).
        null_samps = _paired_samples([999_000 if r % 2 == 0 else 1_001_000 for r in range(24)])
        # 3. Tight faster cell: all ratios ~ -0.056, well below -log(1.02).
        faster_samps = _paired_samples([940_000 if r % 2 == 0 else 950_000 for r in range(24)])

        samples_by_run = {
            "run-noisy": noisy_samps,
            "run-null": null_samps,
            "run-faster": faster_samps,
        }

        def _make_cell(run_name: str) -> dict:
            st = score._classify_cell(
                samples_by_run[run_name], "ref", "meas", "wall_ns", 0.02,
                keep=r_checks.r3_keep,
            )
            return {
                "run": run_name,
                "llvm_pipeline": "primary",
                "cell_scored": True,
                "ref_variant": "ref",
                "meas_variant": "meas",
                "measure": "wall_ns",
                "delta_rel": 0.02,
                "strict": st,
            }

        c_noisy = _make_cell("run-noisy")
        c_null = _make_cell("run-null")
        c_faster = _make_cell("run-faster")
        score._apply_holm_bonferroni([c_noisy, c_null, c_faster], samples_by_run, fwer_resamples=20_000)

        self.assertEqual(c_noisy["strict"]["holm_rank"], 3)
        self.assertEqual(c_noisy["strict"]["holm_outcome"], "inconclusive")
        self.assertEqual(c_null["strict"]["holm_outcome"], "null")
        self.assertEqual(c_faster["strict"]["holm_outcome"], "faster")
        self.assertLess(c_null["strict"]["holm_pvalue"], 0.01)
        self.assertLess(c_faster["strict"]["holm_pvalue"], 0.01)
        self.assertGreater(c_noisy["strict"]["holm_pvalue"], 0.05)

    def test_zero_l1d_counter_fails_r2_and_is_not_routed_to_low_count(self):
        with tempfile.TemporaryDirectory() as tmp:
            rdir = Path(tmp) / "aa-zero-l1d"
            _make_clean_run(rdir, ["aa.a", "aa.b"], rounds=20, l1d_by_v={"aa.a": 0, "aa.b": 0})
            rep = calibrate.analyze_aa_run(rdir, "ROWS64_COLS96", "primary", ("wall_ns", "l1d_ld_miss"))
            self.assertFalse(rep["r_checks"]["valid"])
            self.assertIn("R2", rep["r_checks"]["failed"])
            self.assertTrue(rep["metrics"]["l1d_ld_miss"]["measurable"])
            self.assertFalse(rep["passed"])

    def test_invalid_runs_are_never_scored_and_reports_render(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            meas_dir = tmp_path / "measured"
            meas_dir.mkdir()
            corpus = inputs.load_corpus()
            kernels = inputs.load_kernels()
            lps = inputs.load_llvm_pipelines()
            reg = make_registration()

            # Build complete deltas table for all 12 sizes x 2 pipelines x 2 metrics.
            deltas = dict(registration.delta_table(reg))
            for kname in ("k1_matmul_transposed", "k2_transpose_add", "k3_elemwise_chain"):
                for sz in kernels[kname].sizes:
                    lbl = inputs.size_label(sz)
                    for lp in lps:
                        for m in corpus.measures:
                            deltas.setdefault(f"{lbl}/{lp}/{m}", 0.02)
            deltas_path = tmp_path / "deltas.json"
            deltas_path.write_text(json.dumps({"deltas": deltas}))

            # Populate k3 valid run; leave k1/k2 missing (invalid) to verify invalid runs are never scored.
            k3_plan = next(p for p in inputs.plan_manifests(corpus, kernels) if p.name == "k3_elemwise_chain")
            vids = [e.variant_id() for e in k3_plan.variants]
            for sz in k3_plan.sizes:
                lbl = inputs.size_label(sz)
                for lp in lps:
                    _make_clean_run(
                        meas_dir / f"k3_elemwise_chain-{lbl}-{lp}", vids, rounds=12,
                        wall_by_v={vids[0]: 1_000_000, vids[1]: 800_000},
                        l1d_by_v={vids[0]: 100_000, vids[1]: 70_000},
                    )

            scores = score.score_measured(meas_dir, deltas_path=deltas_path, reg=reg)
            self.assertFalse(scores["all_runs_valid"])
            # Only the 4 sizes x 2 measures = 8 k3_elemwise_chain-fuse primary cells should be scored!
            scored_primary = [c for c in scores["cells"] if c["llvm_pipeline"] == "primary" and c["cell_scored"]]
            self.assertEqual(len(scored_primary), 8)
            self.assertTrue(all(c["span"] == "k3_elemwise_chain-fuse" for c in scored_primary))

            out_dir = tmp_path / "reports"
            out_dir.mkdir()
            score.write_scores_csv(scores, out_dir / "scores.csv")
            report.write_all(scores, out_dir)
            for fname in ("scores.csv", "report.md", "report-noband.md", "report-sensitivity.md"):
                self.assertTrue((out_dir / fname).is_file())
                self.assertGreater((out_dir / fname).stat().st_size, 100)

    def test_unknown_attrib_schema_is_refused_closed_world(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "records.jsonl"
            p.write_text(json.dumps({"schema": "attrib.run/v999"}) + "\n")
            with self.assertRaises(signal_rule.SignalError):
                static.read_records(p)

    def test_r4_checks_parameters_and_fault_blocked_trips_only_r6(self):
        with tempfile.TemporaryDirectory() as tmp:
            rdir = Path(tmp) / "clean"
            hdr, _ = _make_clean_run(rdir, ["v0", "v1"], rounds=126)
            hdr["warmup"] = 8
            hdr["flush_mb"] = 32
            hdr["settle_ms"] = 15
            hdr["gate_ramp_ms"] = 150
            (rdir / "header.json").write_text(json.dumps(hdr))
            prep = {
                "tools": {"anchor-bench": {"sha256": "d" * 64}},
                "parameters": {
                    "rounds": 126, "warmup": 8, "flush_mb": 32,
                    "settle_ms": 15, "gate_ramp_ms": 150, "thermal_gate_ghz": 3.70,
                },
            }
            sums = {"d/v0.dylib": "a" * 64, "d/v1.dylib": "a" * 64}
            self.assertTrue(r_checks.check_run(rdir, prepared_manifest=prep, dylib_sums=sums, require_prepared=True)["valid"])

            # Wrong rounds in normal run must trip R4.
            bad_rounds = copy.deepcopy(hdr)
            bad_rounds["rounds"] = 30
            res_bad = r_checks.check_run(rdir, prepared_manifest=prep, dylib_sums=sums, header_override=bad_rounds)
            self.assertIn("R4", res_bad["failed"])

            # Fault-blocked run with rounds=30 under allow_fault=True must trip ONLY R6.
            fb_dir = Path(tmp) / "fault-blocked"
            fb_hdr, _ = _make_clean_run(fb_dir, ["v0", "v1"], rounds=30, blocked=True)
            fb_hdr.update({"warmup": 8, "flush_mb": 32, "settle_ms": 15, "gate_ramp_ms": 150, "fault": "blocked"})
            (fb_dir / "header.json").write_text(json.dumps(fb_hdr))
            fb_res = r_checks.check_run(fb_dir, prepared_manifest=prep, dylib_sums=sums, allow_fault=True)
            self.assertEqual(fb_res["failed"], ["R6"], fb_res)

    def test_load_deltas_checks_registration_sha256_and_report_lists_provenance_problems(self):
        with tempfile.TemporaryDirectory() as tmp:
            reg = make_registration()
            deltas_path = Path(tmp) / "deltas.json"
            deltas_path.write_text(json.dumps({
                "passed": True,
                "registration_sha256": "0" * 64,
                "deltas": {},
            }))
            with self.assertRaises(ValueError):
                score.load_deltas(deltas_path, reg)
            # allow_reg_mismatch bypasses the check cleanly for dev runs
            self.assertIsInstance(score.load_deltas(deltas_path, reg, allow_reg_mismatch=True), dict)

            fake_scores = {
                "measured_dir": "/tmp/m",
                "registration_sha256": reg.sha256,
                "all_runs_valid": True,
                "provenance_problems": ["prepared MANIFEST records dirty repo(s): mlir-memory-experiments"],
                "unmeasurable_keys": [],
                "run_checks": {},
                "summaries": {},
                "cells": [],
            }
            md = report.render_primary_report(fake_scores)
            self.assertIn("Provenance Problems", md)
            self.assertIn("dirty repo(s)", md)


if __name__ == "__main__":
    unittest.main()
