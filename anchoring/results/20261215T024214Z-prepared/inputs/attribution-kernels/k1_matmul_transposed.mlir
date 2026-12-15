// k1_matmul_transposed -- transposed-LHS matrix multiplication kernel.
//
// WHAT THIS ISOLATES
//   Exactly one operand's access pattern flips from contiguous to non-contiguous
//   relative to matmul_plain.mlir. M, N, K, element type, operand roles, and op
//   count are unchanged, so the SODA-OPT op-count baseline (2*M*N*K = 1,572,864)
//   is identical to matmul_plain while static contiguity analysis flips LHS.
//
// WHICH OPERAND TO TRANSPOSE
//   Plain RHS (m,n,k)->(k,n) over 128x96 is already strided (coeff(k) = 96).
//   Transposing LHS (m,n,k)->(k,m) over 128x64 flips LHS from contiguous
//   (coeff(k) = 1) to non-contiguous (coeff(k) = 64).
//
// STATIC PREDICTIONS (assumed_layout = row-major-identity, innermost dim = k = d2)
//   operand 0  LHS  (k, m)  over 128x64 : offset = 64*k + m ; coeff(k) = 64 -> non-contiguous
//   operand 1  RHS  (k, n)  over 128x96 : offset = 96*k + n ; coeff(k) = 96 -> non-contiguous
//   operand 2  OUT  (m, n)  over 64x96  : offset = 96*m + n ; coeff(k) =  0 -> invariant
//
// The transpose is carried directly in linalg.matmul's indexing_maps attribute
// so no separate linalg.transpose op can fold away before bufferization.
// Operand shapes (128x64, 128x96, 64x96) are pairwise distinct.

func.func @matmul_transposed(%At: tensor<128x64xf32> loc("lhs_At_128x64"),
                             %B:  tensor<128x96xf32> loc("rhs_B_128x96"),
                             %C:  tensor<64x96xf32>  loc("out_C_64x96"))
    -> tensor<64x96xf32> {
  %0 = linalg.matmul
      indexing_maps = [affine_map<(m, n, k) -> (k, m)>,
                       affine_map<(m, n, k) -> (k, n)>,
                       affine_map<(m, n, k) -> (m, n)>]
      ins(%At, %B : tensor<128x64xf32>, tensor<128x96xf32>)
      outs(%C : tensor<64x96xf32>)
      {operand_tags = ["lhs_At_128x64", "rhs_B_128x96", "out_C_64x96"]}
      -> tensor<64x96xf32> loc("matmul_transposed.mm")
  return %0 : tensor<64x96xf32>
} loc("matmul_transposed")
