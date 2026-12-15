from __future__ import annotations

import hashlib
from pathlib import Path
import subprocess
import tempfile
import unittest

import toolpaths


class SubmoduleTest(unittest.TestCase):
    def test_hw_counters_submodule_present_and_no_stale_vendor(self):
        self.assertTrue((toolpaths.DEPS_COUNTERS / "CMakeLists.txt").is_file())
        self.assertTrue((toolpaths.DEPS_COUNTERS / "include" / "hw_counters" / "counter_backend.h").is_file())
        self.assertFalse((toolpaths.ROOT / "bench" / "vendor").exists())


class Sha256Test(unittest.TestCase):
    """bench/sha256.h, through `anchor-bench selftest-sha`, against hashlib. The driver uses it to
    verify every dylib before loading it."""

    def test_against_hashlib(self):
        bench = toolpaths.resolve("anchor-bench")
        with tempfile.TemporaryDirectory() as d:
            for n in (0, 1, 55, 56, 63, 64, 65, 119, 120, 1000, 1 << 20):
                p = Path(d) / f"f{n}"
                p.write_bytes(bytes((i * 31 + 7) % 256 for i in range(n)))
                got = subprocess.run([str(bench.path), "selftest-sha", str(p)], capture_output=True, check=True)
                self.assertEqual(got.stdout.decode().strip(), hashlib.sha256(p.read_bytes()).hexdigest(), n)


if __name__ == "__main__":
    unittest.main()
