# Per-Pass Attribution Experiment — Pre-Registration

**Fill this in before running any registered combination.** `attribution/harness/run.py`
refuses to write into `results/` for a combination until every prediction cell
below is filled and its `Registered:` line has a date (`YYYY-MM-DD`). Instrument
validation ran unregistered; per-pass attribution does not.

What to predict, per transformation pass: the **sign of the change** that pass
causes, measured at its own boundary (after minus before):

- **Δ noncontig_volume**: Static Contiguity Analysis volume-weighted count of
  operand accesses classified non-contiguous (`assumed_layout = row-major-identity`,
  `follow_slice_chain = true`). Allowed: `+`, `-`, `0`.
- **Δ num-buffer-alloc**: allocations One-Shot Bufferization would insert if
  it ran at that boundary (Bufferization Probe: full bufferization of a clone,
  `identity` layout preset). Allowed: `+`, `-`, `0`, `n/a`.
- **Δ num-tensor-out-of-place**: operands it would bufferize out of place.
  Allowed: `+`, `-`, `0`, `n/a`.

`n/a` means the Bufferization Probe is not measurable on at least one side of
that boundary (the probe cannot bufferize the IR there). At `llvmorg-22.1.0`,
`linalg.pack` and `linalg.unpack` have no bufferization implementation, which
is why the pack pipeline lowers them in two separate Transform steps before
bufferizing.

Pass keys: the pass argument, or `transform-interpreter:<entry-point>` for a
split Transform step (see `transforms/library.mlir`). Cleanup passes
(`canonicalize`, `cse`), the library preload, and the final
`one-shot-bufferize` are recorded as exploratory and need no prediction.

Predictions below were derived from MLIR pass source at `llvmorg-22.1.0`,
Static Contiguity Analysis rules, and One-Shot Bufferization rules prior to
official execution. Design choices recorded with them: `k1_matmul_transposed-pack`
bufferization-probe cells are `n/a` because the probe cannot bufferize
`linalg.pack`/`linalg.unpack`; the ordering pairs are registered with a null
ordering effect expected; `k3_elemwise_chain` keeps its stage-2 body not
reading `%D`, so `RemoveOutsDependency` applies.

Do not run the registered pipelines, or read their outputs, before locking this
document. Validation runs (`attribution/harness/checks.py`) use separate
validation kernels and never print deltas.

## k1_matmul_transposed-pack

`kernels/k1_matmul_transposed.mlir` × `pipelines/pack.pipeline`

Registered: 2026-10-04

| pass | Δ noncontig_volume | Δ num-buffer-alloc | Δ num-tensor-out-of-place | reasoning |
|---|---|---|---|---|
| linalg-block-pack-matmul | - | n/a | n/a | Before: matmul LHS (coeff 64) and RHS (coeff 96) strided over 786,432 iterations; expect -1,572,864. After: packed linalg.generic, LHS [MB][KB][mb][kb], RHS [NB][KB][nb][kb], innermost loop kb, so both contiguous; OUT invariant. Pack/unpack are relayout ops (expect relayout_ops +4). Probe: after side has pack ops with no bufferization model, so probe fails. Source: BlockPackMatmul.cpp, Transforms.cpp:147, Passes.td defaults. Confidence high. |
| transform-interpreter:lower_packs | + | n/a | n/a | Each pack becomes pad + expand_shape + linalg.transpose. LHS transpose reads at stride 64 (8,192 elements), RHS at 96 (12,288); OUT transpose keeps nb innermost (contiguous). Expect +20,480. Probe: unpack still present on both sides. Confidence medium-high (risk: dimension order of the lowering). |
| transform-interpreter:lower_unpacks | 0 | n/a | n/a | Unpack transpose [MB,NB,mb,nb] to [MB,mb,NB,nb] keeps nb innermost: contiguous. Probe: before side has the unpack. Confidence medium (same risk). |

## k1_matmul_transposed-tile

`kernels/k1_matmul_transposed.mlir` × `pipelines/tile.pipeline`

Registered: 2026-10-04

