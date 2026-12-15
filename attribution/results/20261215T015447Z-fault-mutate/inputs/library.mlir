// Named-sequence library for split Transform steps.
//
// One Transform op per sequence, so that each step is its own
// transform-interpreter{entry-point=...} pass instance -- its own pass boundary,
// hence separately attributable. (At llvmorg-22.1.0 Linalg has no tiling pass;
// tiling exists only through the Transform dialect.) Loaded with
// -transform-preload-library so the payload module carries no transform IR.
//
// Handles do not persist across interpreter invocations: every sequence
// re-matches its targets from the root.

module attributes {transform.with_named_sequence} {

  // k1_matmul_transposed tile pipeline, and validation V3/V7: tile every linalg.matmul by 16 x 24
  // over (m, n); k untiled.
  transform.named_sequence @tile_matmul(%root: !transform.any_op {transform.readonly}) {
    %mm = transform.structured.match ops{["linalg.matmul"]} in %root
        : (!transform.any_op) -> !transform.any_op
    %tiled, %loops:2 = transform.structured.tile_using_for %mm tile_sizes [16, 24, 0]
        : (!transform.any_op) -> (!transform.any_op, !transform.any_op, !transform.any_op)
    transform.yield
  }

  // k1_matmul_transposed pack pipeline: linalg-block-pack-matmul introduces linalg.pack / linalg.unpack,
  // which have no bufferization implementation at llvmorg-22.1.0 ("op was not
  // bufferized"). These two steps lower them (pad + expand_shape + transpose;
  // empty + transpose + collapse_shape + extract_slice) so the pipeline can
  // bufferize. Separate sequences => separately attributable boundaries.
  transform.named_sequence @lower_packs(%root: !transform.any_op {transform.readonly}) {
    %pack = transform.structured.match ops{["linalg.pack"]} in %root
        : (!transform.any_op) -> !transform.op<"linalg.pack">
    transform.structured.lower_pack %pack : (!transform.op<"linalg.pack">)
        -> (!transform.op<"tensor.pad">, !transform.op<"tensor.expand_shape">,
            !transform.op<"linalg.transpose">)
    transform.yield
  }

  transform.named_sequence @lower_unpacks(%root: !transform.any_op {transform.readonly}) {
    %unpack = transform.structured.match ops{["linalg.unpack"]} in %root
        : (!transform.any_op) -> !transform.op<"linalg.unpack">
    transform.structured.lower_unpack %unpack : (!transform.op<"linalg.unpack">)
        -> (!transform.op<"tensor.empty">, !transform.op<"linalg.transpose">,
            !transform.op<"tensor.collapse_shape">, !transform.op<"tensor.extract_slice">)
    transform.yield
  }
}
