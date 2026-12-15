from __future__ import annotations

import unittest

from .. import signal_rule as s


def state(nc, ib, alloc, status="ok"):
    return {"summary": {"noncontig_volume": nc, "intermediate_bytes": ib},
            "probe_result": {"status": status, "num_buffer_alloc": alloc}}


def record(argument, before, after, pipeline=None):
    return {"pass": {"argument": argument, "pipeline": pipeline or argument}, "before": before, "after": after}


RECORDS = [
    record("canonicalize", state(10, 100, 1), state(10, 100, 1)),
    record("transform-interpreter", state(10, 100, 1), state(16, 20, 2),
           "transform-interpreter{ debug-payload-root-tag= entry-point=fuse_transpose}"),
    record("cse", state(16, 20, 2), state(16, 20, 2)),
    record("one-shot-bufferize", state(16, 20, 2), state(0, 0, 0)),
]


class BoundaryTest(unittest.TestCase):
    def test_before_after_end(self):
        self.assertEqual(s.boundary_value(RECORDS, "before:transform-interpreter:fuse_transpose"), (10, 100, 1))
        self.assertEqual(s.boundary_value(RECORDS, "after:transform-interpreter:fuse_transpose"), (16, 20, 2))
        self.assertEqual(s.boundary_value(RECORDS, "end"), (16, 20, 2))

    def test_end_needs_the_final_bufferization(self):
        with self.assertRaises(s.SignalError):
            s.boundary_value(RECORDS[:-1], "end")

    def test_failed_probe_raises(self):
        recs = [record("cse", state(1, 1, 1, status="failed"), state(1, 1, 1))]
        with self.assertRaises(s.SignalError):
            s.boundary_value(recs, "before:cse")

    def test_missing_key_raises(self):
        with self.assertRaises(s.SignalError):
            s.boundary_value(RECORDS, "after:transform-interpreter:tile_add")


class VoteTest(unittest.TestCase):
    def test_vote(self):
        d = s.span_deltas((10, 100, 1), (16, 20, 2))
        self.assertEqual(d, (6, -80, 1))
        self.assertEqual(s.vote(d), 1)
        self.assertEqual(s.direction(s.vote(d)), "slower")
        self.assertEqual(s.direction(s.vote((0, -5, 1))), "null")

    def test_step_signs(self):
        self.assertEqual(s.step_signs(RECORDS[1]), ("+", "-", "+"))
        self.assertEqual(s.step_signs(RECORDS[0]), ("0", "0", "0"))


if __name__ == "__main__":
    unittest.main()
