#map = affine_map<(d0) -> (d0 * 32)>
module {
  func.func @transpose_elementwise(%arg0: tensor<6144x4096xf32>, %arg1: tensor<4096x6144xf32>, %arg2: tensor<4096x6144xf32>) -> tensor<4096x6144xf32> {
    %0 = tensor.empty() : tensor<4096x6144xf32>
    %transposed = linalg.transpose ins(%arg0 : tensor<6144x4096xf32>) outs(%0 : tensor<4096x6144xf32>) permutation = [1, 0] 
    %1 = scf.forall (%arg3, %arg4) in (128, 192) shared_outs(%arg5 = %arg2) -> (tensor<4096x6144xf32>) {
      %2 = affine.apply #map(%arg3)
      %3 = affine.apply #map(%arg4)
      %4 = affine.apply #map(%arg4)
      %5 = affine.apply #map(%arg3)
      %6 = affine.apply #map(%arg3)
      %7 = affine.apply #map(%arg4)
      %extracted_slice = tensor.extract_slice %arg0[%4, %5] [32, 32] [1, 1] : tensor<6144x4096xf32> to tensor<32x32xf32>
      %extracted_slice_0 = tensor.extract_slice %0[%6, %7] [32, 32] [1, 1] : tensor<4096x6144xf32> to tensor<32x32xf32>
      %transposed_1 = linalg.transpose ins(%extracted_slice : tensor<32x32xf32>) outs(%extracted_slice_0 : tensor<32x32xf32>) permutation = [1, 0] 
      %extracted_slice_2 = tensor.extract_slice %arg1[%2, %3] [32, 32] [1, 1] : tensor<4096x6144xf32> to tensor<32x32xf32>
      %extracted_slice_3 = tensor.extract_slice %arg5[%2, %3] [32, 32] [1, 1] : tensor<4096x6144xf32> to tensor<32x32xf32>
      %8 = linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%transposed_1, %extracted_slice_2 : tensor<32x32xf32>, tensor<32x32xf32>) outs(%extracted_slice_3 : tensor<32x32xf32>) -> tensor<32x32xf32>
      scf.forall.in_parallel {
        tensor.parallel_insert_slice %8 into %arg5[%2, %3] [32, 32] [1, 1] : tensor<32x32xf32> into tensor<4096x6144xf32>
      }
    }
    return %1 : tensor<4096x6144xf32>
  }
}

