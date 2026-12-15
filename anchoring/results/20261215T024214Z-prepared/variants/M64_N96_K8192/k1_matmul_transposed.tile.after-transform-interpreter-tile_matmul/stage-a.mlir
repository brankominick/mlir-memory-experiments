#map = affine_map<(d0, d1, d2) -> (d2, d0)>
#map1 = affine_map<(d0, d1, d2) -> (d2, d1)>
#map2 = affine_map<(d0, d1, d2) -> (d0, d1)>
module {
  func.func private @matmul_transposed(%arg0: memref<8192x64xf32>, %arg1: memref<8192x96xf32>, %arg2: memref<64x96xf32>) {
    %c0 = arith.constant 0 : index
    %c64 = arith.constant 64 : index
    %c96 = arith.constant 96 : index
    %c16 = arith.constant 16 : index
    %c24 = arith.constant 24 : index
    scf.for %arg3 = %c0 to %c64 step %c16 {
      scf.for %arg4 = %c0 to %c96 step %c24 {
        %subview = memref.subview %arg0[0, %arg3] [8192, 16] [1, 1] : memref<8192x64xf32> to memref<8192x16xf32, strided<[64, 1], offset: ?>>
        %subview_0 = memref.subview %arg1[0, %arg4] [8192, 24] [1, 1] : memref<8192x96xf32> to memref<8192x24xf32, strided<[96, 1], offset: ?>>
        %subview_1 = memref.subview %arg2[%arg3, %arg4] [16, 24] [1, 1] : memref<64x96xf32> to memref<16x24xf32, strided<[96, 1], offset: ?>>
        linalg.matmul indexing_maps = [#map, #map1, #map2] {operand_tags = ["lhs_At_8192x64", "rhs_B_8192x96", "out_C_64x96"]} ins(%subview, %subview_0 : memref<8192x16xf32, strided<[64, 1], offset: ?>>, memref<8192x24xf32, strided<[96, 1], offset: ?>>) outs(%subview_1 : memref<16x24xf32, strided<[96, 1], offset: ?>>)
        %subview_2 = memref.subview %arg2[%arg3, %arg4] [16, 24] [1, 1] : memref<64x96xf32> to memref<16x24xf32, strided<[96, 1], offset: ?>>
        memref.copy %subview_1, %subview_2 : memref<16x24xf32, strided<[96, 1], offset: ?>> to memref<16x24xf32, strided<[96, 1], offset: ?>>
      }
    }
    return
  }
}

