// k2_transpose_add template - attribution/kernels/k2_transpose_add.mlir with sizes as
// parameters. Tokens: 64 96.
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
