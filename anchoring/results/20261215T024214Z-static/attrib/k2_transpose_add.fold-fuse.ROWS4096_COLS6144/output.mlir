#loc2 = loc("k2.A_6144x4096")
#loc3 = loc("k2.B_4096x6144")
#loc4 = loc("k2.C_4096x6144")
#map = affine_map<(d0, d1) -> (d1, d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
module {
  func.func @transpose_elementwise(%arg0: memref<6144x4096xf32> loc("k2.A_6144x4096"), %arg1: memref<4096x6144xf32> loc("k2.B_4096x6144"), %arg2: memref<4096x6144xf32> loc("k2.C_4096x6144")) -> memref<4096x6144xf32> {
    linalg.elementwise kind=#linalg.elementwise_kind<add> indexing_maps = [#map, #map1, #map1] ins(%arg0, %arg1 : memref<6144x4096xf32>, memref<4096x6144xf32>) outs(%arg2 : memref<4096x6144xf32>) loc(#loc5)
    return %arg2 : memref<4096x6144xf32> loc(#loc6)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/kernels/k2_transpose_add.ROWS4096_COLS6144.mlir":0:0)
#loc1 = loc("transpose_elementwise")
#loc5 = loc("k2.add")
#loc6 = loc("inputs/kernels/k2_transpose_add.ROWS4096_COLS6144.mlir":14:3)

