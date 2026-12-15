#loc2 = loc("lhs_At_128x64")
#loc3 = loc("rhs_B_128x96")
#loc4 = loc("out_C_64x96")
#loc6 = loc(unknown)
#map = affine_map<(d0, d1, d2, d3, d4, d5) -> (d0, d2, d3, d5)>
#map1 = affine_map<(d0, d1, d2, d3, d4, d5) -> (d1, d2, d4, d5)>
#map2 = affine_map<(d0, d1, d2, d3, d4, d5) -> (d0, d1, d3, d4)>
module {
  func.func @matmul_transposed(%arg0: tensor<128x64xf32> loc("lhs_At_128x64"), %arg1: tensor<128x96xf32> loc("rhs_B_128x96"), %arg2: tensor<64x96xf32> loc("out_C_64x96")) -> tensor<64x96xf32> {
    %0 = tensor.empty() : tensor<4x4x16x32xf32> loc(#loc5)
    %pack = linalg.pack %arg0 outer_dims_perm = [1, 0] inner_dims_pos = [1, 0] inner_tiles = [16, 32] into %0 : tensor<128x64xf32> -> tensor<4x4x16x32xf32> loc(#loc5)
    %1 = tensor.empty() : tensor<4x4x24x32xf32> loc(#loc5)
    %pack_0 = linalg.pack %arg1 outer_dims_perm = [1, 0] inner_dims_pos = [1, 0] inner_tiles = [24, 32] into %1 : tensor<128x96xf32> -> tensor<4x4x24x32xf32> loc(#loc5)
    %2 = tensor.empty() : tensor<4x4x16x24xf32> loc(#loc5)
    %pack_1 = linalg.pack %arg2 inner_dims_pos = [0, 1] inner_tiles = [16, 24] into %2 : tensor<64x96xf32> -> tensor<4x4x16x24xf32> loc(#loc5)
    %3 = linalg.generic {indexing_maps = [#map, #map1, #map2], iterator_types = ["parallel", "parallel", "reduction", "parallel", "parallel", "reduction"]} ins(%pack, %pack_0 : tensor<4x4x16x32xf32>, tensor<4x4x24x32xf32>) outs(%pack_1 : tensor<4x4x16x24xf32>) {
    ^bb0(%in: f32 loc(unknown), %in_2: f32 loc(unknown), %out: f32 loc(unknown)):
      %4 = arith.mulf %in, %in_2 : f32 loc(#loc6)
      %5 = arith.addf %out, %4 : f32 loc(#loc6)
      linalg.yield %5 : f32 loc(#loc6)
    } -> tensor<4x4x16x24xf32> loc(#loc5)
    %unpack = linalg.unpack %3 inner_dims_pos = [0, 1] inner_tiles = [16, 24] into %arg2 : tensor<4x4x16x24xf32> -> tensor<64x96xf32> loc(#loc5)
    return %unpack : tensor<64x96xf32> loc(#loc7)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/k1_matmul_transposed.mlir":0:0)
#loc1 = loc("matmul_transposed")
#loc5 = loc("matmul_transposed.mm")
#loc7 = loc("inputs/k1_matmul_transposed.mlir":35:3)
