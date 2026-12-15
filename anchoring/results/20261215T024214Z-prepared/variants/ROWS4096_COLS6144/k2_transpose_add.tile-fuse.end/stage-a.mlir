#map = affine_map<(d0) -> (d0 * 32)>
module {
  func.func private @transpose_elementwise(%arg0: memref<6144x4096xf32>, %arg1: memref<4096x6144xf32>, %arg2: memref<4096x6144xf32>) {
    scf.forall (%arg3, %arg4) in (128, 192) {
      %0 = affine.apply #map(%arg3)
      %1 = affine.apply #map(%arg4)
      %subview = memref.subview %arg0[%1, %0] [32, 32] [1, 1] : memref<6144x4096xf32> to memref<32x32xf32, strided<[4096, 1], offset: ?>>
      %alloc = memref.alloc() {alignment = 64 : i64} : memref<32x32xf32>
      linalg.transpose ins(%subview : memref<32x32xf32, strided<[4096, 1], offset: ?>>) outs(%alloc : memref<32x32xf32>) permutation = [1, 0] 
      %subview_0 = memref.subview %arg1[%0, %1] [32, 32] [1, 1] : memref<4096x6144xf32> to memref<32x32xf32, strided<[6144, 1], offset: ?>>
      %subview_1 = memref.subview %arg2[%0, %1] [32, 32] [1, 1] : memref<4096x6144xf32> to memref<32x32xf32, strided<[6144, 1], offset: ?>>
      linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%alloc, %subview_0 : memref<32x32xf32>, memref<32x32xf32, strided<[6144, 1], offset: ?>>) outs(%subview_1 : memref<32x32xf32, strided<[6144, 1], offset: ?>>)
      %subview_2 = memref.subview %arg2[%0, %1] [32, 32] [1, 1] : memref<4096x6144xf32> to memref<32x32xf32, strided<[6144, 1], offset: ?>>
      memref.copy %subview_1, %subview_2 : memref<32x32xf32, strided<[6144, 1], offset: ?>> to memref<32x32xf32, strided<[6144, 1], offset: ?>>
    }
    return
  }
}

