from __future__ import annotations

from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

import toolpaths
from .. import build

TRACE = """\
// -----// IR Dump Before Canonicalizer (canonicalize) ('builtin.module' operation) //----- //
module {
  A
}

// -----// IR Dump After Canonicalizer (canonicalize) ('builtin.module' operation) //----- //
module {
  B
}

// -----// IR Dump Before CSE (cse) ('builtin.module' operation) //----- //
module {
  B
}
// -----// IR Dump After CSE (cse) ('builtin.module' operation) //----- //
module {
  C
}
"""


class TraceTest(unittest.TestCase):
    def test_states(self):
        dumps = build.parse_dumps(TRACE)
        passes = ["canonicalize{max-iterations=10}", "cse"]
        self.assertEqual(build.state_after(dumps, passes, 0), "module {\n  A\n}\n")
        self.assertEqual(build.state_after(dumps, passes, 1), "module {\n  B\n}\n")
        self.assertEqual(build.state_after(dumps, passes, 2), "module {\n  C\n}\n")

    def test_pass_order_is_checked(self):
        with self.assertRaises(build.BuildError):
            build.state_after(build.parse_dumps(TRACE), ["cse", "canonicalize"], 1)

    def test_failed_pass_is_refused(self):
        text = TRACE.replace("After CSE (cse)", "After CSE Failed (cse)")
        with self.assertRaises(build.BuildError):
            build.state_after(build.parse_dumps(text), ["canonicalize", "cse"], 2)

    def test_unknown_header_raises(self):
        with self.assertRaises(build.BuildError):
            build.parse_dumps("// -----// IR Dump Sideways X (x) //----- //\n")


class SignatureTest(unittest.TestCase):
    def test_memref_args_no_result(self):
        text = ("module {\n  func.func private @k(%arg0: memref<96x64xf32>, %arg1: memref<64x96xf32>, "
                "%arg2: memref<64x96xf32>) {\n    return\n  }\n}\n")
        args, results, _ = build.signature(text, "k")
        self.assertEqual(args, [("memref", 96, 64), ("memref", 64, 96), ("memref", 64, 96)])
        self.assertEqual(results, [])

    def test_tensor_result(self):
        text = "func.func @k(%arg0: tensor<2x3xf32>) -> tensor<3x2xf32> attributes {x} {\n"
        args, results, _ = build.signature(text, "k")
        self.assertEqual((args, results), ([("tensor", 2, 3)], [("tensor", 3, 2)]))

    def test_two_definitions_raise(self):
        with self.assertRaises(build.BuildError):
            build.signature("func.func @k() {\nfunc.func @k() {\n", "k")


class SdkTest(unittest.TestCase):
    def test_sdk_of_the_resolved_clang(self):
        sdk = build.sdk_for(toolpaths.resolve("clang").path)
        self.assertTrue((sdk / "SDKSettings.json").is_file())

    def test_clang_outside_xcode_is_refused(self):
        with self.assertRaises(build.BuildError):
            build.sdk_for(Path("/usr/bin/clang"))


class ImageTest(unittest.TestCase):
    """Two byte-identical dylibs at different paths, with the same install name, load as two
    images. The A/A runs and B7 depend on this."""

    def test_copies_are_separate_images(self):
        clang = toolpaths.resolve("clang")
        with tempfile.TemporaryDirectory() as d:
            d = Path(d)
            (d / "k.c").write_text("int kernel_fn(int x) { return x + 1; }\n")
            subprocess.run([str(clang.path), "-shared", "-isysroot", str(build.sdk_for(clang.path)),
                            f"-Wl,-install_name,{build.INSTALL_NAME}", str(d / "k.c"), "-o", str(d / "a.dylib")],
                           check=True, capture_output=True)
            shutil.copyfile(d / "a.dylib", d / "b.dylib")
            a, b = build.image_of(d / "a.dylib", "kernel_fn"), build.image_of(d / "b.dylib", "kernel_fn")
            self.assertEqual(a, (d / "a.dylib").resolve())
            self.assertEqual(b, (d / "b.dylib").resolve())


if __name__ == "__main__":
    unittest.main()
