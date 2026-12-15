; ModuleID = 'variants/ROWS3072_COLS5120/k3_elemwise_chain.fold-fuse.before-linalg-fuse-elementwise-ops/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #0

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @elementwise_chain(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr readonly captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20, ptr readnone captures(none) %21, ptr writeonly captures(none) %22, i64 %23, i64 %24, i64 %25, i64 %26, i64 %27) local_unnamed_addr #2 {
  %29 = tail call dereferenceable_or_null(62914624) ptr @malloc(i64 62914624)
  %30 = ptrtoint ptr %29 to i64
  %31 = add i64 %30, 63
  %32 = and i64 %31, -64
  %33 = inttoptr i64 %32 to ptr
  br label %.preheader3

.preheader3:                                      ; preds = %28, %46
  %34 = phi i64 [ 0, %28 ], [ %47, %46 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %34
  %35 = mul nuw nsw i64 %34, 5120
  br label %36

36:                                               ; preds = %.preheader3, %36
  %37 = phi i64 [ 0, %.preheader3 ], [ %44, %36 ]
  %.idx = mul nuw nsw i64 %37, 12288
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %38 = load float, ptr %gep, align 4
  %39 = add nuw nsw i64 %37, %35
  %40 = getelementptr inbounds nuw float, ptr %8, i64 %39
  %41 = load float, ptr %40, align 4
  %42 = fadd float %38, %41
  %43 = getelementptr inbounds nuw float, ptr %33, i64 %39
  store float %42, ptr %43, align 4
  %44 = add nuw nsw i64 %37, 1
  %45 = icmp samesign ult i64 %37, 5119
  br i1 %45, label %36, label %46

46:                                               ; preds = %36
  %47 = add nuw nsw i64 %34, 1
  %48 = icmp samesign ult i64 %34, 3071
  br i1 %48, label %.preheader3, label %.preheader

.preheader:                                       ; preds = %46, %62
  %49 = phi i64 [ %63, %62 ], [ 0, %46 ]
  %50 = mul nuw nsw i64 %49, 5120
  br label %51

51:                                               ; preds = %.preheader, %51
  %52 = phi i64 [ 0, %.preheader ], [ %60, %51 ]
  %53 = add nuw nsw i64 %52, %50
  %54 = getelementptr inbounds nuw float, ptr %33, i64 %53
  %55 = load float, ptr %54, align 4
  %56 = getelementptr inbounds nuw float, ptr %15, i64 %53
  %57 = load float, ptr %56, align 4
  %58 = fmul float %55, %57
  %59 = getelementptr inbounds nuw float, ptr %22, i64 %53
  store float %58, ptr %59, align 4
  %60 = add nuw nsw i64 %52, 1
  %61 = icmp samesign ult i64 %52, 5119
  br i1 %61, label %51, label %62

62:                                               ; preds = %51
  %63 = add nuw nsw i64 %49, 1
  %64 = icmp samesign ult i64 %49, 3071
  br i1 %64, label %.preheader, label %65

65:                                               ; preds = %62
  tail call void @free(ptr %29)
  ret void
}

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @_mlir_ciface_elementwise_chain(ptr readonly captures(none) %0, ptr readonly captures(none) %1, ptr readonly captures(none) %2, ptr readonly captures(none) %3) local_unnamed_addr #2 {
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  %.elt46 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %.unpack47 = load ptr, ptr %.elt46, align 8
  %5 = tail call dereferenceable_or_null(62914624) ptr @malloc(i64 62914624)
  %6 = ptrtoint ptr %5 to i64
  %7 = add i64 %6, 63
  %8 = and i64 %7, -64
  %9 = inttoptr i64 %8 to ptr
  br label %.preheader3.i

.preheader3.i:                                    ; preds = %22, %4
  %10 = phi i64 [ 0, %4 ], [ %23, %22 ]
  %invariant.gep.i = getelementptr float, ptr %.unpack2, i64 %10
  %11 = mul nuw nsw i64 %10, 5120
  br label %12

12:                                               ; preds = %12, %.preheader3.i
  %13 = phi i64 [ 0, %.preheader3.i ], [ %20, %12 ]
  %.idx.i = mul nuw nsw i64 %13, 12288
  %gep.i = getelementptr i8, ptr %invariant.gep.i, i64 %.idx.i
  %14 = load float, ptr %gep.i, align 4
  %15 = add nuw nsw i64 %13, %11
  %16 = getelementptr inbounds nuw float, ptr %.unpack17, i64 %15
  %17 = load float, ptr %16, align 4
  %18 = fadd float %14, %17
  %19 = getelementptr inbounds nuw float, ptr %9, i64 %15
  store float %18, ptr %19, align 4
  %20 = add nuw nsw i64 %13, 1
  %21 = icmp samesign ult i64 %13, 5119
  br i1 %21, label %12, label %22

22:                                               ; preds = %12
  %23 = add nuw nsw i64 %10, 1
  %24 = icmp samesign ult i64 %10, 3071
  br i1 %24, label %.preheader3.i, label %.preheader.i

.preheader.i:                                     ; preds = %22, %38
  %25 = phi i64 [ %39, %38 ], [ 0, %22 ]
  %26 = mul nuw nsw i64 %25, 5120
  br label %27

27:                                               ; preds = %27, %.preheader.i
  %28 = phi i64 [ 0, %.preheader.i ], [ %36, %27 ]
  %29 = add nuw nsw i64 %28, %26
  %30 = getelementptr inbounds nuw float, ptr %9, i64 %29
  %31 = load float, ptr %30, align 4
  %32 = getelementptr inbounds nuw float, ptr %.unpack32, i64 %29
  %33 = load float, ptr %32, align 4
  %34 = fmul float %31, %33
  %35 = getelementptr inbounds nuw float, ptr %.unpack47, i64 %29
  store float %34, ptr %35, align 4
  %36 = add nuw nsw i64 %28, 1
  %37 = icmp samesign ult i64 %28, 5119
  br i1 %37, label %27, label %38

38:                                               ; preds = %27
  %39 = add nuw nsw i64 %25, 1
  %40 = icmp samesign ult i64 %25, 3071
  br i1 %40, label %.preheader.i, label %elementwise_chain.exit

elementwise_chain.exit:                           ; preds = %38
  tail call void @free(ptr %5)
  ret void
}

attributes #0 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #2 = { nounwind memory(readwrite, target_mem0: none, target_mem1: none) }

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