| pass | Δ noncontig_volume | Δ num-buffer-alloc | Δ num-tensor-out-of-place | reasoning |
|---|---|---|---|---|
| transform-interpreter:tile_matmul | 0 | 0 | 0 | Static: 0 by construction (slice-chain composition plus enclosing-loop weighting; V7), not informative. Probe: the hand-tiled validation kernel had 0 allocations and 0 out-of-place. Risk: Transform-generated tiling differs from the hand-written kernel. Confidence high. |

## k2_transpose_add-fold-fuse

`kernels/k2_transpose_add.mlir` × `pipelines/fold-fuse.pipeline`

Registered: 2026-10-04

| pass | Δ noncontig_volume | Δ num-buffer-alloc | Δ num-tensor-out-of-place | reasoning |
|---|---|---|---|---|
| linalg-fold-into-elementwise | 0 | - | 0 | The strided read moves from the transpose input (6,144 accesses) to the elementwise operand (6,144). The greedy driver (FoldIntoElementwise.cpp:78) deletes the dead transpose and its tensor.empty; a used tensor.empty is an allocation (EmptyOpInterface), so one fewer. Confidence high. |
| linalg-fuse-elementwise-ops | 0 | 0 | 0 | Fusion and RemoveOutsDependency match linalg.generic only (ElementwiseOpFusion.cpp:464,2352); k2_transpose_add has only named ops. Confidence high. |

## k2_transpose_add-fuse-fold

`kernels/k2_transpose_add.mlir` × `pipelines/fuse-fold.pipeline`

Registered: 2026-10-04

| pass | Δ noncontig_volume | Δ num-buffer-alloc | Δ num-tensor-out-of-place | reasoning |
|---|---|---|---|---|
| linalg-fuse-elementwise-ops | 0 | 0 | 0 | Fusion and RemoveOutsDependency match linalg.generic only (ElementwiseOpFusion.cpp:464,2352); k2_transpose_add has only named ops. Confidence high. |
| linalg-fold-into-elementwise | 0 | - | 0 | The strided read moves from the transpose input (6,144 accesses) to the elementwise operand (6,144). The greedy driver (FoldIntoElementwise.cpp:78) deletes the dead transpose and its tensor.empty; a used tensor.empty is an allocation (EmptyOpInterface), so one fewer. Confidence high. |

## k3_elemwise_chain-fold-fuse

`kernels/k3_elemwise_chain.mlir` × `pipelines/fold-fuse.pipeline`

Registered: 2026-10-04

| pass | Δ noncontig_volume | Δ num-buffer-alloc | Δ num-tensor-out-of-place | reasoning |
|---|---|---|---|---|
| linalg-fold-into-elementwise | 0 | 0 | 0 | Matches linalg.elementwise fed by linalg.transpose only; k3_elemwise_chain has only linalg.generic. Confidence high. |
| linalg-fuse-elementwise-ops | 0 | 0 | 0 | Fused op reads A through the composed permuted map: same 3,840 strided accesses. Allocations: -1 (stage-1 tensor.empty deleted with the producer) +1 (RemoveOutsDependency replaces %D, unread by stage 2's body, with a fresh tensor.empty) = 0. Confidence medium (risk: pattern order). |

## k3_elemwise_chain-fuse-fold

`kernels/k3_elemwise_chain.mlir` × `pipelines/fuse-fold.pipeline`

Registered: 2026-10-04

| pass | Δ noncontig_volume | Δ num-buffer-alloc | Δ num-tensor-out-of-place | reasoning |
|---|---|---|---|---|
| linalg-fuse-elementwise-ops | 0 | 0 | 0 | Fused op reads A through the composed permuted map: same 3,840 strided accesses. Allocations: -1 (stage-1 tensor.empty deleted with the producer) +1 (RemoveOutsDependency replaces %D, unread by stage 2's body, with a fresh tensor.empty) = 0. Confidence medium (risk: pattern order). |
| linalg-fold-into-elementwise | 0 | 0 | 0 | Matches linalg.elementwise fed by linalg.transpose only; k3_elemwise_chain has only linalg.generic. Confidence high. |
