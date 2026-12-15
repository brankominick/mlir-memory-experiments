from __future__ import annotations

import dataclasses
import hashlib
import json
from pathlib import Path
import unittest

from .. import inputs, registration as r


def build_valid_registration_text() -> str:
    """Build a complete, internally consistent REGISTRATION.md matching the live corpus/configs."""
    corpus = inputs.load_corpus()
    kernels = inputs.load_kernels()
    llvm_pipelines = inputs.load_llvm_pipelines()
    p = r.PROTOCOL
    lines = [
        "# Hardware Anchoring — Pre-Registration (Test Fixture)",
        "",
        "## parameters",
        "",
        "- rounds: 126",
        "- warmup: 8",
        "- band_ghz: 3.589,4.050",
        f"- thermal_gate_ghz: {p['thermal_gate_ghz']}",
        f"- gate_ramp_ms: {p['gate_ramp_ms']}",
        f"- gate_max_wait_round_s: {p['gate_max_wait_round_s']}",
        f"- gate_max_wait_run_s: {p['gate_max_wait_run_s']}",
        f"- flush_mb: {p['flush_mb']}",
        f"- settle_ms: {p['settle_ms']}",
        f"- r3_min_call_ns: {p['r3_min_call_ns']}",
        f"- r3_min_ghz: {p['r3_min_ghz']}",
        f"- r3_max_excluded: {p['r3_max_excluded']}",
        f"- r7_max_timeouts: {p['r7_max_timeouts']}",
        f"- r2_minflt_zero_frac: {p['r2_minflt_zero_frac']}",
        f"- min_measurable_l1d_misses: {p['min_measurable_l1d_misses']}",
        f"- aa_order_band: {json.dumps(list(p['aa_order_band']))}",
        f"- reps_per_sample: {json.dumps(p['reps_per_sample'])}",
        f"- delta_formula: {p['delta_formula']}",
        '- delta: {"M64_N96_K128/primary/l1d_ld_miss": 0.0717}',
        f"- primary_opt_passes: {llvm_pipelines[corpus.registered_llvm_pipeline]['opt_passes']}",
        f"- signal_rule: {r.SIGNAL_RULE}",
        f"- decision_rule: {r.DECISION_RULE}",
        "",
        "## tile-fuse-ordering",
        "",
        "| step | Δ noncontig_volume | Δ intermediate_bytes | Δ num_buffer_alloc |",
        "|---|---|---|---|",
        "| tile-fuse:tile_add | 0 | 0 | 0 |",
        "| tile-fuse:fuse_transpose | 0 | - | - |",
        "| fuse-tile:fuse_transpose | 0 | 0 | 0 |",
        "| fuse-tile:tile_add | 0 | 0 | 0 |",
        "",
    ]
    for span in corpus.spans:
        ref, meas = span.reference, span.measured
        if ref.pipeline_ref == meas.pipeline_ref:
            ref_line = f"Reference: {ref.kernel} {ref.boundary}; measured: {meas.kernel} {meas.boundary} ({meas.pipeline_ref})."
        else:
            ref_line = (
                f"Reference: {ref.kernel} {ref.boundary} ({ref.pipeline_ref}); "
                f"measured: {meas.kernel} {meas.boundary} ({meas.pipeline_ref})."
            )
        if not span.scored:
            ref_line = f"Unscored. {ref_line}"
        lines += [
            f"## {span.id}",
            "",
            ref_line,
            "",
            "| size | runtime | l1d_ld_miss | reasoning |",
            "|---|---|---|---|",
        ]
        for sz in kernels[ref.kernel].sizes:
            lbl = inputs.size_label(sz)
            reason = "All in L1." if span.scored else "Unscored companion span."
            lines.append(f"| {lbl} | null | null | {reason} |")
        lines.append("")

    sig_sha = hashlib.sha256((Path(r.__file__).parent / "signal_rule.py").read_bytes()).hexdigest()
    stats_sha = hashlib.sha256((Path(r.__file__).parent / "stats.py").read_bytes()).hexdigest()
    lines += [
        "## signal-rule",
        "",
        f"signal_rule.py sha256: {sig_sha}",
        f"stats.py sha256: {stats_sha}",
        "",
        "| span | size | Δ noncontig_volume | Δ intermediate_bytes | Δ num_buffer_alloc | vote | runtime | l1d_ld_miss |",
        "|---|---|---|---|---|---|---|---|",
    ]
    for span in corpus.spans:
        for sz in kernels[span.reference.kernel].sizes:
            lbl = inputs.size_label(sz)
            if span.id == "k1_matmul_transposed-pack" and lbl == "M64_N96_K128":
                lines.append(f"| {span.id} | {lbl} | -1,552,384 | +131,072 | +4 | +1 | slower | slower |")
            else:
                lines.append(f"| {span.id} | {lbl} | 0 | 0 | 0 | 0 | null | null |")
    return "\n".join(lines) + "\n"


