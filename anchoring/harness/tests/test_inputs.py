from __future__ import annotations

import json
from pathlib import Path
import tempfile
import unittest

from .. import inputs

BUF = "one-shot-bufferize{bufferize-function-boundaries}"


class TemplateTest(unittest.TestCase):
    def test_label_keeps_key_order(self):
        self.assertEqual(inputs.size_label({"M": 64, "N": 96, "K": 128}), "M64_N96_K128")
        self.assertEqual(inputs.size_label({"ROWS": 64, "COLS": 96}), "ROWS64_COLS96")

    def test_instantiate(self):
        self.assertEqual(inputs.instantiate("tensor<@M@x@K@xf32>", {"M": 2, "K": 3}), "tensor<2x3xf32>")

    def test_missing_token_value_raises(self):
        with self.assertRaises(inputs.InputError):
            inputs.instantiate("@M@ @K@", {"M": 2})

    def test_unused_size_key_raises(self):
        with self.assertRaises(inputs.InputError):
            inputs.instantiate("@M@", {"M": 2, "K": 3})


class PipelineTest(unittest.TestCase):
    P = f"builtin.module(canonicalize,cse,transform-preload-library{{transform-library-paths={{a.mlir}}}}," \
        f"transform-interpreter{{entry-point=tile_add}},transform-interpreter{{entry-point=fuse}},canonicalize,{BUF})"

    def passes(self):
        return inputs.module_passes(self.P)

    def test_split_respects_braces(self):
        self.assertEqual(inputs.split_top("a{x=1,y=2},b(c,d),e"), ["a{x=1,y=2}", "b(c,d)", "e"])

    def test_unbalanced_raises(self):
        with self.assertRaises(inputs.InputError):
            inputs.split_top("a{x")

    def test_pass_keys(self):
        self.assertEqual([inputs.pass_key(p) for p in self.passes()],
                         ["canonicalize", "cse", "transform-preload-library", "transform-interpreter:tile_add",
                          "transform-interpreter:fuse", "canonicalize", "one-shot-bufferize"])

    def test_before_after_end(self):
        ps = self.passes()
        self.assertEqual(inputs.prefix_length(ps, BUF, "before:transform-interpreter:tile_add"), 3)
        self.assertEqual(inputs.prefix_length(ps, BUF, "after:transform-interpreter:tile_add"), 4)
        self.assertEqual(inputs.prefix_length(ps, BUF, "end"), 6)

    def test_ambiguous_key_raises(self):
        with self.assertRaises(inputs.InputError):
            inputs.prefix_length(self.passes(), BUF, "after:canonicalize")

    def test_unknown_key_raises(self):
        with self.assertRaises(inputs.InputError):
            inputs.prefix_length(self.passes(), BUF, "after:cse2")

    def test_must_end_with_the_bufferization(self):
        with self.assertRaises(inputs.InputError):
            inputs.prefix_length(self.passes()[:-1], BUF, "end")

    def test_unknown_placeholder_raises(self):
        with self.assertRaises(inputs.InputError):
            inputs.render("builtin.module({NOPE})", BUF, None)

    def test_library_belongs_to_the_pipelines_experiment(self):
        p = inputs.ROOT / "attribution/pipelines/pack.pipeline"
        self.assertEqual(inputs.library_for(p), inputs.ROOT / "attribution/transforms/library.mlir")


class CorpusTest(unittest.TestCase):
    def test_real_inputs_plan(self):
        plans = inputs.plan_manifests(inputs.load_corpus(), inputs.load_kernels())
        self.assertEqual(
            {p.name: len(p.variants) for p in plans},
            {"k1_matmul_transposed": 6, "k2_transpose_add": 9, "k3_elemwise_chain": 2},
        )
        self.assertEqual(len({v.variant_id() for p in plans for v in p.variants}), 17)

    def test_unexpected_span_key_raises(self):
        data = json.loads(inputs.CORPUS.read_text())
        data["spans"][0]["predicted"] = "faster"
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "corpus.json"
            path.write_text(json.dumps(data))
            with self.assertRaises(inputs.InputError):
                inputs.load_corpus(path)

    def test_unknown_cross_reference_raises(self):
        data = json.loads(inputs.CORPUS.read_text())
        data["spans"][0]["identical_to"] = "no-such-span"
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "corpus.json"
            path.write_text(json.dumps(data))
            with self.assertRaises(inputs.InputError):
                inputs.load_corpus(path)

    def test_completion_has_one_bufferize_first(self):
        stages = inputs.load_completion()
        self.assertEqual(stages["stage_a_bufferize"][0], inputs.BUFFERIZE)


if __name__ == "__main__":
    unittest.main()
