// matmul_plain template - attribution/kernels/matmul_plain.mlir with sizes as
// parameters. Tokens: 64 96 8192.
func.func @matmul_plain(%A: tensor<64x8192xf32> loc("lhs_A_64x8192"),
                        %B: tensor<8192x96xf32> loc("rhs_B_8192x96"),
                        %C: tensor<64x96xf32> loc("out_C_64x96"))
    -> tensor<64x96xf32> {
  %0 = linalg.matmul
      indexing_maps = [affine_map<(m, n, k) -> (m, k)>,
                       affine_map<(m, n, k) -> (k, n)>,
                       affine_map<(m, n, k) -> (m, n)>]
      ins(%A, %B : tensor<64x8192xf32>, tensor<8192x96xf32>)
      outs(%C : tensor<64x96xf32>)
      {operand_tags = ["lhs_A_64x8192", "rhs_B_8192x96", "out_C_64x96"]}
      -> tensor<64x96xf32> loc("matmul_plain.mm")
  return %0 : tensor<64x96xf32>
} loc("matmul_plain")
