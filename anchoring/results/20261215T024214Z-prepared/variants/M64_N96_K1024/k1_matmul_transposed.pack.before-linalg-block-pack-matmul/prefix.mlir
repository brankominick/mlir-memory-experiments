#map = affine_map<(d0, d1, d2) -> (d2, d0)>
#map1 = affine_map<(d0, d1, d2) -> (d2, d1)>
#map2 = affine_map<(d0, d1, d2) -> (d0, d1)>
module {
  func.func @matmul_transposed(%arg0: tensor<1024x64xf32>, %arg1: tensor<1024x96xf32>, %arg2: tensor<64x96xf32>) -> tensor<64x96xf32> {
    %0 = linalg.matmul indexing_maps = [#map, #map1, #map2] {operand_tags = ["lhs_At_1024x64", "rhs_B_1024x96", "out_C_64x96"]} ins(%arg0, %arg1 : tensor<1024x64xf32>, tensor<1024x96xf32>) outs(%arg2 : tensor<64x96xf32>) -> tensor<64x96xf32>
    return %0 : tensor<64x96xf32>
  }
}

