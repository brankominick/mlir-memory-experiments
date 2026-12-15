#map = affine_map<(d0, d1, d2) -> (d2, d0)>
#map1 = affine_map<(d0, d1, d2) -> (d2, d1)>
#map2 = affine_map<(d0, d1, d2) -> (d0, d1)>
module {
  func.func private @matmul_transposed(%arg0: memref<65536x64xf32>, %arg1: memref<65536x96xf32>, %arg2: memref<64x96xf32>) {
    linalg.matmul indexing_maps = [#map, #map1, #map2] {operand_tags = ["lhs_At_65536x64", "rhs_B_65536x96", "out_C_64x96"]} ins(%arg0, %arg1 : memref<65536x64xf32>, memref<65536x96xf32>) outs(%arg2 : memref<64x96xf32>)
    return
  }
}

