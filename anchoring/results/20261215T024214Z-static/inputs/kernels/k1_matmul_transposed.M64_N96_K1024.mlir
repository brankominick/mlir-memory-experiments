// k1_matmul_transposed template - attribution/kernels/k1_matmul_transposed.mlir with sizes as
// parameters. Tokens: 64 96 1024.
func.func @matmul_transposed(%At: tensor<1024x64xf32> loc("lhs_At_1024x64"),
                             %B:  tensor<1024x96xf32> loc("rhs_B_1024x96"),
                             %C:  tensor<64x96xf32>  loc("out_C_64x96"))
    -> tensor<64x96xf32> {
  %0 = linalg.matmul
      indexing_maps = [affine_map<(m, n, k) -> (k, m)>,
                       affine_map<(m, n, k) -> (k, n)>,
                       affine_map<(m, n, k) -> (m, n)>]
      ins(%At, %B : tensor<1024x64xf32>, tensor<1024x96xf32>)
      outs(%C : tensor<64x96xf32>)
      {operand_tags = ["lhs_At_1024x64", "rhs_B_1024x96", "out_C_64x96"]}
      -> tensor<64x96xf32> loc("matmul_transposed.mm")
  return %0 : tensor<64x96xf32>
} loc("matmul_transposed")
