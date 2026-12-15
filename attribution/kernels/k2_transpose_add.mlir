// k2_transpose_add -- a linalg.transpose feeding a linalg.elementwise add.
//
// WHAT THIS ISOLATES
//   Where a transposition lives: as its own data-movement op (linalg.transpose,
//   writing an intermediate tensor) or folded into the consumer's indexing map.
//   linalg-fold-into-elementwise performs that move (Linalg/Passes.td:
//   "Fold transpose ops that feed linalg.elementwise into the elementwise op by
//   updating its indexing maps"). The memory consequences on static contiguity
//   analysis and the bufferization probe are what the registered pipelines
//   attribute. Predictions live in REGISTRATION.md, not here.
//
// SHAPES are pairwise distinct from k1_matmul_transposed and k3_elemwise_chain
// operands and static, so every op has a static weight.
//
// MUST NOT be used for: validation checks (registered corpus).

func.func @transpose_elementwise(%A: tensor<96x64xf32> loc("k2.A_96x64"),
                                 %B: tensor<64x96xf32> loc("k2.B_64x96"),
                                 %C: tensor<64x96xf32> loc("k2.C_64x96"))
    -> tensor<64x96xf32> {
  %empty = tensor.empty() : tensor<64x96xf32> loc("k2.empty")
  %At = linalg.transpose ins(%A : tensor<96x64xf32>)
                         outs(%empty : tensor<64x96xf32>) permutation = [1, 0]
                         loc("k2.transpose")
  %r = linalg.elementwise kind=#linalg.elementwise_kind<add>
         ins(%At, %B : tensor<64x96xf32>, tensor<64x96xf32>)
         outs(%C : tensor<64x96xf32>) -> tensor<64x96xf32> loc("k2.add")
  return %r : tensor<64x96xf32>
} loc("transpose_elementwise")
