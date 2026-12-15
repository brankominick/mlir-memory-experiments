module {
  func.func private @matmul_plain(%arg0: memref<64x65536xf32>, %arg1: memref<65536x96xf32>, %arg2: memref<64x96xf32>) {
    linalg.matmul {operand_tags = ["lhs_A_64x65536", "rhs_B_65536x96", "out_C_64x96"]} ins(%arg0, %arg1 : memref<64x65536xf32>, memref<65536x96xf32>) outs(%arg2 : memref<64x96xf32>)
    return
  }
}

