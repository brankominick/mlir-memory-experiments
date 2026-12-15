module {
  func.func private @transpose_elementwise(%arg0: memref<6144x4096xf32>, %arg1: memref<4096x6144xf32>, %arg2: memref<4096x6144xf32>) {
    %alloc = memref.alloc() {alignment = 64 : i64} : memref<4096x6144xf32>
    linalg.transpose ins(%arg0 : memref<6144x4096xf32>) outs(%alloc : memref<4096x6144xf32>) permutation = [1, 0] 
    linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%alloc, %arg1 : memref<4096x6144xf32>, memref<4096x6144xf32>) outs(%arg2 : memref<4096x6144xf32>)
    memref.dealloc %alloc : memref<4096x6144xf32>
    return
  }
}

