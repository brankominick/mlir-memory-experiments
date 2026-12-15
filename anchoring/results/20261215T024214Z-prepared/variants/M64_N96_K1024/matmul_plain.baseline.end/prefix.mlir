module {
  func.func @matmul_plain(%arg0: tensor<64x1024xf32>, %arg1: tensor<1024x96xf32>, %arg2: tensor<64x96xf32>) -> tensor<64x96xf32> {
    %0 = linalg.matmul {operand_tags = ["lhs_A_64x1024", "rhs_B_1024x96", "out_C_64x96"]} ins(%arg0, %arg1 : tensor<64x1024xf32>, tensor<1024x96xf32>) outs(%arg2 : tensor<64x96xf32>) -> tensor<64x96xf32>
    return %0 : tensor<64x96xf32>
  }
}

