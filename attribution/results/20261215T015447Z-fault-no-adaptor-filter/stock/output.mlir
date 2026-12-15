#loc2 = loc("inputs/two_funcs.mlir":5:14)
#loc3 = loc("inputs/two_funcs.mlir":5:36)
#loc7 = loc("inputs/two_funcs.mlir":10:14)
#loc8 = loc("inputs/two_funcs.mlir":10:36)
module {
  func.func @f(%arg0: tensor<16x8xf32> loc("inputs/two_funcs.mlir":5:14), %arg1: tensor<16x8xf32> loc("inputs/two_funcs.mlir":5:36)) -> tensor<16x8xf32> {
    %0 = linalg.add ins(%arg0, %arg1 : tensor<16x8xf32>, tensor<16x8xf32>) outs(%arg1 : tensor<16x8xf32>) -> tensor<16x8xf32> loc(#loc4)
    return %0 : tensor<16x8xf32> loc(#loc5)
  } loc(#loc1)
  func.func @g(%arg0: tensor<8x16xf32> loc("inputs/two_funcs.mlir":10:14), %arg1: tensor<8x16xf32> loc("inputs/two_funcs.mlir":10:36)) -> tensor<8x16xf32> {
    %0 = linalg.add ins(%arg0, %arg1 : tensor<8x16xf32>, tensor<8x16xf32>) outs(%arg1 : tensor<8x16xf32>) -> tensor<8x16xf32> loc(#loc9)
    return %0 : tensor<8x16xf32> loc(#loc10)
  } loc(#loc6)
} loc(#loc)
#loc = loc("inputs/two_funcs.mlir":0:0)
#loc1 = loc("inputs/two_funcs.mlir":5:1)
#loc4 = loc("inputs/two_funcs.mlir":6:8)
#loc5 = loc("inputs/two_funcs.mlir":8:3)
#loc6 = loc("inputs/two_funcs.mlir":10:1)
#loc9 = loc("inputs/two_funcs.mlir":11:8)
#loc10 = loc("inputs/two_funcs.mlir":13:3)

