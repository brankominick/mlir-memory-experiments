#map = affine_map<(d0, d1) -> (d1, d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
module {
  func.func private @elementwise_chain(%arg0: memref<2560x1536xf32>, %arg1: memref<1536x2560xf32>, %arg2: memref<1536x2560xf32>, %arg3: memref<1536x2560xf32>) {
    %alloc = memref.alloc() {alignment = 64 : i64} : memref<1536x2560xf32>
    linalg.generic {indexing_maps = [#map, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%arg0, %arg1 : memref<2560x1536xf32>, memref<1536x2560xf32>) outs(%alloc : memref<1536x2560xf32>) {
    ^bb0(%in: f32, %in_0: f32, %out: f32):
      %0 = arith.addf %in, %in_0 : f32
      linalg.yield %0 : f32
    }
    linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%alloc, %arg2 : memref<1536x2560xf32>, memref<1536x2560xf32>) outs(%arg3 : memref<1536x2560xf32>) {
    ^bb0(%in: f32, %in_0: f32, %out: f32):
      %0 = arith.mulf %in, %in_0 : f32
      linalg.yield %0 : f32
    }
    memref.dealloc %alloc : memref<1536x2560xf32>
    return
  }
}

