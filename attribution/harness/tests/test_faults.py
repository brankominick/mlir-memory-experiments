"""The fault table covers exactly the faults attrib-opt implements, each on a validation kernel.

attrib-opt reads --attrib-fault as a free string and ignores values it does not know, so a
fault added to the C++ without a table entry would never be exercised. This test reads the
instrument source as text (no import) to keep the two in step.
"""

from __future__ import annotations

import re
import unittest

import toolpaths
from .. import checks, inputs

SOURCE = toolpaths.DEPS_INSTRUMENT / "src/lib/MemoryAttribution.cpp"


class FaultTable(unittest.TestCase):
    def test_table_equals_the_faults_in_the_instrument(self):
        implemented = set(re.findall(r'config\.fault\s*[!=]=\s*"([^"]+)"', SOURCE.read_text()))
        self.assertEqual(implemented, set(checks.FAULTS))

    def test_designated_checks_and_kernels(self):
        _, combos = inputs.load_corpus()
        validation = {v.kernel.name for v in inputs.validation_kernels(combos)}
        for name, (check, kernel) in checks.FAULTS.items():
            with self.subTest(fault=name):
                self.assertIn(check, checks.CHECKS)
                self.assertIn(kernel, validation)
        for name, (check, kernel, _) in checks.CONFIG_CONTROLS.items():
            with self.subTest(control=name):
                self.assertIn(check, checks.CHECKS)
                self.assertIn(kernel, validation)

    def test_every_check_has_a_negative_control(self):
        self.assertEqual(set(checks.CONTROLS), set(checks.CHECKS))
        self.assertEqual(set(checks.TITLES), set(checks.CHECKS))


if __name__ == "__main__":
    unittest.main()
