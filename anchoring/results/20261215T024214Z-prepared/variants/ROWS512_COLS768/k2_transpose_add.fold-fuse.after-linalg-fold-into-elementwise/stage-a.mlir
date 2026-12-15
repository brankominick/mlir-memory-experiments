#map = affine_map<(d0, d1) -> (d1, d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
module {
  func.func private @transpose_elementwise(%arg0: memref<768x512xf32>, %arg1: memref<512x768xf32>, %arg2: memref<512x768xf32>) {
    linalg.elementwise kind=#linalg.elementwise_kind<add> indexing_maps = [#map, #map1, #map1] ins(%arg0, %arg1 : memref<768x512xf32>, memref<512x768xf32>) outs(%arg2 : memref<512x768xf32>)
    return
  }
}

