module {
  func.func @transpose_elementwise(%arg0: tensor<96x64xf32>, %arg1: tensor<64x96xf32>, %arg2: tensor<64x96xf32>) -> tensor<64x96xf32> {
    %0 = tensor.empty() : tensor<64x96xf32>
    %transposed = linalg.transpose ins(%arg0 : tensor<96x64xf32>) outs(%0 : tensor<64x96xf32>) permutation = [1, 0] 
    %1 = linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%transposed, %arg1 : tensor<64x96xf32>, tensor<64x96xf32>) outs(%arg2 : tensor<64x96xf32>) -> tensor<64x96xf32>
    return %1 : tensor<64x96xf32>
  }
}

