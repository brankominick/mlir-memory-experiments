#loc2 = loc("k3.A_80x48")
#loc3 = loc("k3.B_48x80")
#loc4 = loc("k3.C_48x80")
#loc5 = loc("k3.D_48x80")
#loc8 = loc("inputs/k3_elemwise_chain.mlir":27:8)
#loc9 = loc("inputs/k3_elemwise_chain.mlir":27:17)
#loc10 = loc("inputs/k3_elemwise_chain.mlir":27:26)
#loc14 = loc("inputs/k3_elemwise_chain.mlir":35:8)
#loc15 = loc("inputs/k3_elemwise_chain.mlir":35:17)
#loc16 = loc("inputs/k3_elemwise_chain.mlir":35:26)
#map = affine_map<(d0, d1) -> (d1, d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
module {
  func.func @elementwise_chain(%arg0: tensor<80x48xf32> loc("k3.A_80x48"), %arg1: tensor<48x80xf32> loc("k3.B_48x80"), %arg2: tensor<48x80xf32> loc("k3.C_48x80"), %arg3: tensor<48x80xf32> loc("k3.D_48x80")) -> tensor<48x80xf32> {
    %0 = tensor.empty() : tensor<48x80xf32> loc(#loc6)
    %1 = linalg.generic {indexing_maps = [#map, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%arg0, %arg1 : tensor<80x48xf32>, tensor<48x80xf32>) outs(%0 : tensor<48x80xf32>) {
    ^bb0(%in: f32 loc("inputs/k3_elemwise_chain.mlir":27:8), %in_0: f32 loc("inputs/k3_elemwise_chain.mlir":27:17), %out: f32 loc("inputs/k3_elemwise_chain.mlir":27:26)):
      %3 = arith.addf %in, %in_0 : f32 loc(#loc11)
      linalg.yield %3 : f32 loc(#loc12)
    } -> tensor<48x80xf32> loc(#loc7)
    %2 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%1, %arg2 : tensor<48x80xf32>, tensor<48x80xf32>) outs(%arg3 : tensor<48x80xf32>) {
    ^bb0(%in: f32 loc("inputs/k3_elemwise_chain.mlir":35:8), %in_0: f32 loc("inputs/k3_elemwise_chain.mlir":35:17), %out: f32 loc("inputs/k3_elemwise_chain.mlir":35:26)):
      %3 = arith.mulf %in, %in_0 : f32 loc(#loc17)
      linalg.yield %3 : f32 loc(#loc18)
    } -> tensor<48x80xf32> loc(#loc13)
    return %2 : tensor<48x80xf32> loc(#loc19)
  } loc(#loc1)
} loc(#loc)
#loc = loc("inputs/k3_elemwise_chain.mlir":0:0)
#loc1 = loc("elementwise_chain")
#loc6 = loc("k3.empty")
#loc7 = loc("k3.stage1_add")
#loc11 = loc("inputs/k3_elemwise_chain.mlir":28:10)
#loc12 = loc("inputs/k3_elemwise_chain.mlir":29:5)
#loc13 = loc("k3.stage2_mul")
#loc17 = loc("inputs/k3_elemwise_chain.mlir":36:10)
#loc18 = loc("inputs/k3_elemwise_chain.mlir":37:5)
#loc19 = loc("inputs/k3_elemwise_chain.mlir":39:3)
