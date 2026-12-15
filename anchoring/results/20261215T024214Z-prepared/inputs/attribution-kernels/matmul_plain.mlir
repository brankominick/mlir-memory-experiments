// matmul_plain.mlir - contiguous-LHS reference partner of k1_matmul_transposed.mlir
//
// Hold M, N, K fixed so that single difference between this file and matmul_transposed.mlir 
// is the LHS operand's indexing map (and, consequently, the LHS operand's shape)

func.func @matmul_plain(%A: tensor<64x128xf32> loc("lhs_A_64x128"),
                        %B: tensor<128x96xf32> loc("rhs_B_128x96"),
                        %C: tensor<64x96xf32>  loc("out_C_64x96"))
    -> tensor<64x96xf32> {
  %0 = linalg.matmul
      indexing_maps = [affine_map<(m, n, k) -> (m, k)>,
                       affine_map<(m, n, k) -> (k, n)>,
                       affine_map<(m, n, k) -> (m, n)>]
      ins(%A, %B : tensor<64x128xf32>, tensor<128x96xf32>)
      outs(%C : tensor<64x96xf32>)
      {operand_tags = ["lhs_A_64x128", "rhs_B_128x96", "out_C_64x96"]}
      -> tensor<64x96xf32> loc("matmul_plain.mm")
  return %0 : tensor<64x96xf32>
} loc("matmul_plain")