#loc2 = loc("lhs_A_64x65536")
#loc3 = loc("rhs_B_65536x96")
#loc4 = loc("out_C_64x96")
module {
  func.func @matmul_plain(%arg0: memref<64x65536xf32> loc("lhs_A_64x65536"), %arg1: memref<65536x96xf32> loc("rhs_B_65536x96"), %arg2: memref<64x96xf32> loc("out_C_64x96")) -> memref<64x96xf32> {
    linalg.matmul {operand_tags = ["lhs_A_64x65536", "rhs_B_65536x96", "out_C_64x96"]} ins(%arg0, %arg1 : memref<64x65536xf32>, memref<65536x96xf32>) outs(%arg2 : memref<64x96xf32>) loc(#loc5)
    return %arg2 : memref<64x96xf32> loc(#loc6)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/kernels/matmul_plain.M64_N96_K65536.mlir":0:0)
#loc1 = loc("matmul_plain")
#loc5 = loc("matmul_plain.mm")
#loc6 = loc("inputs/kernels/matmul_plain.M64_N96_K65536.mlir":15:3)

