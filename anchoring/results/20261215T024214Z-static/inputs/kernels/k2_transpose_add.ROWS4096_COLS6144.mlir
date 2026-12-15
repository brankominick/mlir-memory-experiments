// k2_transpose_add template - attribution/kernels/k2_transpose_add.mlir with sizes as
// parameters. Tokens: 4096 6144.
func.func @transpose_elementwise(%A: tensor<6144x4096xf32> loc("k2.A_6144x4096"),
                                 %B: tensor<4096x6144xf32> loc("k2.B_4096x6144"),
                                 %C: tensor<4096x6144xf32> loc("k2.C_4096x6144"))
    -> tensor<4096x6144xf32> {
  %empty = tensor.empty() : tensor<4096x6144xf32> loc("k2.empty")
  %At = linalg.transpose ins(%A : tensor<6144x4096xf32>)
                         outs(%empty : tensor<4096x6144xf32>) permutation = [1, 0]
                         loc("k2.transpose")
  %r = linalg.elementwise kind=#linalg.elementwise_kind<add>
         ins(%At, %B : tensor<4096x6144xf32>, tensor<4096x6144xf32>)
         outs(%C : tensor<4096x6144xf32>) -> tensor<4096x6144xf32> loc("k2.add")
  return %r : tensor<4096x6144xf32>
} loc("transpose_elementwise")
