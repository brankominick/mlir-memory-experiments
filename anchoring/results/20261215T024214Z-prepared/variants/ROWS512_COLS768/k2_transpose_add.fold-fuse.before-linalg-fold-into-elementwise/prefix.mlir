module {
  func.func @transpose_elementwise(%arg0: tensor<768x512xf32>, %arg1: tensor<512x768xf32>, %arg2: tensor<512x768xf32>) -> tensor<512x768xf32> {
    %0 = tensor.empty() : tensor<512x768xf32>
    %transposed = linalg.transpose ins(%arg0 : tensor<768x512xf32>) outs(%0 : tensor<512x768xf32>) permutation = [1, 0] 
    %1 = linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%transposed, %arg1 : tensor<512x768xf32>, tensor<512x768xf32>) outs(%arg2 : tensor<512x768xf32>) -> tensor<512x768xf32>
    return %1 : tensor<512x768xf32>
  }
}

