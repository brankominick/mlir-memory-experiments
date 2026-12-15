"""The registration reader and the gate, on the verbatim registration and on edited copies of it."""

from __future__ import annotations

import dataclasses
import hashlib
import unittest

from .. import inputs, registration as R


def _reg(text: str) -> R.Registration:
    return R.Registration(inputs.REGISTRATION, hashlib.sha256(text.encode()).hexdigest(), R.parse(text))


class VerbatimRegistration(unittest.TestCase):
    def setUp(self):
        self.text = inputs.REGISTRATION.read_text()
        self.reg = R.load()
        self.layout, self.combos = inputs.load_corpus()

    def test_hash_is_the_registered_one(self):
        self.assertEqual(self.reg.sha256, R.SHA256)

    def test_sections_follow_the_corpus(self):
        self.assertEqual(list(self.reg.sections), [c.id for c in self.combos])

    def test_cells(self):
        k1 = self.reg.sections["k1_matmul_transposed-pack"]
        self.assertEqual((k1.kernel_ref, k1.pipeline_ref, k1.registered_on),
                         ("kernels/k1_matmul_transposed.mlir", "pipelines/pack.pipeline", "2026-10-04"))
        self.assertEqual([(r.pass_key, r.cells["noncontig_volume"], r.cells["num_buffer_alloc"],
                           r.cells["num_tensor_out_of_place"]) for r in k1.rows],
                         [("linalg-block-pack-matmul", "-", "n/a", "n/a"),
                          ("transform-interpreter:lower_packs", "+", "n/a", "n/a"),
                          ("transform-interpreter:lower_unpacks", "0", "n/a", "n/a")])
        k2 = self.reg.sections["k2_transpose_add-fold-fuse"].rows[0]
        self.assertEqual(k2.cells, {"noncontig_volume": "0", "num_buffer_alloc": "-", "num_tensor_out_of_place": "0"})
        self.assertTrue(k2.reasoning.startswith("The strided read moves"))
        self.assertEqual(sum(len(s.rows) for s in self.reg.sections.values()), 12)

    def test_gate_is_clear(self):
        self.assertEqual(R.gate(self.reg, self.layout, self.combos), [])

    def _problems(self, old: str, new: str, count: int = 1) -> list[str]:
        self.assertEqual(self.text.count(old), count, old)
        return R.gate(_reg(self.text.replace(old, new)), self.layout, self.combos)

    def test_any_edit_changes_the_hash(self):
        problems = self._problems("Confidence high.", "Confidence  high.", count=self.text.count("Confidence high."))
        self.assertTrue(any("is not the registered" in p for p in problems))

    def test_missing_date(self):
        problems = self._problems("## k1_matmul_transposed-tile\n\n`kernels/k1_matmul_transposed.mlir` × `pipelines/tile.pipeline`\n\nRegistered: 2026-10-04",
                                  "## k1_matmul_transposed-tile\n\n`kernels/k1_matmul_transposed.mlir` × `pipelines/tile.pipeline`\n\nRegistered:")
        self.assertTrue(any(p.startswith("k1_matmul_transposed-tile: no YYYY-MM-DD date") for p in problems))

    def test_cell_values(self):
        row = "| transform-interpreter:tile_matmul | 0 | 0 | 0 |"
        for bad in ("?", "", "+1", "n/a"):        # n/a is allowed for the probe measures only
            with self.subTest(cell=bad):
                problems = self._problems(row, f"| transform-interpreter:tile_matmul | {bad} | 0 | 0 |")
                self.assertTrue(any("k1_matmul_transposed-tile transform-interpreter:tile_matmul: Δ noncontig_volume cell" in p
                                    for p in problems), problems)

    def test_rows_must_equal_the_corpus_passes_in_order(self):
        reg = self.reg
        s = reg.sections["k3_elemwise_chain-fold-fuse"]
        swapped = dataclasses.replace(s, rows=tuple(reversed(s.rows)))
        problems = R.gate(dataclasses.replace(reg, sections={**reg.sections, "k3_elemwise_chain-fold-fuse": swapped}),
                          self.layout, self.combos)
        self.assertTrue(any(p.startswith("k3_elemwise_chain-fold-fuse: registration rows") for p in problems))

    def test_sections_are_closed_world(self):
        reg = self.reg
        extra = dataclasses.replace(reg.sections["k1_matmul_transposed-tile"], id="k9")
        sections = {k: v for k, v in reg.sections.items() if k != "k1_matmul_transposed-tile"} | {"k9": extra}
        problems = R.gate(dataclasses.replace(reg, sections=sections), self.layout, self.combos)
        self.assertIn("combination 'k1_matmul_transposed-tile' has no registration section", problems)
        self.assertIn("registration section 'k9' is not in the corpus", problems)

    def test_layout_must_be_the_registered_one(self):
        self.assertIn("corpus layout 'default'; the registration's probe uses 'identity'",
                      R.gate(self.reg, "default", self.combos))


class ParserFailures(unittest.TestCase):
    HEAD = "| " + " | ".join(R.COLUMNS) + " |\n|---|---|---|---|---|\n"

    def test_wrong_cell_count(self):
        with self.assertRaises(R.RegistrationError):
            R.parse("## x\n\n" + self.HEAD + "| p | 0 | 0 | 0 |\n")

    def test_wrong_header(self):
        with self.assertRaises(R.RegistrationError):
            R.parse("## x\n\n| pass | a | b | c | reasoning |\n")

    def test_duplicate_section_and_row(self):
        with self.assertRaises(R.RegistrationError):
            R.parse("## x\n\n## x\n")
        with self.assertRaises(R.RegistrationError):
            R.parse("## x\n\n" + self.HEAD + "| p | 0 | 0 | 0 | r |\n| p | 0 | 0 | 0 | r |\n")

    def test_unrecognised_line_in_a_section(self):
        with self.assertRaises(R.RegistrationError):
            R.parse("## x\n\nsomething else\n")

    def test_preamble_is_not_parsed(self):
        self.assertEqual(R.parse("anything | at all\n## x\n"), {"x": R.Section("x", None, None, None, ())})


if __name__ == "__main__":
    unittest.main()
