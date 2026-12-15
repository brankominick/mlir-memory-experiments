#map = affine_map<(d0, d1, d2, d3, d4, d5) -> (d0, d2, d3, d5)>
#map1 = affine_map<(d0, d1, d2, d3, d4, d5) -> (d1, d2, d4, d5)>
#map2 = affine_map<(d0, d1, d2, d3, d4, d5) -> (d0, d1, d3, d4)>
module {
  func.func @matmul_transposed(%arg0: tensor<65536x64xf32>, %arg1: tensor<65536x96xf32>, %arg2: tensor<64x96xf32>) -> tensor<64x96xf32> {
    %0 = tensor.empty() : tensor<4x2048x16x32xf32>
    %expanded = tensor.expand_shape %arg0 [[0, 1], [2, 3]] output_shape [2048, 32, 4, 16] : tensor<65536x64xf32> into tensor<2048x32x4x16xf32>
    %transposed = linalg.transpose ins(%expanded : tensor<2048x32x4x16xf32>) outs(%0 : tensor<4x2048x16x32xf32>) permutation = [2, 0, 3, 1] 
    %1 = tensor.empty() : tensor<4x2048x24x32xf32>
    %expanded_0 = tensor.expand_shape %arg1 [[0, 1], [2, 3]] output_shape [2048, 32, 4, 24] : tensor<65536x96xf32> into tensor<2048x32x4x24xf32>
    %transposed_1 = linalg.transpose ins(%expanded_0 : tensor<2048x32x4x24xf32>) outs(%1 : tensor<4x2048x24x32xf32>) permutation = [2, 0, 3, 1] 
    %2 = tensor.empty() : tensor<4x4x16x24xf32>
    %expanded_2 = tensor.expand_shape %arg2 [[0, 1], [2, 3]] output_shape [4, 16, 4, 24] : tensor<64x96xf32> into tensor<4x16x4x24xf32>
    %transposed_3 = linalg.transpose ins(%expanded_2 : tensor<4x16x4x24xf32>) outs(%2 : tensor<4x4x16x24xf32>) permutation = [0, 2, 1, 3] 
    %3 = linalg.generic {indexing_maps = [#map, #map1, #map2], iterator_types = ["parallel", "parallel", "reduction", "parallel", "parallel", "reduction"]} ins(%transposed, %transposed_1 : tensor<4x2048x16x32xf32>, tensor<4x2048x24x32xf32>) outs(%transposed_3 : tensor<4x4x16x24xf32>) {
    ^bb0(%in: f32, %in_5: f32, %out: f32):
      %6 = arith.mulf %in, %in_5 : f32
      %7 = arith.addf %out, %6 : f32
      linalg.yield %7 : f32
    } -> tensor<4x4x16x24xf32>
    %4 = tensor.empty() : tensor<4x16x4x24xf32>
    %transposed_4 = linalg.transpose ins(%3 : tensor<4x4x16x24xf32>) outs(%4 : tensor<4x16x4x24xf32>) permutation = [0, 2, 1, 3] 
    %collapsed = tensor.collapse_shape %transposed_4 [[0, 1], [2, 3]] : tensor<4x16x4x24xf32> into tensor<64x96xf32>
    %5 = linalg.copy ins(%collapsed : tensor<64x96xf32>) outs(%arg2 : tensor<64x96xf32>) -> tensor<64x96xf32>
    return %5 : tensor<64x96xf32>
  }
}

