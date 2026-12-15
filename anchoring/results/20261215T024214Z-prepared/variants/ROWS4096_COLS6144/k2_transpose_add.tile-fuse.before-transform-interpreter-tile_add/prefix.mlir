module {
  func.func @transpose_elementwise(%arg0: tensor<6144x4096xf32>, %arg1: tensor<4096x6144xf32>, %arg2: tensor<4096x6144xf32>) -> tensor<4096x6144xf32> {
    %0 = tensor.empty() : tensor<4096x6144xf32>
    %transposed = linalg.transpose ins(%arg0 : tensor<6144x4096xf32>) outs(%0 : tensor<4096x6144xf32>) permutation = [1, 0] 
    %1 = linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%transposed, %arg1 : tensor<4096x6144xf32>, tensor<4096x6144xf32>) outs(%arg2 : tensor<4096x6144xf32>) -> tensor<4096x6144xf32>
    return %1 : tensor<4096x6144xf32>
  }
}

