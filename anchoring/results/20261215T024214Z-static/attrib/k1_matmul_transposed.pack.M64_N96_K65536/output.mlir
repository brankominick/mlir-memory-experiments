#loc2 = loc("lhs_At_65536x64")
#loc3 = loc("rhs_B_65536x96")
#loc4 = loc("out_C_64x96")
#loc6 = loc(unknown)
#map = affine_map<(d0, d1, d2, d3, d4, d5) -> (d0, d2, d3, d5)>
#map1 = affine_map<(d0, d1, d2, d3, d4, d5) -> (d1, d2, d4, d5)>
#map2 = affine_map<(d0, d1, d2, d3, d4, d5) -> (d0, d1, d3, d4)>
module {
  func.func @matmul_transposed(%arg0: memref<65536x64xf32> loc("lhs_At_65536x64"), %arg1: memref<65536x96xf32> loc("rhs_B_65536x96"), %arg2: memref<64x96xf32> loc("out_C_64x96")) -> memref<64x96xf32> {
    %alloc = memref.alloc() {alignment = 64 : i64} : memref<4x2048x16x32xf32> loc(#loc5)
    %expand_shape = memref.expand_shape %arg0 [[0, 1], [2, 3]] output_shape [2048, 32, 4, 16] : memref<65536x64xf32> into memref<2048x32x4x16xf32> loc(#loc5)
    linalg.transpose ins(%expand_shape : memref<2048x32x4x16xf32>) outs(%alloc : memref<4x2048x16x32xf32>) permutation = [2, 0, 3, 1]  loc(#loc5)
    %alloc_0 = memref.alloc() {alignment = 64 : i64} : memref<4x2048x24x32xf32> loc(#loc5)
    %expand_shape_1 = memref.expand_shape %arg1 [[0, 1], [2, 3]] output_shape [2048, 32, 4, 24] : memref<65536x96xf32> into memref<2048x32x4x24xf32> loc(#loc5)
    linalg.transpose ins(%expand_shape_1 : memref<2048x32x4x24xf32>) outs(%alloc_0 : memref<4x2048x24x32xf32>) permutation = [2, 0, 3, 1]  loc(#loc5)
    %alloc_2 = memref.alloc() {alignment = 64 : i64} : memref<4x4x16x24xf32> loc(#loc5)
    %expand_shape_3 = memref.expand_shape %arg2 [[0, 1], [2, 3]] output_shape [4, 16, 4, 24] : memref<64x96xf32> into memref<4x16x4x24xf32> loc(#loc5)
    linalg.transpose ins(%expand_shape_3 : memref<4x16x4x24xf32>) outs(%alloc_2 : memref<4x4x16x24xf32>) permutation = [0, 2, 1, 3]  loc(#loc5)
    linalg.generic {indexing_maps = [#map, #map1, #map2], iterator_types = ["parallel", "parallel", "reduction", "parallel", "parallel", "reduction"]} ins(%alloc, %alloc_0 : memref<4x2048x16x32xf32>, memref<4x2048x24x32xf32>) outs(%alloc_2 : memref<4x4x16x24xf32>) {
    ^bb0(%in: f32 loc(unknown), %in_5: f32 loc(unknown), %out: f32 loc(unknown)):
      %0 = arith.mulf %in, %in_5 : f32 loc(#loc6)
      %1 = arith.addf %out, %0 : f32 loc(#loc6)
      linalg.yield %1 : f32 loc(#loc6)
    } loc(#loc5)
    %alloc_4 = memref.alloc() {alignment = 64 : i64} : memref<4x16x4x24xf32> loc(#loc5)
    linalg.transpose ins(%alloc_2 : memref<4x4x16x24xf32>) outs(%alloc_4 : memref<4x16x4x24xf32>) permutation = [0, 2, 1, 3]  loc(#loc5)
    %collapse_shape = memref.collapse_shape %alloc_4 [[0, 1], [2, 3]] : memref<4x16x4x24xf32> into memref<64x96xf32> loc(#loc5)
    linalg.copy ins(%collapse_shape : memref<64x96xf32>) outs(%arg2 : memref<64x96xf32>) loc(#loc5)
    return %arg2 : memref<64x96xf32> loc(#loc7)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/kernels/k1_matmul_transposed.M64_N96_K65536.mlir":0:0)
#loc1 = loc("matmul_transposed")
#loc5 = loc("matmul_transposed.mm")
#loc7 = loc("inputs/kernels/k1_matmul_transposed.M64_N96_K65536.mlir":15:3)

