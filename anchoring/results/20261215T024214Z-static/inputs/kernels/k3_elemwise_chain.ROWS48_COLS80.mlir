// k3_elemwise_chain template - attribution/kernels/k3_elemwise_chain.mlir with sizes as
// parameters. Tokens: 48 80
#perm = affine_map<(d0, d1) -> (d1, d0)>
#id   = affine_map<(d0, d1) -> (d0, d1)>

func.func @elementwise_chain(%A: tensor<80x48xf32> loc("k3.A_80x48"),
                             %B: tensor<48x80xf32> loc("k3.B_48x80"),
                             %C: tensor<48x80xf32> loc("k3.C_48x80"),
                             %D: tensor<48x80xf32> loc("k3.D_48x80"))
    -> tensor<48x80xf32> {
  %e = tensor.empty() : tensor<48x80xf32> loc("k3.empty")
  %t = linalg.generic {indexing_maps = [#perm, #id, #id],
                       iterator_types = ["parallel", "parallel"]}
       ins(%A, %B : tensor<80x48xf32>, tensor<48x80xf32>)
       outs(%e : tensor<48x80xf32>) {
  ^bb0(%a: f32, %b: f32, %o: f32):
    %s = arith.addf %a, %b : f32
    linalg.yield %s : f32
  } -> tensor<48x80xf32> loc("k3.stage1_add")
  %r = linalg.generic {indexing_maps = [#id, #id, #id],
                       iterator_types = ["parallel", "parallel"]}
       ins(%t, %C : tensor<48x80xf32>, tensor<48x80xf32>)
       outs(%D : tensor<48x80xf32>) {
  ^bb0(%x: f32, %c: f32, %o: f32):
    %m = arith.mulf %x, %c : f32
    linalg.yield %m : f32
  } -> tensor<48x80xf32> loc("k3.stage2_mul")
  return %r : tensor<48x80xf32>
} loc("elementwise_chain")
