// k3_elemwise_chain template - attribution/kernels/k3_elemwise_chain.mlir with sizes as
// parameters. Tokens: 384 640
#perm = affine_map<(d0, d1) -> (d1, d0)>
#id   = affine_map<(d0, d1) -> (d0, d1)>

func.func @elementwise_chain(%A: tensor<640x384xf32> loc("k3.A_640x384"),
                             %B: tensor<384x640xf32> loc("k3.B_384x640"),
                             %C: tensor<384x640xf32> loc("k3.C_384x640"),
                             %D: tensor<384x640xf32> loc("k3.D_384x640"))
    -> tensor<384x640xf32> {
  %e = tensor.empty() : tensor<384x640xf32> loc("k3.empty")
  %t = linalg.generic {indexing_maps = [#perm, #id, #id],
                       iterator_types = ["parallel", "parallel"]}
       ins(%A, %B : tensor<640x384xf32>, tensor<384x640xf32>)
       outs(%e : tensor<384x640xf32>) {
  ^bb0(%a: f32, %b: f32, %o: f32):
    %s = arith.addf %a, %b : f32
    linalg.yield %s : f32
  } -> tensor<384x640xf32> loc("k3.stage1_add")
  %r = linalg.generic {indexing_maps = [#id, #id, #id],
                       iterator_types = ["parallel", "parallel"]}
       ins(%t, %C : tensor<384x640xf32>, tensor<384x640xf32>)
       outs(%D : tensor<384x640xf32>) {
  ^bb0(%x: f32, %c: f32, %o: f32):
    %m = arith.mulf %x, %c : f32
    linalg.yield %m : f32
  } -> tensor<384x640xf32> loc("k3.stage2_mul")
  return %r : tensor<384x640xf32>
} loc("elementwise_chain")
