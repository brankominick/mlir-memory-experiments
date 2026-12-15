#loc2 = loc("k3.A_2560x1536")
#loc3 = loc("k3.B_1536x2560")
#loc4 = loc("k3.C_1536x2560")
#loc5 = loc("k3.D_1536x2560")
#loc7 = loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":16:8)
#loc8 = loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":16:17)
#loc9 = loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":24:17)
#loc10 = loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":24:26)
#map = affine_map<(d0, d1) -> (d1, d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
module {
  func.func @elementwise_chain(%arg0: memref<2560x1536xf32> loc("k3.A_2560x1536"), %arg1: memref<1536x2560xf32> loc("k3.B_1536x2560"), %arg2: memref<1536x2560xf32> loc("k3.C_1536x2560"), %arg3: memref<1536x2560xf32> loc("k3.D_1536x2560")) -> memref<1536x2560xf32> {
    %alloc = memref.alloc() {alignment = 64 : i64} : memref<1536x2560xf32> loc(#loc6)
    linalg.generic {indexing_maps = [#map, #map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%arg0, %arg1, %arg2 : memref<2560x1536xf32>, memref<1536x2560xf32>, memref<1536x2560xf32>) outs(%alloc : memref<1536x2560xf32>) {
    ^bb0(%in: f32 loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":16:8), %in_0: f32 loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":16:17), %in_1: f32 loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":24:17), %out: f32 loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":24:26)):
      %0 = arith.addf %in, %in_0 : f32 loc(#loc11)
      %1 = arith.mulf %0, %in_1 : f32 loc(#loc12)
      linalg.yield %1 : f32 loc(#loc6)
    } loc(#loc6)
    return %alloc : memref<1536x2560xf32> loc(#loc13)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":0:0)
#loc1 = loc("elementwise_chain")
#loc6 = loc("k3.stage2_mul")
#loc11 = loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":17:10)
#loc12 = loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":25:10)
#loc13 = loc("inputs/kernels/k3_elemwise_chain.ROWS1536_COLS2560.mlir":28:3)

