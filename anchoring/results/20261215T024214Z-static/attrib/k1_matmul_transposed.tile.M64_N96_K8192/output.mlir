#loc2 = loc("lhs_At_8192x64")
#loc3 = loc("rhs_B_8192x96")
#loc4 = loc("out_C_64x96")
#map = affine_map<(d0, d1, d2) -> (d2, d0)>
#map1 = affine_map<(d0, d1, d2) -> (d2, d1)>
#map2 = affine_map<(d0, d1, d2) -> (d0, d1)>
module {
  func.func @matmul_transposed(%arg0: memref<8192x64xf32> loc("lhs_At_8192x64"), %arg1: memref<8192x96xf32> loc("rhs_B_8192x96"), %arg2: memref<64x96xf32> loc("out_C_64x96")) -> memref<64x96xf32> {
    %c0 = arith.constant 0 : index loc(#loc5)
    %c64 = arith.constant 64 : index loc(#loc6)
    %c96 = arith.constant 96 : index loc(#loc6)
    %c16 = arith.constant 16 : index loc(#loc6)
    %c24 = arith.constant 24 : index loc(#loc6)
    %0 = scf.for %arg3 = %c0 to %c64 step %c16 iter_args(%arg4 = %arg2) -> (memref<64x96xf32>) {
      %1 = scf.for %arg5 = %c0 to %c96 step %c24 iter_args(%arg6 = %arg4) -> (memref<64x96xf32>) {
        %subview = memref.subview %arg0[0, %arg3] [8192, 16] [1, 1] : memref<8192x64xf32> to memref<8192x16xf32, strided<[64, 1], offset: ?>> loc(#loc6)
        %subview_0 = memref.subview %arg1[0, %arg5] [8192, 24] [1, 1] : memref<8192x96xf32> to memref<8192x24xf32, strided<[96, 1], offset: ?>> loc(#loc6)
        %subview_1 = memref.subview %arg6[%arg3, %arg5] [16, 24] [1, 1] : memref<64x96xf32> to memref<16x24xf32, strided<[96, 1], offset: ?>> loc(#loc6)
        linalg.matmul indexing_maps = [#map, #map1, #map2] {operand_tags = ["lhs_At_8192x64", "rhs_B_8192x96", "out_C_64x96"]} ins(%subview, %subview_0 : memref<8192x16xf32, strided<[64, 1], offset: ?>>, memref<8192x24xf32, strided<[96, 1], offset: ?>>) outs(%subview_1 : memref<16x24xf32, strided<[96, 1], offset: ?>>) loc(#loc6)
        %subview_2 = memref.subview %arg6[%arg3, %arg5] [16, 24] [1, 1] : memref<64x96xf32> to memref<16x24xf32, strided<[96, 1], offset: ?>> loc(#loc6)
        memref.copy %subview_1, %subview_2 : memref<16x24xf32, strided<[96, 1], offset: ?>> to memref<16x24xf32, strided<[96, 1], offset: ?>> loc(#loc6)
        scf.yield %arg6 : memref<64x96xf32> loc(#loc6)
      } loc(#loc6)
      scf.yield %1 : memref<64x96xf32> loc(#loc6)
    } loc(#loc6)
    return %0 : memref<64x96xf32> loc(#loc7)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/kernels/k1_matmul_transposed.M64_N96_K8192.mlir":0:0)
#loc1 = loc("matmul_transposed")
#loc5 = loc(unknown)
#loc6 = loc("matmul_transposed.mm")
#loc7 = loc("inputs/kernels/k1_matmul_transposed.M64_N96_K8192.mlir":15:3)

