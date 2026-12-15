#map = affine_map<(d0, d1) -> (d1, d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
module {
  func.func @elementwise_chain(%arg0: tensor<5120x3072xf32>, %arg1: tensor<3072x5120xf32>, %arg2: tensor<3072x5120xf32>, %arg3: tensor<3072x5120xf32>) -> tensor<3072x5120xf32> {
    %0 = tensor.empty() : tensor<3072x5120xf32>
    %1 = linalg.generic {indexing_maps = [#map, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%arg0, %arg1 : tensor<5120x3072xf32>, tensor<3072x5120xf32>) outs(%0 : tensor<3072x5120xf32>) {
    ^bb0(%in: f32, %in_0: f32, %out: f32):
      %3 = arith.addf %in, %in_0 : f32
      linalg.yield %3 : f32
    } -> tensor<3072x5120xf32>
    %2 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%1, %arg2 : tensor<3072x5120xf32>, tensor<3072x5120xf32>) outs(%arg3 : tensor<3072x5120xf32>) {
    ^bb0(%in: f32, %in_0: f32, %out: f32):
      %3 = arith.mulf %in, %in_0 : f32
      linalg.yield %3 : f32
    } -> tensor<3072x5120xf32>
    return %2 : tensor<3072x5120xf32>
  }
}

