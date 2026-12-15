#loc2 = loc("k3.A_5120x3072")
#loc3 = loc("k3.B_3072x5120")
#loc4 = loc("k3.C_3072x5120")
#loc5 = loc("k3.D_3072x5120")
#loc7 = loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":16:8)
#loc8 = loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":16:17)
#loc9 = loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":24:17)
#loc10 = loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":24:26)
#map = affine_map<(d0, d1) -> (d1, d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
module {
  func.func @elementwise_chain(%arg0: memref<5120x3072xf32> loc("k3.A_5120x3072"), %arg1: memref<3072x5120xf32> loc("k3.B_3072x5120"), %arg2: memref<3072x5120xf32> loc("k3.C_3072x5120"), %arg3: memref<3072x5120xf32> loc("k3.D_3072x5120")) -> memref<3072x5120xf32> {
    %alloc = memref.alloc() {alignment = 64 : i64} : memref<3072x5120xf32> loc(#loc6)
    linalg.generic {indexing_maps = [#map, #map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%arg0, %arg1, %arg2 : memref<5120x3072xf32>, memref<3072x5120xf32>, memref<3072x5120xf32>) outs(%alloc : memref<3072x5120xf32>) {
    ^bb0(%in: f32 loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":16:8), %in_0: f32 loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":16:17), %in_1: f32 loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":24:17), %out: f32 loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":24:26)):
      %0 = arith.addf %in, %in_0 : f32 loc(#loc11)
      %1 = arith.mulf %0, %in_1 : f32 loc(#loc12)
      linalg.yield %1 : f32 loc(#loc6)
    } loc(#loc6)
    return %alloc : memref<3072x5120xf32> loc(#loc13)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":0:0)
#loc1 = loc("elementwise_chain")
#loc6 = loc("k3.stage2_mul")
#loc11 = loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":17:10)
#loc12 = loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":25:10)
#loc13 = loc("inputs/kernels/k3_elemwise_chain.ROWS3072_COLS5120.mlir":28:3)

