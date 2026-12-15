// k2_transpose_add template - attribution/kernels/k2_transpose_add.mlir with sizes as
// parameters. Tokens: 512 768.
func.func @transpose_elementwise(%A: tensor<768x512xf32> loc("k2.A_768x512"),
                                 %B: tensor<512x768xf32> loc("k2.B_512x768"),
                                 %C: tensor<512x768xf32> loc("k2.C_512x768"))
    -> tensor<512x768xf32> {
  %empty = tensor.empty() : tensor<512x768xf32> loc("k2.empty")
  %At = linalg.transpose ins(%A : tensor<768x512xf32>)
                         outs(%empty : tensor<512x768xf32>) permutation = [1, 0]
                         loc("k2.transpose")
  %r = linalg.elementwise kind=#linalg.elementwise_kind<add>
         ins(%At, %B : tensor<512x768xf32>, tensor<512x768xf32>)
         outs(%C : tensor<512x768xf32>) -> tensor<512x768xf32> loc("k2.add")
  return %r : tensor<512x768xf32>
} loc("transpose_elementwise")
