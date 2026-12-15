#loc2 = loc("k2.A_3072x2048")
#loc3 = loc("k2.B_2048x3072")
#loc4 = loc("k2.C_2048x3072")
#map = affine_map<(d0, d1) -> (d1, d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
module {
  func.func @transpose_elementwise(%arg0: memref<3072x2048xf32> loc("k2.A_3072x2048"), %arg1: memref<2048x3072xf32> loc("k2.B_2048x3072"), %arg2: memref<2048x3072xf32> loc("k2.C_2048x3072")) -> memref<2048x3072xf32> {
    linalg.elementwise kind=#linalg.elementwise_kind<add> indexing_maps = [#map, #map1, #map1] ins(%arg0, %arg1 : memref<3072x2048xf32>, memref<2048x3072xf32>) outs(%arg2 : memref<2048x3072xf32>) loc(#loc5)
    return %arg2 : memref<2048x3072xf32> loc(#loc6)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/kernels/k2_transpose_add.ROWS2048_COLS3072.mlir":0:0)
#loc1 = loc("transpose_elementwise")
#loc5 = loc("k2.add")
#loc6 = loc("inputs/kernels/k2_transpose_add.ROWS2048_COLS3072.mlir":14:3)

