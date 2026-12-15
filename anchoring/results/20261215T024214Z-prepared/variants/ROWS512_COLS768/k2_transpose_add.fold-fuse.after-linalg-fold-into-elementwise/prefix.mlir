#map = affine_map<(d0, d1) -> (d1, d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
module {
  func.func @transpose_elementwise(%arg0: tensor<768x512xf32>, %arg1: tensor<512x768xf32>, %arg2: tensor<512x768xf32>) -> tensor<512x768xf32> {
    %0 = linalg.elementwise kind=#linalg.elementwise_kind<add> indexing_maps = [#map, #map1, #map1] ins(%arg0, %arg1 : tensor<768x512xf32>, tensor<512x768xf32>) outs(%arg2 : tensor<512x768xf32>) -> tensor<512x768xf32>
    return %0 : tensor<512x768xf32>
  }
}

