; ModuleID = 'variants/M64_N96_K65536/k1_matmul_transposed.tile.before-transform-interpreter-tile_matmul/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define void @matmul_transposed(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #0 {
  br label %.preheader3

.preheader3:                                      ; preds = %21, %38
  %22 = phi i64 [ 0, %21 ], [ %39, %38 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %22
  %.idx2 = mul nuw nsw i64 %22, 384
  %23 = getelementptr inbounds nuw i8, ptr %15, i64 %.idx2
  br label %.preheader

.preheader:                                       ; preds = %.preheader3, %35
  %24 = phi i64 [ 0, %.preheader3 ], [ %36, %35 ]
  %invariant.gep4 = getelementptr float, ptr %8, i64 %24
  %25 = getelementptr inbounds nuw float, ptr %23, i64 %24
  %.promoted = load float, ptr %25, align 4
  br label %26

26:                                               ; preds = %.preheader, %26
  %27 = phi i64 [ 0, %.preheader ], [ %33, %26 ]
  %28 = phi float [ %.promoted, %.preheader ], [ %32, %26 ]
  %.idx = shl nuw nsw i64 %27, 8
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %29 = load float, ptr %gep, align 4
  %.idx1 = mul nuw nsw i64 %27, 384
  %gep5 = getelementptr i8, ptr %invariant.gep4, i64 %.idx1
  %30 = load float, ptr %gep5, align 4
  %31 = fmul float %29, %30
  %32 = fadd float %28, %31
  store float %32, ptr %25, align 4
  %33 = add nuw nsw i64 %27, 1
  %34 = icmp samesign ult i64 %27, 65535
  br i1 %34, label %26, label %35

35:                                               ; preds = %26
  %36 = add nuw nsw i64 %24, 1
  %37 = icmp samesign ult i64 %24, 95
  br i1 %37, label %.preheader, label %38

38:                                               ; preds = %35
  %39 = add nuw nsw i64 %22, 1
  %40 = icmp samesign ult i64 %22, 63
  br i1 %40, label %.preheader3, label %41

41:                                               ; preds = %38
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem0: none, target_mem1: none)
define void @_mlir_ciface_matmul_transposed(ptr readonly captures(none) %0, ptr readonly captures(none) %1, ptr readonly captures(none) %2) local_unnamed_addr #1 {
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  br label %.preheader3.i

.preheader3.i:                                    ; preds = %20, %3
  %4 = phi i64 [ 0, %3 ], [ %21, %20 ]
  %invariant.gep.i = getelementptr float, ptr %.unpack2, i64 %4
  %.idx2.i = mul nuw nsw i64 %4, 384
  %5 = getelementptr inbounds nuw i8, ptr %.unpack32, i64 %.idx2.i
  br label %.preheader.i

.preheader.i:                                     ; preds = %17, %.preheader3.i
  %6 = phi i64 [ 0, %.preheader3.i ], [ %18, %17 ]
  %invariant.gep4.i = getelementptr float, ptr %.unpack17, i64 %6
  %7 = getelementptr inbounds nuw float, ptr %5, i64 %6
  %.promoted.i = load float, ptr %7, align 4
  br label %8

8:                                                ; preds = %8, %.preheader.i
  %9 = phi i64 [ 0, %.preheader.i ], [ %15, %8 ]
  %10 = phi float [ %.promoted.i, %.preheader.i ], [ %14, %8 ]
  %.idx.i = shl nuw nsw i64 %9, 8
  %gep.i = getelementptr i8, ptr %invariant.gep.i, i64 %.idx.i
  %11 = load float, ptr %gep.i, align 4
  %.idx1.i = mul nuw nsw i64 %9, 384
  %gep5.i = getelementptr i8, ptr %invariant.gep4.i, i64 %.idx1.i
  %12 = load float, ptr %gep5.i, align 4
  %13 = fmul float %11, %12
  %14 = fadd float %10, %13
  store float %14, ptr %7, align 4
  %15 = add nuw nsw i64 %9, 1
  %16 = icmp samesign ult i64 %9, 65535
  br i1 %16, label %8, label %17

17:                                               ; preds = %8
  %18 = add nuw nsw i64 %6, 1
  %19 = icmp samesign ult i64 %6, 95
  br i1 %19, label %.preheader.i, label %20

20:                                               ; preds = %17
  %21 = add nuw nsw i64 %4, 1
  %22 = icmp samesign ult i64 %4, 63
  br i1 %22, label %.preheader3.i, label %matmul_transposed.exit

matmul_transposed.exit:                           ; preds = %20
  ret void
}

attributes #0 = { nofree norecurse nosync nounwind memory(argmem: readwrite) }
attributes #1 = { nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem0: none, target_mem1: none) }

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
