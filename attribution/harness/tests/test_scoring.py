"""Scoring registered cells against records, on synthetic records."""

from __future__ import annotations

import json
from pathlib import Path
import tempfile
import unittest

from .. import artifacts, checks, inputs, registration as R, report


def record(seq, argument, noncontig, probe=None, entry=None, before="ok", after="ok"):
    pipeline = f"transform-interpreter{{entry-point={entry}}}" if entry else argument
    summary = {"noncontig_volume": 100, "contig_volume": 0, "invariant_volume": 0, "linalg_tensor_ops": 1}
    side = lambda status: {"summary": summary, "probe_result": {"status": status, "num_buffer_alloc": 2,
                                                                "num_tensor_out_of_place": 0}}
    return {"pass": {"argument": argument, "name": argument, "pipeline": pipeline}, "anchor": {"op": "builtin.module"},
            "seq": seq, "status": "ok", "ir_changed": True, "before": side(before), "after": side(after),
            "delta": {"summary": {"noncontig_volume": noncontig},
                      "probe_result": None if probe is None else {"num_buffer_alloc": probe[0],
                                                                  "num_tensor_out_of_place": probe[1]}}}


def section(*rows):
    return R.Section("c", "k", "p", "2026-10-04", tuple(
        R.Row(key, {"noncontig_volume": a, "num_buffer_alloc": b, "num_tensor_out_of_place": c}, "")
        for key, a, b, c in rows))


class Sign(unittest.TestCase):
    def test_sign(self):
        self.assertEqual([report.sign(v) for v in (-7, 0, 3)], ["-", "0", "+"])


class Score(unittest.TestCase):
    def test_hits_misses_and_not_measurable(self):
        recs = [record(0, "cse", 0, (0, 0)),
                record(1, "transform-interpreter", -5, None, entry="lower_packs", after="failed"),
                record(2, "linalg-fold-into-elementwise", 0, (-1, 0))]
        s = report.score(recs, section(("transform-interpreter:lower_packs", "-", "n/a", "0"),
                                       ("linalg-fold-into-elementwise", "+", "-", "0")))
        self.assertEqual(s["errors"], [])
        got = [[(c["predicted"], c["measured"], c["value"], c["hit"]) for c in row["cells"]] for row in s["rows"]]
        self.assertEqual(got, [[("-", "-", -5, True), ("n/a", "n/a", None, True), ("0", "n/a", None, False)],
                               [("+", "0", 0, False), ("-", "-", -1, True), ("0", "0", 0, True)]])
        self.assertEqual(s["rows"][0]["probe_status"], {"before": "ok", "after": "failed"})
        self.assertEqual([(e["pass"], e["seq"]) for e in s["exploratory"]], [("cse", 0)])

    def test_registered_pass_must_appear_exactly_once(self):
        recs = [record(0, "cse", 0, (0, 0)), record(1, "cse", 0, (0, 0))]
        s = report.score(recs, section(("cse", "0", "0", "0"), ("canonicalize", "0", "0", "0")))
        self.assertEqual(s["errors"], ["cse: 2 records, expected exactly 1",
                                       "canonicalize: 0 records, expected exactly 1"])
        self.assertEqual(s["rows"], [])

    def test_tally(self):
        recs = [record(0, "cse", 0, (1, 0)),
                record(1, "transform-interpreter", -5, None, entry="lower_packs", after="failed")]
        s = report.score(recs, section(("cse", "0", "0", "0"),
                                       ("transform-interpreter:lower_packs", "-", "n/a", "n/a")))
        t = report._tally([{"score": s}])
        self.assertEqual(t["num_buffer_alloc"]["directional_hits"], 0)
        self.assertEqual(t["num_buffer_alloc"]["directional_cells"], 1)
        self.assertEqual(t["num_buffer_alloc"]["na_hits"], 1)
        self.assertEqual(t["num_buffer_alloc"]["na_cells"], 1)
        self.assertEqual(t["all"]["directional_hits"], 3)
        self.assertEqual(t["all"]["directional_cells"], 4)
        self.assertEqual(t["all"]["na_hits"], 2)
        self.assertEqual(t["all"]["na_cells"], 2)
        self.assertEqual(t["all"]["hits"], 5)
        self.assertEqual(t["all"]["cells"], 6)

    def test_check_crash_verdict_is_error_not_fail(self):
        # Passing None forces checks to raise AttributeError; verdict must be ERROR, not FAIL.
        results = checks.run_all(None)
        self.assertTrue(all(r.verdict == "ERROR" for r in results))
        self.assertFalse(checks.clean(results))

    def test_report_rejects_dirty_repo_and_records_provenance(self):
        reg = R.load()
        _, combos = inputs.load_corpus()
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            rd = root / "20261207T000000Z-validation-matmul_plain"
            rd.mkdir()
            (rd / artifacts.MANIFEST).write_text(json.dumps({
                "kind": "validation",
                "fault": "",
                "layout": "identity",
                "probe_pipeline": "one-shot-bufferize{}",
                "registration": {"source": "attribution/registration/REGISTRATION.md", "sha256": reg.sha256},
                "pin": {"options_yaml": "abc", "toolpaths": "abc"},
                "repos": {"mlir-memory-experiments": {"commit": "deadbeef", "dirty": True}},
                "tools": {"attrib-opt": {"path": "/bin/attrib-opt", "sha256": "0" * 64}},
            }))
            (rd / artifacts.CHECKS).write_text(json.dumps({
                "clean": True,
                "results": [
                    {"check": name, "verdict": "PASS", "control": {"tripped": True}}
                    for name in checks.CHECKS
                ],
            }))
            out = report.write(root, "20261207T000000Z", [rd], reg, combos)
            self.assertFalse(out["valid"])
            doc = json.loads((root / f"{out['file']}.json").read_text())
            self.assertIn("pin", doc["provenance"])
            self.assertIn("repos", doc["provenance"])
            self.assertTrue(any("dirty git working tree" in p for p in doc["problems"]))


class Ordering(unittest.TestCase):
    def test_pairs_and_comparison(self):
        _, combos = inputs.load_corpus()
        scored = []
        for c in combos:
            recs = [record(i, key, 0, (-1 if key == "linalg-fold-into-elementwise" else 0, 0))
                    for i, key in enumerate(c.registered)]
            if c.id.startswith("k1"):
                continue
            sec = section(*[(k, "0", "0", "0") for k in c.registered])
            scored.append({"combo": c.id, "score": report.score(recs, sec), "records": recs})
        out = report.ordering(scored, combos)
        self.assertEqual([o["pair"] for o in out], [
            ["k2_transpose_add-fold-fuse", "k2_transpose_add-fuse-fold"],
            ["k3_elemwise_chain-fold-fuse", "k3_elemwise_chain-fuse-fold"],
        ])
        self.assertTrue(all(o["same_cumulative_delta"] and o["same_end_state"] for o in out))
        # a different summed delta in one order is reported as a difference
        scored[0]["score"]["rows"][0]["cells"][1]["value"] = -2
        self.assertFalse(report.ordering(scored, combos)[0]["same_cumulative_delta"])


if __name__ == "__main__":
    unittest.main()
