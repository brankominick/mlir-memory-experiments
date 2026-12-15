; ModuleID = 'variants/M64_N96_K65536/matmul_plain.baseline.end/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define void @matmul_plain(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #0 {
  br label %.preheader3

.preheader3:                                      ; preds = %21, %40
  %22 = phi i64 [ 0, %21 ], [ %41, %40 ]
  %.idx = shl nuw nsw i64 %22, 18
  %23 = getelementptr inbounds nuw i8, ptr %1, i64 %.idx
  %.idx2 = mul nuw nsw i64 %22, 384
  %24 = getelementptr inbounds nuw i8, ptr %15, i64 %.idx2
  br label %.preheader

.preheader:                                       ; preds = %.preheader3, %37
  %25 = phi i64 [ 0, %.preheader3 ], [ %38, %37 ]
  %invariant.gep = getelementptr float, ptr %8, i64 %25
  %26 = getelementptr inbounds nuw float, ptr %24, i64 %25
  %.promoted = load float, ptr %26, align 4
  br label %27

27:                                               ; preds = %.preheader, %27
  %28 = phi i64 [ 0, %.preheader ], [ %35, %27 ]
  %29 = phi float [ %.promoted, %.preheader ], [ %34, %27 ]
  %30 = getelementptr inbounds nuw float, ptr %23, i64 %28
  %31 = load float, ptr %30, align 4
  %.idx1 = mul nuw nsw i64 %28, 384
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx1
  %32 = load float, ptr %gep, align 4
  %33 = fmul float %31, %32
  %34 = fadd float %29, %33
  store float %34, ptr %26, align 4
  %35 = add nuw nsw i64 %28, 1
  %36 = icmp samesign ult i64 %28, 65535
  br i1 %36, label %27, label %37

37:                                               ; preds = %27
  %38 = add nuw nsw i64 %25, 1
  %39 = icmp samesign ult i64 %25, 95
  br i1 %39, label %.preheader, label %40

40:                                               ; preds = %37
  %41 = add nuw nsw i64 %22, 1
  %42 = icmp samesign ult i64 %22, 63
  br i1 %42, label %.preheader3, label %43

43:                                               ; preds = %40
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem0: none, target_mem1: none)
define void @_mlir_ciface_matmul_plain(ptr readonly captures(none) %0, ptr readonly captures(none) %1, ptr readonly captures(none) %2) local_unnamed_addr #1 {
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  br label %.preheader3.i

.preheader3.i:                                    ; preds = %22, %3
  %4 = phi i64 [ 0, %3 ], [ %23, %22 ]
  %.idx.i = shl nuw nsw i64 %4, 18
  %5 = getelementptr inbounds nuw i8, ptr %.unpack2, i64 %.idx.i
  %.idx2.i = mul nuw nsw i64 %4, 384
  %6 = getelementptr inbounds nuw i8, ptr %.unpack32, i64 %.idx2.i
  br label %.preheader.i

.preheader.i:                                     ; preds = %19, %.preheader3.i
  %7 = phi i64 [ 0, %.preheader3.i ], [ %20, %19 ]
  %invariant.gep.i = getelementptr float, ptr %.unpack17, i64 %7
  %8 = getelementptr inbounds nuw float, ptr %6, i64 %7
  %.promoted.i = load float, ptr %8, align 4
  br label %9

9:                                                ; preds = %9, %.preheader.i
  %10 = phi i64 [ 0, %.preheader.i ], [ %17, %9 ]
  %11 = phi float [ %.promoted.i, %.preheader.i ], [ %16, %9 ]
  %12 = getelementptr inbounds nuw float, ptr %5, i64 %10
  %13 = load float, ptr %12, align 4
  %.idx1.i = mul nuw nsw i64 %10, 384
  %gep.i = getelementptr i8, ptr %invariant.gep.i, i64 %.idx1.i
  %14 = load float, ptr %gep.i, align 4
  %15 = fmul float %13, %14
  %16 = fadd float %11, %15
  store float %16, ptr %8, align 4
  %17 = add nuw nsw i64 %10, 1
  %18 = icmp samesign ult i64 %10, 65535
  br i1 %18, label %9, label %19

19:                                               ; preds = %9
  %20 = add nuw nsw i64 %7, 1
  %21 = icmp samesign ult i64 %7, 95
  br i1 %21, label %.preheader.i, label %22

22:                                               ; preds = %19
  %23 = add nuw nsw i64 %4, 1
  %24 = icmp samesign ult i64 %4, 63
  br i1 %24, label %.preheader3.i, label %matmul_plain.exit

matmul_plain.exit:                                ; preds = %22
  ret void
}

attributes #0 = { nofree norecurse nosync nounwind memory(argmem: readwrite) }
attributes #1 = { nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem0: none, target_mem1: none) }

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
