; ModuleID = 'variants/ROWS3072_COLS5120/k3_elemwise_chain.fold-fuse.after-linalg-fuse-elementwise-ops/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #0

; Function Attrs: nofree nounwind memory(write, argmem: readwrite, inaccessiblemem: readwrite, target_mem0: none, target_mem1: none)
define { ptr, ptr, i64, [2 x i64], [2 x i64] } @elementwise_chain(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr readonly captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20, ptr readnone captures(none) %21, ptr readnone captures(none) %22, i64 %23, i64 %24, i64 %25, i64 %26, i64 %27) local_unnamed_addr #1 {
  %29 = tail call dereferenceable_or_null(62914624) ptr @malloc(i64 62914624)
  %30 = ptrtoint ptr %29 to i64
  %31 = add i64 %30, 63
  %32 = and i64 %31, -64
  %33 = inttoptr i64 %32 to ptr
  br label %.preheader

.preheader:                                       ; preds = %28, %49
  %34 = phi i64 [ 0, %28 ], [ %50, %49 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %34
  %35 = mul nuw nsw i64 %34, 5120
  br label %36

36:                                               ; preds = %.preheader, %36
  %37 = phi i64 [ 0, %.preheader ], [ %47, %36 ]
  %.idx = mul nuw nsw i64 %37, 12288
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %38 = load float, ptr %gep, align 4
  %39 = add nuw nsw i64 %37, %35
  %40 = getelementptr inbounds nuw float, ptr %8, i64 %39
  %41 = load float, ptr %40, align 4
  %42 = getelementptr inbounds nuw float, ptr %15, i64 %39
  %43 = load float, ptr %42, align 4
  %44 = fadd float %38, %41
  %45 = fmul float %44, %43
  %46 = getelementptr inbounds nuw float, ptr %33, i64 %39
  store float %45, ptr %46, align 4
  %47 = add nuw nsw i64 %37, 1
  %48 = icmp samesign ult i64 %37, 5119
  br i1 %48, label %36, label %49

49:                                               ; preds = %36
  %50 = add nuw nsw i64 %34, 1
  %51 = icmp samesign ult i64 %34, 3071
  br i1 %51, label %.preheader, label %52

52:                                               ; preds = %49
  %53 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %29, 0
  %54 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %53, ptr %33, 1
  %55 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %54, i64 0, 2
  %56 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %55, i64 3072, 3, 0
  %57 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %56, i64 5120, 3, 1
  %58 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %57, i64 5120, 4, 0
  %59 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %58, i64 1, 4, 1
  ret { ptr, ptr, i64, [2 x i64], [2 x i64] } %59
}

; Function Attrs: nofree nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @_mlir_ciface_elementwise_chain(ptr writeonly captures(none) %0, ptr readonly captures(none) %1, ptr readonly captures(none) %2, ptr readonly captures(none) %3, ptr readonly captures(none) %4) local_unnamed_addr #2 {
  %.elt1 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  %6 = tail call dereferenceable_or_null(62914624) ptr @malloc(i64 62914624)
  %7 = ptrtoint ptr %6 to i64
  %8 = add i64 %7, 63
  %9 = and i64 %8, -64
  %10 = inttoptr i64 %9 to ptr
  br label %.preheader.i

.preheader.i:                                     ; preds = %26, %5
  %11 = phi i64 [ 0, %5 ], [ %27, %26 ]
  %invariant.gep.i = getelementptr float, ptr %.unpack2, i64 %11
  %12 = mul nuw nsw i64 %11, 5120
  br label %13

13:                                               ; preds = %13, %.preheader.i
  %14 = phi i64 [ 0, %.preheader.i ], [ %24, %13 ]
  %.idx.i = mul nuw nsw i64 %14, 12288
  %gep.i = getelementptr i8, ptr %invariant.gep.i, i64 %.idx.i
  %15 = load float, ptr %gep.i, align 4
  %16 = add nuw nsw i64 %14, %12
  %17 = getelementptr inbounds nuw float, ptr %.unpack17, i64 %16
  %18 = load float, ptr %17, align 4
  %19 = getelementptr inbounds nuw float, ptr %.unpack32, i64 %16
  %20 = load float, ptr %19, align 4
  %21 = fadd float %15, %18
  %22 = fmul float %21, %20
  %23 = getelementptr inbounds nuw float, ptr %10, i64 %16
  store float %22, ptr %23, align 4
  %24 = add nuw nsw i64 %14, 1
  %25 = icmp samesign ult i64 %14, 5119
  br i1 %25, label %13, label %26

26:                                               ; preds = %13
  %27 = add nuw nsw i64 %11, 1
  %28 = icmp samesign ult i64 %11, 3071
  br i1 %28, label %.preheader.i, label %elementwise_chain.exit

elementwise_chain.exit:                           ; preds = %26
  store ptr %6, ptr %0, align 8
  %.repack60 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store ptr %10, ptr %.repack60, align 8
  %.repack62 = getelementptr inbounds nuw i8, ptr %0, i64 16
  store i64 0, ptr %.repack62, align 8
  %.repack64 = getelementptr inbounds nuw i8, ptr %0, i64 24
  store i64 3072, ptr %.repack64, align 8
  %.repack64.repack68 = getelementptr inbounds nuw i8, ptr %0, i64 32
  store i64 5120, ptr %.repack64.repack68, align 8
  %.repack66 = getelementptr inbounds nuw i8, ptr %0, i64 40
  store i64 5120, ptr %.repack66, align 8
  %.repack66.repack70 = getelementptr inbounds nuw i8, ptr %0, i64 48
  store i64 1, ptr %.repack66.repack70, align 8
  ret void
}

attributes #0 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #1 = { nofree nounwind memory(write, argmem: readwrite, inaccessiblemem: readwrite, target_mem0: none, target_mem1: none) }
attributes #2 = { nofree nounwind memory(readwrite, target_mem0: none, target_mem1: none) }

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
