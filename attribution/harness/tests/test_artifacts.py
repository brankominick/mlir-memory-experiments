"""The IR-dump reader, pass keys, pipeline rendering, and the corpus reader."""

from __future__ import annotations

import json
from pathlib import Path
import tempfile
import unittest

from .. import artifacts as a, inputs

DUMPS = """\
// -----// IR Dump Before Canonicalizer (canonicalize) ('func.func' operation: @f) //----- //
module {
  func.func @f() {

    return
  }
}

// -----// IR Dump After Canonicalizer (canonicalize) ('func.func' operation: @f) //----- //
module {
}
#loc = loc("x")


// -----// IR Dump After OneShotBufferizePass Failed (one-shot-bufferize) ('builtin.module' operation) //----- //
module {
}

"""


class Dumps(unittest.TestCase):
    def test_headers_and_bodies(self):
        d = a.parse_dumps(DUMPS)
        self.assertEqual([(x.when, x.name, x.argument, x.op, x.symbol, x.failed) for x in d],
                         [("Before", "Canonicalizer", "canonicalize", "func.func", "f", False),
                          ("After", "Canonicalizer", "canonicalize", "func.func", "f", False),
                          ("After", "OneShotBufferizePass", "one-shot-bufferize", "builtin.module", None, True)])
        self.assertEqual(d[0].module, "module {\n  func.func @f() {\n\n    return\n  }\n}\n")
        self.assertEqual(d[1].module, 'module {\n}\n#loc = loc("x")\n')

    def test_text_before_the_first_dump_raises(self):
        with self.assertRaises(a.ArtifactError):
            a.parse_dumps("warning: x\n" + DUMPS)

    def test_dump_without_module_scope_raises(self):
        with self.assertRaises(a.ArtifactError):
            a.parse_dumps("// -----// IR Dump After CSE (cse) //----- //\nmodule {}\n")

    def test_empty(self):
        self.assertEqual(a.parse_dumps(""), [])


class PassKey(unittest.TestCase):
    def rec(self, argument, pipeline):
        return {"pass": {"argument": argument, "pipeline": pipeline}}

    def test_plain_pass(self):
        self.assertEqual(a.pass_key(self.rec("linalg-fold-into-elementwise", "linalg-fold-into-elementwise")),
                         "linalg-fold-into-elementwise")

    def test_interpreter(self):
        p = "transform-interpreter{ debug-payload-root-tag= disable-expensive-checks=false entry-point=lower_packs}"
        self.assertEqual(a.pass_key(self.rec("transform-interpreter", p)), "transform-interpreter:lower_packs")
        self.assertEqual(a.pass_key(self.rec("transform-interpreter", "transform-interpreter{entry-point=x}")),
                         "transform-interpreter:x")

    def test_interpreter_without_entry_point_raises(self):
        with self.assertRaises(a.ArtifactError):
            a.pass_key(self.rec("transform-interpreter", "transform-interpreter{debug-payload-root-tag=}"))


class Render(unittest.TestCase):
    def test_fills_both_placeholders_and_keeps_pass_options(self):
        t = "builtin.module(transform-preload-library{transform-library-paths={TRANSFORM_LIB}},x{a=1,2},{BUFFERIZE})\n"
        self.assertEqual(inputs.render(t, "obz{k=v}", "inputs/lib.mlir"),
                         "builtin.module(transform-preload-library{transform-library-paths=inputs/lib.mlir},x{a=1,2},obz{k=v})")

    def test_unknown_placeholder_raises(self):
        with self.assertRaises(inputs.InputError):
            inputs.render("builtin.module({BUFFERISE})", "b", None)

    def test_library_placeholder_needs_a_library(self):
        with self.assertRaises(inputs.InputError):
            inputs.render("builtin.module(p{x={TRANSFORM_LIB}})", "b", None)

    def test_every_pipeline_renders(self):
        for p in sorted(inputs.PIPELINES.glob("*.pipeline")):
            with self.subTest(pipeline=p.name):
                out = inputs.render(p.read_text(), "BUF", "LIB")
                self.assertNotRegex(out, r"\{[A-Z_]+\}")


class Corpus(unittest.TestCase):
    def test_real_corpus(self):
        layout, combos = inputs.load_corpus()
        self.assertEqual(layout, "identity")
        self.assertEqual(len(combos), 6)
        self.assertEqual([v.kernel.name for v in inputs.validation_kernels(combos)],
                         ["matmul_plain.mlir", "two_funcs.mlir"])

    def test_keys_are_closed_world(self):
        data = json.loads(inputs.CORPUS.read_text())
        for broken in ({**data, "arm": "identity"}, {k: v for k, v in data.items() if k != "layout"},
                       {**data, "combos": [{**data["combos"][0], "extra": 1}]}):
            with tempfile.TemporaryDirectory() as tmp, self.subTest(keys=sorted(broken)):
                p = Path(tmp) / "corpus.json"
                p.write_text(json.dumps(broken))
                with self.assertRaises(inputs.InputError):
                    inputs.load_corpus(p)


if __name__ == "__main__":
    unittest.main()
