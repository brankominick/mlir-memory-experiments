module {
  func.func private @transpose_elementwise(%arg0: memref<96x64xf32>, %arg1: memref<64x96xf32>, %arg2: memref<64x96xf32>) {
    %alloc = memref.alloc() {alignment = 64 : i64} : memref<64x96xf32>
    linalg.transpose ins(%arg0 : memref<96x64xf32>) outs(%alloc : memref<64x96xf32>) permutation = [1, 0] 
    linalg.elementwise kind=#linalg.elementwise_kind<add> ins(%alloc, %arg1 : memref<64x96xf32>, memref<64x96xf32>) outs(%arg2 : memref<64x96xf32>)
    memref.dealloc %alloc : memref<64x96xf32>
    return
  }
}

