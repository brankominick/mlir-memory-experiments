#loc2 = loc("lhs_A_64x128")
#loc3 = loc("rhs_B_128x96")
#loc4 = loc("out_C_64x96")
module {
  func.func @matmul_plain(%arg0: memref<64x128xf32> loc("lhs_A_64x128"), %arg1: memref<128x96xf32> loc("rhs_B_128x96"), %arg2: memref<64x96xf32> loc("out_C_64x96")) -> memref<64x96xf32> {
    %c0 = arith.constant 0 : index loc(#loc5)
    %c64 = arith.constant 64 : index loc(#loc6)
    %c96 = arith.constant 96 : index loc(#loc6)
    %c16 = arith.constant 16 : index loc(#loc6)
    %c24 = arith.constant 24 : index loc(#loc6)
    scf.for %arg3 = %c0 to %c64 step %c16 {
      scf.for %arg4 = %c0 to %c96 step %c24 {
        %subview = memref.subview %arg0[%arg3, 0] [16, 128] [1, 1] : memref<64x128xf32> to memref<16x128xf32, strided<[128, 1], offset: ?>> loc(#loc6)
        %subview_0 = memref.subview %arg1[0, %arg4] [128, 24] [1, 1] : memref<128x96xf32> to memref<128x24xf32, strided<[96, 1], offset: ?>> loc(#loc6)
        %subview_1 = memref.subview %arg2[%arg3, %arg4] [16, 24] [1, 1] : memref<64x96xf32> to memref<16x24xf32, strided<[96, 1], offset: ?>> loc(#loc6)
        linalg.matmul {operand_tags = ["lhs_A_64x128", "rhs_B_128x96", "out_C_64x96"]} ins(%subview, %subview_0 : memref<16x128xf32, strided<[128, 1], offset: ?>>, memref<128x24xf32, strided<[96, 1], offset: ?>>) outs(%subview_1 : memref<16x24xf32, strided<[96, 1], offset: ?>>) loc(#loc6)
      } loc(#loc6)
    } loc(#loc6)
    return %arg2 : memref<64x96xf32> loc(#loc7)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/matmul_plain.mlir":0:0)
#loc1 = loc("matmul_plain")
#loc5 = loc(unknown)
#loc6 = loc("matmul_plain.mm")
#loc7 = loc("inputs/matmul_plain.mlir":18:3)