def make_registration(text: str | None = None) -> r.Registration:
    raw = build_valid_registration_text() if text is None else text
    reg = r.Registration(inputs.REGISTRATION, hashlib.sha256(raw.encode()).hexdigest(), raw)
    for k, v in r.parse(raw).items():
        setattr(reg, k, v)
    return reg


def _gate(reg: r.Registration, expected_sha256: str | None = None):
    layout = json.loads(inputs.ATTRIBUTION_CORPUS.read_text())["layout"]
    return r.gate(
        reg, inputs.load_corpus(), inputs.load_kernels(), inputs.load_llvm_pipelines(),
        layout, expected_sha256=reg.sha256 if expected_sha256 is None else expected_sha256,
    )


def _mutated(base_text: str, old: str, new: str) -> r.Registration:
    assert base_text.count(old) == 1, old
    return make_registration(base_text.replace(old, new))


class GateTest(unittest.TestCase):
    def setUp(self):
        self.base_text = build_valid_registration_text()
        self.base_reg = make_registration(self.base_text)

    def test_on_disk_registration_parses_cleanly(self):
        disk_reg = r.load()
        self.assertEqual(disk_reg.parameters["decision_rule"], r.DECISION_RULE)
        self.assertEqual(disk_reg.parameters["signal_rule"], r.SIGNAL_RULE)
        self.assertEqual([s.id for s in disk_reg.spans], [s.id for s in inputs.load_corpus().spans])

    def test_valid_registration_is_clear(self):
        problems, questions = _gate(self.base_reg)
        self.assertEqual(problems, [])
        self.assertEqual(len(questions), 1)
        self.assertIn("defers", questions[0])

    def test_parameters(self):
        self.assertEqual((self.base_reg.parameters["rounds"], self.base_reg.parameters["warmup"]), ("126", "8"))
        self.assertEqual(r.delta_for(self.base_reg, "M64_N96_K128", "primary", "l1d_ld_miss"), 0.0717)
        self.assertIsNone(r.delta_for(self.base_reg, "ROWS64_COLS96", "primary", "wall_ns"))

    def test_one_pipeline_names_both_endpoints(self):
        sec = next(s for s in self.base_reg.spans if s.id == "k2_transpose_add-tile-fuse.cleanup")
        self.assertEqual(sec.reference[2], "anchoring/pipelines/tile-fuse.pipeline")
        self.assertTrue(sec.unscored_note)

    def assertTrips(self, reg: r.Registration, fragment: str, *, expected_sha256: str | None = None):
        problems, _ = _gate(reg, expected_sha256=expected_sha256)
        self.assertTrue(any(fragment in p for p in problems), problems)

    def test_edited_registration_trips_hash(self):
        edited = make_registration(self.base_text.replace("All in L1.", "All in L1!", 1))
        self.assertTrips(edited, "REGISTRATION.md sha256", expected_sha256=self.base_reg.sha256)

    def test_unknown_direction_trips(self):
        self.assertTrips(
            _mutated(
                self.base_text,
                "## k1_matmul_transposed-tile\n\n"
                "Reference: k1_matmul_transposed before:transform-interpreter:tile_matmul; "
                "measured: k1_matmul_transposed after:transform-interpreter:tile_matmul "
                "(attribution/pipelines/tile.pipeline).\n\n"
                "| size | runtime | l1d_ld_miss | reasoning |\n|---|---|---|---|\n"
                "| M64_N96_K128 | null | null | All in L1. |",
                "## k1_matmul_transposed-tile\n\n"
                "Reference: k1_matmul_transposed before:transform-interpreter:tile_matmul; "
                "measured: k1_matmul_transposed after:transform-interpreter:tile_matmul "
                "(attribution/pipelines/tile.pipeline).\n\n"
                "| size | runtime | l1d_ld_miss | reasoning |\n|---|---|---|---|\n"
                "| M64_N96_K128 | none | null | All in L1. |",
            ),
            "is not one of",
        )

    def test_wrong_endpoint_trips(self):
        self.assertTrips(
            _mutated(
                self.base_text,
                "measured: k1_matmul_transposed end (attribution/pipelines/pack.pipeline)",
                "measured: k1_matmul_transposed end (attribution/pipelines/tile.pipeline)",
            ),
            "k1_matmul_transposed-pack measured",
        )

    def test_inconsistent_vote_trips(self):
        self.assertTrips(
            _mutated(
                self.base_text,
                "| k1_matmul_transposed-pack | M64_N96_K128 | -1,552,384 | +131,072 | +4 | +1 |",
                "| k1_matmul_transposed-pack | M64_N96_K128 | -1,552,384 | +131,072 | +4 | +3 |",
            ),
            "sum of signs",
        )

    def test_changed_decision_rule_trips(self):
        self.assertTrips(_mutated(self.base_text, "(10,000 resamples", "(1,000 resamples"), "decision_rule")

    def test_changed_protocol_param_trips(self):
        self.assertTrips(_mutated(self.base_text, "- thermal_gate_ghz: 3.7", "- thermal_gate_ghz: 3.6"), "thermal_gate_ghz")
        self.assertTrips(_mutated(self.base_text, "- flush_mb: 32", "- flush_mb: 16"), "flush_mb")

    def test_scored_span_marked_unscored_trips(self):
        self.assertTrips(
            _mutated(
                self.base_text,
                "Reference: k1_matmul_transposed before:transform-interpreter:tile_matmul;",
                "Unscored. Reference: k1_matmul_transposed before:transform-interpreter:tile_matmul;",
            ),
            "k1_matmul_transposed-tile: the registration and the corpus disagree",
        )

    def test_wrong_signal_rule_hash_trips(self):
        sig_sha = hashlib.sha256((Path(r.__file__).parent / "signal_rule.py").read_bytes()).hexdigest()
        self.assertTrips(
            _mutated(self.base_text, f"signal_rule.py sha256: {sig_sha}", f"signal_rule.py sha256: {'0' * 64}"),
            "signal_rule.py sha256",
        )


class SignalRuleTableTest(unittest.TestCase):
    def test_vote_and_direction(self):
        self.assertEqual(r.direction(0), "null")
        self.assertEqual(r.direction(1), "slower")
        self.assertEqual(r.direction(-2), "faster")

    def test_every_row_parsed(self):
        reg = make_registration()
        self.assertEqual(len(reg.signal_rows), 40)
        row = reg.signal_rows[0]
        self.assertEqual(
            (row.span, row.size, row.deltas, row.vote),
            ("k1_matmul_transposed-pack", "M64_N96_K128", (-1552384, 131072, 4), 1),
        )


if __name__ == "__main__":
    unittest.main()
