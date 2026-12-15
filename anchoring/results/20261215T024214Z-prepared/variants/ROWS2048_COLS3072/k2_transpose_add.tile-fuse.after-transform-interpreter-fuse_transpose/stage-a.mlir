#map = affine_map<(d0) -> (d0 * 32)>
module {
  func.func private @transpose_elementwise(%arg0: memref<3072x2048xf32>, %arg1: memref<2048x3072xf32>, %arg2: memref<2048x3072xf32>) {
    %alloc = memref.alloc() {alignment = 64 : i64} : memref<2048x3072xf32>
    linalg.transpose ins(%arg0 : memref<3072x2048xf32>) outs(%alloc : memref<2048x3072xf32>) permutation = [1, 0] 
    scf.forall (%arg3, %arg4) in (64, 96) {
      %0 = affine.apply #map(%arg3)
      %1 = affine.apply #map(%arg4)
      %2 = affine.apply #map(%arg4)
      %3 = affine.apply #map(%arg3)
      %subview = memref.subview %arg0[%2, %3] [32, 32] [1, 1] : memref<3072x2048xf32> to memref<32x32xf32, strided<[2048, 1], offset: ?>>
      %alloc_0 = memref.alloc() {alignment = 64 : i64} : memref<32x32xf32>
      linalg.transpose ins(%subview : memref<32x32xf32, strided<[2048, 1], offset: ?>>) outs(%alloc_0 : memref<32x32xf32>) permutation = [1, 0] 
      %subview_1 = memref.subview %arg1[%0, %1] [32, 32] [1, 1] : memref<2048x3072xf32> to memref<32x32xf32, strided<[3072, 1], offset: ?>>
      %subview_2 = memref.subview %arg2[%0, %1] [32, 32] [1, 1] : memref<2048x3072xf32> to memref<32x32xf32, strided<[3072, 1], offset: ?>>
      linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%alloc_0, %subview_1 : memref<32x32xf32>, memref<32x32xf32, strided<[3072, 1], offset: ?>>) outs(%subview_2 : memref<32x32xf32, strided<[3072, 1], offset: ?>>)
      %subview_3 = memref.subview %arg2[%0, %1] [32, 32] [1, 1] : memref<2048x3072xf32> to memref<32x32xf32, strided<[3072, 1], offset: ?>>
      memref.copy %subview_2, %subview_3 : memref<32x32xf32, strided<[3072, 1], offset: ?>> to memref<32x32xf32, strided<[3072, 1], offset: ?>>
    }
    return
  }
}

