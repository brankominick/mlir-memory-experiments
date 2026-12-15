; ModuleID = 'variants/ROWS4096_COLS6144/k2_transpose_add.fold-fuse.after-linalg-fold-into-elementwise/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define void @transpose_elementwise(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr writeonly captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #0 {
  br label %.preheader

.preheader:                                       ; preds = %21, %34
  %22 = phi i64 [ 0, %21 ], [ %35, %34 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %22
  %23 = mul nuw nsw i64 %22, 6144
  br label %24

24:                                               ; preds = %.preheader, %24
  %25 = phi i64 [ 0, %.preheader ], [ %32, %24 ]
  %.idx = shl nuw nsw i64 %25, 14
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %26 = load float, ptr %gep, align 4
  %27 = add nuw nsw i64 %25, %23
  %28 = getelementptr inbounds nuw float, ptr %8, i64 %27
  %29 = load float, ptr %28, align 4
  %30 = fadd float %26, %29
  %31 = getelementptr inbounds nuw float, ptr %15, i64 %27
  store float %30, ptr %31, align 4
  %32 = add nuw nsw i64 %25, 1
  %33 = icmp samesign ult i64 %25, 6143
  br i1 %33, label %24, label %34

34:                                               ; preds = %24
  %35 = add nuw nsw i64 %22, 1
  %36 = icmp samesign ult i64 %22, 4095
  br i1 %36, label %.preheader, label %37

37:                                               ; preds = %34
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem0: none, target_mem1: none)
define void @_mlir_ciface_transpose_elementwise(ptr readonly captures(none) %0, ptr readonly captures(none) %1, ptr readonly captures(none) %2) local_unnamed_addr #1 {
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  br label %.preheader.i

.preheader.i:                                     ; preds = %16, %3
  %4 = phi i64 [ 0, %3 ], [ %17, %16 ]
  %invariant.gep.i = getelementptr float, ptr %.unpack2, i64 %4
  %5 = mul nuw nsw i64 %4, 6144
  br label %6

6:                                                ; preds = %6, %.preheader.i
  %7 = phi i64 [ 0, %.preheader.i ], [ %14, %6 ]
  %.idx.i = shl nuw nsw i64 %7, 14
  %gep.i = getelementptr i8, ptr %invariant.gep.i, i64 %.idx.i
  %8 = load float, ptr %gep.i, align 4
  %9 = add nuw nsw i64 %7, %5
  %10 = getelementptr inbounds nuw float, ptr %.unpack17, i64 %9
  %11 = load float, ptr %10, align 4
  %12 = fadd float %8, %11
  %13 = getelementptr inbounds nuw float, ptr %.unpack32, i64 %9
  store float %12, ptr %13, align 4
  %14 = add nuw nsw i64 %7, 1
  %15 = icmp samesign ult i64 %7, 6143
  br i1 %15, label %6, label %16

16:                                               ; preds = %6
  %17 = add nuw nsw i64 %4, 1
  %18 = icmp samesign ult i64 %4, 4095
  br i1 %18, label %.preheader.i, label %transpose_elementwise.exit

transpose_elementwise.exit:                       ; preds = %16
  ret void
}

attributes #0 = { nofree norecurse nosync nounwind memory(argmem: readwrite) }
attributes #1 = { nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem0: none, target_mem1: none) }

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
