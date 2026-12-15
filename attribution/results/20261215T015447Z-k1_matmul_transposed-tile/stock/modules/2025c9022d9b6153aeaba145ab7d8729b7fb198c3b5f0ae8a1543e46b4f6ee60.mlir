#loc2 = loc("lhs_At_128x64")
#loc3 = loc("rhs_B_128x96")
#loc4 = loc("out_C_64x96")
#map = affine_map<(d0, d1, d2) -> (d2, d0)>
#map1 = affine_map<(d0, d1, d2) -> (d2, d1)>
#map2 = affine_map<(d0, d1, d2) -> (d0, d1)>
module {
  func.func @matmul_transposed(%arg0: tensor<128x64xf32> loc("lhs_At_128x64"), %arg1: tensor<128x96xf32> loc("rhs_B_128x96"), %arg2: tensor<64x96xf32> loc("out_C_64x96")) -> tensor<64x96xf32> {
    %0 = linalg.matmul indexing_maps = [#map, #map1, #map2] {operand_tags = ["lhs_At_128x64", "rhs_B_128x96", "out_C_64x96"]} ins(%arg0, %arg1 : tensor<128x64xf32>, tensor<128x96xf32>) outs(%arg2 : tensor<64x96xf32>) -> tensor<64x96xf32> loc(#loc5)
    return %0 : tensor<64x96xf32> loc(#loc6)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/k1_matmul_transposed.mlir":0:0)
#loc1 = loc("matmul_transposed")
#loc5 = loc("matmul_transposed.mm")
#loc6 = loc("inputs/k1_matmul_transposed.mlir":35:3)
