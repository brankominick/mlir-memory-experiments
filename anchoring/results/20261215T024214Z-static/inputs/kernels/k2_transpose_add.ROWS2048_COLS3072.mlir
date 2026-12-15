// k2_transpose_add template - attribution/kernels/k2_transpose_add.mlir with sizes as
// parameters. Tokens: 2048 3072.
func.func @transpose_elementwise(%A: tensor<3072x2048xf32> loc("k2.A_3072x2048"),
                                 %B: tensor<2048x3072xf32> loc("k2.B_2048x3072"),
                                 %C: tensor<2048x3072xf32> loc("k2.C_2048x3072"))
    -> tensor<2048x3072xf32> {
  %empty = tensor.empty() : tensor<2048x3072xf32> loc("k2.empty")
  %At = linalg.transpose ins(%A : tensor<3072x2048xf32>)
                         outs(%empty : tensor<2048x3072xf32>) permutation = [1, 0]
                         loc("k2.transpose")
  %r = linalg.elementwise kind=#linalg.elementwise_kind<add>
         ins(%At, %B : tensor<2048x3072xf32>, tensor<2048x3072xf32>)
         outs(%C : tensor<2048x3072xf32>) -> tensor<2048x3072xf32> loc("k2.add")
  return %r : tensor<2048x3072xf32>
} loc("transpose_elementwise")
