module {
  func.func @transpose_elementwise(%arg0: tensor<3072x2048xf32>, %arg1: tensor<2048x3072xf32>, %arg2: tensor<2048x3072xf32>) -> tensor<2048x3072xf32> {
    %0 = tensor.empty() : tensor<2048x3072xf32>
    %transposed = linalg.transpose ins(%arg0 : tensor<3072x2048xf32>) outs(%0 : tensor<2048x3072xf32>) permutation = [1, 0] 
    %1 = linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%transposed, %arg1 : tensor<2048x3072xf32>, tensor<2048x3072xf32>) outs(%arg2 : tensor<2048x3072xf32>) -> tensor<2048x3072xf32>
    return %1 : tensor<2048x3072xf32>
  }
}

