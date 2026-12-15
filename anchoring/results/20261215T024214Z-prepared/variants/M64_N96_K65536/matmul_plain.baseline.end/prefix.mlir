module {
  func.func @matmul_plain(%arg0: tensor<64x65536xf32>, %arg1: tensor<65536x96xf32>, %arg2: tensor<64x96xf32>) -> tensor<64x96xf32> {
    %0 = linalg.matmul {operand_tags = ["lhs_A_64x65536", "rhs_B_65536x96", "out_C_64x96"]} ins(%arg0, %arg1 : tensor<64x65536xf32>, tensor<65536x96xf32>) outs(%arg2 : tensor<64x96xf32>) -> tensor<64x96xf32>
    return %0 : tensor<64x96xf32>
  }
}

