#loc2 = loc("k2.A_768x512")
#loc3 = loc("k2.B_512x768")
#loc4 = loc("k2.C_512x768")
#map = affine_map<(d0) -> (d0 * 32)>
module {
  func.func @transpose_elementwise(%arg0: memref<768x512xf32> loc("k2.A_768x512"), %arg1: memref<512x768xf32> loc("k2.B_512x768"), %arg2: memref<512x768xf32> loc("k2.C_512x768")) -> memref<512x768xf32> {
    %alloc = memref.alloc() {alignment = 64 : i64} : memref<512x768xf32> loc(#loc5)
    linalg.transpose ins(%arg0 : memref<768x512xf32>) outs(%alloc : memref<512x768xf32>) permutation = [1, 0]  loc(#loc6)
    scf.forall (%arg3, %arg4) in (16, 24) {
      %0 = affine.apply #map(%arg3) loc(#loc7)
      %1 = affine.apply #map(%arg4) loc(#loc7)
      %subview = memref.subview %alloc[%0, %1] [32, 32] [1, 1] : memref<512x768xf32> to memref<32x32xf32, strided<[768, 1], offset: ?>> loc(#loc7)
      %subview_0 = memref.subview %arg1[%0, %1] [32, 32] [1, 1] : memref<512x768xf32> to memref<32x32xf32, strided<[768, 1], offset: ?>> loc(#loc7)
      %subview_1 = memref.subview %arg2[%0, %1] [32, 32] [1, 1] : memref<512x768xf32> to memref<32x32xf32, strided<[768, 1], offset: ?>> loc(#loc7)
      linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%subview, %subview_0 : memref<32x32xf32, strided<[768, 1], offset: ?>>, memref<32x32xf32, strided<[768, 1], offset: ?>>) outs(%subview_1 : memref<32x32xf32, strided<[768, 1], offset: ?>>) loc(#loc7)
      %subview_2 = memref.subview %arg2[%0, %1] [32, 32] [1, 1] : memref<512x768xf32> to memref<32x32xf32, strided<[768, 1], offset: ?>> loc(#loc7)
      memref.copy %subview_1, %subview_2 : memref<32x32xf32, strided<[768, 1], offset: ?>> to memref<32x32xf32, strided<[768, 1], offset: ?>> loc(#loc7)
    } loc(#loc7)
    return %arg2 : memref<512x768xf32> loc(#loc8)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/kernels/k2_transpose_add.ROWS512_COLS768.mlir":0:0)
#loc1 = loc("transpose_elementwise")
#loc5 = loc("k2.empty")
#loc6 = loc("k2.transpose")
#loc7 = loc("k2.add")
#loc8 = loc("inputs/kernels/k2_transpose_add.ROWS512_COLS768.mlir":14:3)

