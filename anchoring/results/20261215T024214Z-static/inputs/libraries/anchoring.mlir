// anchoring named-sequence library
//
// One Transform op per sequence, so that each step is its own
// transform-interpreter{entry-point=...} pass instance - separately attributable.
//
// Ordering pair:
//   tile-fuse: fuse_transpose moves into the loop
//   fuse-tile: fuse_transpose stays outside the loop

module attributes {transform.with_named_sequence} {

  transform.named_sequence @tile_add(%root: !transform.any_op {transform.readonly}) {
    %add = transform.structured.match ops{["linalg.elementwise"]} in %root
        : (!transform.any_op) -> !transform.any_op
    %tiled, %forall = transform.structured.tile_using_forall %add
        num_threads [] tile_sizes [32, 32]
        : (!transform.any_op) -> (!transform.any_op, !transform.any_op)
    transform.yield
  }

  // fuse_into_containing_op requires exactly one containing op (definite failure
  // otherwise, LinalgTransformOps.cpp:1242-1245), so iterate over whatever loops
  // exist: none (fuse-tile order) means the body never runs and the IR is unchanged.
  transform.named_sequence @fuse_transpose(%root: !transform.any_op {transform.readonly}) {
    %loops = transform.structured.match ops{["scf.forall"]} in %root
        : (!transform.any_op) -> !transform.any_op
    transform.foreach %loops : !transform.any_op {
    ^bb0(%loop: !transform.any_op):
      %tr = transform.structured.match ops{["linalg.transpose"]} in %root
          : (!transform.any_op) -> !transform.any_op
      %fused, %new_loop = transform.structured.fuse_into_containing_op %tr into %loop
          : (!transform.any_op, !transform.any_op) -> (!transform.any_op, !transform.any_op)
    }
    transform.yield
  }
}
