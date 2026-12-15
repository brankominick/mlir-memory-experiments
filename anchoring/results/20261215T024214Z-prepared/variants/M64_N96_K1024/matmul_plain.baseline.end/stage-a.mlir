module {
  func.func private @matmul_plain(%arg0: memref<64x1024xf32>, %arg1: memref<1024x96xf32>, %arg2: memref<64x96xf32>) {
    linalg.matmul {operand_tags = ["lhs_A_64x1024", "rhs_B_1024x96", "out_C_64x96"]} ins(%arg0, %arg1 : memref<64x1024xf32>, memref<1024x96xf32>) outs(%arg2 : memref<64x96xf32>)
    return
  }
}

