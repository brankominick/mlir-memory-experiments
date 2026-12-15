#loc2 = loc("lhs_A_64x1024")
#loc3 = loc("rhs_B_1024x96")
#loc4 = loc("out_C_64x96")
module {
  func.func @matmul_plain(%arg0: memref<64x1024xf32> loc("lhs_A_64x1024"), %arg1: memref<1024x96xf32> loc("rhs_B_1024x96"), %arg2: memref<64x96xf32> loc("out_C_64x96")) -> memref<64x96xf32> {
    linalg.matmul {operand_tags = ["lhs_A_64x1024", "rhs_B_1024x96", "out_C_64x96"]} ins(%arg0, %arg1 : memref<64x1024xf32>, memref<1024x96xf32>) outs(%arg2 : memref<64x96xf32>) loc(#loc5)
    return %arg2 : memref<64x96xf32> loc(#loc6)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/kernels/matmul_plain.M64_N96_K1024.mlir":0:0)
#loc1 = loc("matmul_plain")
#loc5 = loc("matmul_plain.mm")
#loc6 = loc("inputs/kernels/matmul_plain.M64_N96_K1024.mlir":15:3)

