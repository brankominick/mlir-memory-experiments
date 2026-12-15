#loc2 = loc("lhs_At_128x64")
#loc3 = loc("rhs_B_128x96")
#loc4 = loc("out_C_64x96")
#map = affine_map<(d0, d1, d2) -> (d2, d0)>
#map1 = affine_map<(d0, d1, d2) -> (d2, d1)>
#map2 = affine_map<(d0, d1, d2) -> (d0, d1)>
module {
  func.func @matmul_transposed(%arg0: tensor<128x64xf32> loc("lhs_At_128x64"), %arg1: tensor<128x96xf32> loc("rhs_B_128x96"), %arg2: tensor<64x96xf32> loc("out_C_64x96")) -> tensor<64x96xf32> {
    %c0 = arith.constant 0 : index loc(#loc5)
    %c0_0 = arith.constant 0 : index loc(#loc5)
    %c64 = arith.constant 64 : index loc(#loc5)
    %c96 = arith.constant 96 : index loc(#loc5)
    %c16 = arith.constant 16 : index loc(#loc5)
    %c24 = arith.constant 24 : index loc(#loc5)
    %0 = scf.for %arg3 = %c0 to %c64 step %c16 iter_args(%arg4 = %arg2) -> (tensor<64x96xf32>) {
      %1 = scf.for %arg5 = %c0_0 to %c96 step %c24 iter_args(%arg6 = %arg4) -> (tensor<64x96xf32>) {
        %extracted_slice = tensor.extract_slice %arg0[0, %arg3] [128, 16] [1, 1] : tensor<128x64xf32> to tensor<128x16xf32> loc(#loc5)
        %extracted_slice_1 = tensor.extract_slice %arg1[0, %arg5] [128, 24] [1, 1] : tensor<128x96xf32> to tensor<128x24xf32> loc(#loc5)
        %extracted_slice_2 = tensor.extract_slice %arg6[%arg3, %arg5] [16, 24] [1, 1] : tensor<64x96xf32> to tensor<16x24xf32> loc(#loc5)
        %2 = linalg.matmul indexing_maps = [#map, #map1, #map2] {operand_tags = ["lhs_At_128x64", "rhs_B_128x96", "out_C_64x96"]} ins(%extracted_slice, %extracted_slice_1 : tensor<128x16xf32>, tensor<128x24xf32>) outs(%extracted_slice_2 : tensor<16x24xf32>) -> tensor<16x24xf32> loc(#loc5)
        %inserted_slice = tensor.insert_slice %2 into %arg6[%arg3, %arg5] [16, 24] [1, 1] : tensor<16x24xf32> into tensor<64x96xf32> loc(#loc5)
        scf.yield %inserted_slice : tensor<64x96xf32> loc(#loc5)
      } loc(#loc5)
      scf.yield %1 : tensor<64x96xf32> loc(#loc5)
    } loc(#loc5)
    return %0 : tensor<64x96xf32> loc(#loc6)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/k1_matmul_transposed.mlir":0:0)
#loc1 = loc("matmul_transposed")
#loc5 = loc("matmul_transposed.mm")
#loc6 = loc("inputs/k1_matmul_transposed.mlir":35:3)
