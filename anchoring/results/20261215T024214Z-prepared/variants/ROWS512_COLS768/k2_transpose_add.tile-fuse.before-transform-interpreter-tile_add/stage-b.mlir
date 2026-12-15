module {
  func.func private @transpose_elementwise(%arg0: memref<768x512xf32>, %arg1: memref<512x768xf32>, %arg2: memref<512x768xf32>) {
    %alloc = memref.alloc() {alignment = 64 : i64} : memref<512x768xf32>
    linalg.transpose ins(%arg0 : memref<768x512xf32>) outs(%alloc : memref<512x768xf32>) permutation = [1, 0] 
    linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%alloc, %arg1 : memref<512x768xf32>, memref<512x768xf32>) outs(%arg2 : memref<512x768xf32>)
    memref.dealloc %alloc : memref<512x768xf32>
    return
  }
}

