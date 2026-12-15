#loc2 = loc("lhs_A_64x128")
#loc3 = loc("rhs_B_128x96")
#loc4 = loc("out_C_64x96")
module {
  func.func @matmul_plain(%arg0: tensor<64x128xf32> loc("lhs_A_64x128"), %arg1: tensor<128x96xf32> loc("rhs_B_128x96"), %arg2: tensor<64x96xf32> loc("out_C_64x96")) -> tensor<64x96xf32> {
    %0 = linalg.matmul {operand_tags = ["lhs_A_64x128", "rhs_B_128x96", "out_C_64x96"]} ins(%arg0, %arg1 : tensor<64x128xf32>, tensor<128x96xf32>) outs(%arg2 : tensor<64x96xf32>) -> tensor<64x96xf32> loc(#loc5)
    return %0 : tensor<64x96xf32> loc(#loc6)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/matmul_plain.mlir":0:0)
#loc1 = loc("matmul_plain")
#loc5 = loc("matmul_plain.mm")
#loc6 = loc("inputs/matmul_plain.mlir":18:3)
