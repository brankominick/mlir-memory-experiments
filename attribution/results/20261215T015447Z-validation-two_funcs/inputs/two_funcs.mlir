// VALIDATION ONLY (V2): two functions, so a nested pipeline
// builtin.module(func.func(canonicalize,cse),canonicalize) must produce exactly
// 2 x 2 + 1 = 5 boundary records -- one per real pass instance, none for the
// nesting adaptor.
func.func @f(%A: tensor<16x8xf32>, %B: tensor<16x8xf32>) -> tensor<16x8xf32> {
  %0 = linalg.add ins(%A, %B : tensor<16x8xf32>, tensor<16x8xf32>)
                  outs(%B : tensor<16x8xf32>) -> tensor<16x8xf32>
  return %0 : tensor<16x8xf32>
}
func.func @g(%A: tensor<8x16xf32>, %B: tensor<8x16xf32>) -> tensor<8x16xf32> {
  %0 = linalg.add ins(%A, %B : tensor<8x16xf32>, tensor<8x16xf32>)
                  outs(%B : tensor<8x16xf32>) -> tensor<8x16xf32>
  return %0 : tensor<8x16xf32>
}
