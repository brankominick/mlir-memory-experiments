#loc2 = loc("lhs_At_128x64")
#loc3 = loc("rhs_B_128x96")
#loc4 = loc("out_C_64x96")
#loc5 = loc("matmul_transposed.mm")
#loc6 = loc(unknown)
#map = affine_map<(d0, d1, d2, d3, d4, d5) -> (d0, d2, d3, d5)>
#map1 = affine_map<(d0, d1, d2, d3, d4, d5) -> (d1, d2, d4, d5)>
#map2 = affine_map<(d0, d1, d2, d3, d4, d5) -> (d0, d1, d3, d4)>
module {
  func.func @matmul_transposed(%arg0: tensor<128x64xf32> loc("lhs_At_128x64"), %arg1: tensor<128x96xf32> loc("rhs_B_128x96"), %arg2: tensor<64x96xf32> loc("out_C_64x96")) -> tensor<64x96xf32> {
    %0 = tensor.empty() : tensor<4x4x16x32xf32> loc(#loc5)
    %cst = arith.constant 0.000000e+00 : f32 loc(#loc5)
    %padded = tensor.pad %arg0 low[0, 0] high[0, 0] {
    ^bb0(%arg3: index loc("matmul_transposed.mm"), %arg4: index loc("matmul_transposed.mm")):
      tensor.yield %cst : f32 loc(#loc5)
    } : tensor<128x64xf32> to tensor<128x64xf32> loc(#loc5)
    %expanded = tensor.expand_shape %padded [[0, 1], [2, 3]] output_shape [4, 32, 4, 16] : tensor<128x64xf32> into tensor<4x32x4x16xf32> loc(#loc5)
    %transposed = linalg.transpose ins(%expanded : tensor<4x32x4x16xf32>) outs(%0 : tensor<4x4x16x32xf32>) permutation = [2, 0, 3, 1]  loc(#loc5)
    %1 = tensor.empty() : tensor<4x4x24x32xf32> loc(#loc5)
    %cst_0 = arith.constant 0.000000e+00 : f32 loc(#loc5)
    %padded_1 = tensor.pad %arg1 low[0, 0] high[0, 0] {
    ^bb0(%arg3: index loc("matmul_transposed.mm"), %arg4: index loc("matmul_transposed.mm")):
      tensor.yield %cst_0 : f32 loc(#loc5)
    } : tensor<128x96xf32> to tensor<128x96xf32> loc(#loc5)
    %expanded_2 = tensor.expand_shape %padded_1 [[0, 1], [2, 3]] output_shape [4, 32, 4, 24] : tensor<128x96xf32> into tensor<4x32x4x24xf32> loc(#loc5)
    %transposed_3 = linalg.transpose ins(%expanded_2 : tensor<4x32x4x24xf32>) outs(%1 : tensor<4x4x24x32xf32>) permutation = [2, 0, 3, 1]  loc(#loc5)
    %2 = tensor.empty() : tensor<4x4x16x24xf32> loc(#loc5)
    %cst_4 = arith.constant 0.000000e+00 : f32 loc(#loc5)
    %padded_5 = tensor.pad %arg2 low[0, 0] high[0, 0] {
    ^bb0(%arg3: index loc("matmul_transposed.mm"), %arg4: index loc("matmul_transposed.mm")):
      tensor.yield %cst_4 : f32 loc(#loc5)
    } : tensor<64x96xf32> to tensor<64x96xf32> loc(#loc5)
    %expanded_6 = tensor.expand_shape %padded_5 [[0, 1], [2, 3]] output_shape [4, 16, 4, 24] : tensor<64x96xf32> into tensor<4x16x4x24xf32> loc(#loc5)
    %transposed_7 = linalg.transpose ins(%expanded_6 : tensor<4x16x4x24xf32>) outs(%2 : tensor<4x4x16x24xf32>) permutation = [0, 2, 1, 3]  loc(#loc5)
    %3 = linalg.generic {indexing_maps = [#map, #map1, #map2], iterator_types = ["parallel", "parallel", "reduction", "parallel", "parallel", "reduction"]} ins(%transposed, %transposed_3 : tensor<4x4x16x32xf32>, tensor<4x4x24x32xf32>) outs(%transposed_7 : tensor<4x4x16x24xf32>) {
    ^bb0(%in: f32 loc(unknown), %in_9: f32 loc(unknown), %out: f32 loc(unknown)):
      %6 = arith.mulf %in, %in_9 : f32 loc(#loc6)
      %7 = arith.addf %out, %6 : f32 loc(#loc6)
      linalg.yield %7 : f32 loc(#loc6)
    } -> tensor<4x4x16x24xf32> loc(#loc5)
    %4 = tensor.empty() : tensor<4x16x4x24xf32> loc(#loc5)
    %transposed_8 = linalg.transpose ins(%3 : tensor<4x4x16x24xf32>) outs(%4 : tensor<4x16x4x24xf32>) permutation = [0, 2, 1, 3]  loc(#loc5)
    %collapsed = tensor.collapse_shape %transposed_8 [[0, 1], [2, 3]] : tensor<4x16x4x24xf32> into tensor<64x96xf32> loc(#loc5)
    %extracted_slice = tensor.extract_slice %collapsed[0, 0] [64, 96] [1, 1] : tensor<64x96xf32> to tensor<64x96xf32> loc(#loc5)
    %5 = linalg.copy ins(%extracted_slice : tensor<64x96xf32>) outs(%arg2 : tensor<64x96xf32>) -> tensor<64x96xf32> loc(#loc5)
    return %5 : tensor<64x96xf32> loc(#loc7)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/k1_matmul_transposed.mlir":0:0)
#loc1 = loc("matmul_transposed")
#loc7 = loc("inputs/k1_matmul_transposed.mlir":35:3)
