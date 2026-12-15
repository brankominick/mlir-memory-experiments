module {
  func.func private @matmul_plain(%arg0: memref<64x8192xf32>, %arg1: memref<8192x96xf32>, %arg2: memref<64x96xf32>) {
    linalg.matmul {operand_tags = ["lhs_A_64x8192", "rhs_B_8192x96", "out_C_64x96"]} ins(%arg0, %arg1 : memref<64x8192xf32>, memref<8192x96xf32>) outs(%arg2 : memref<64x96xf32>)
    return
  }
}

