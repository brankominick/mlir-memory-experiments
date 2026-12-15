; ModuleID = 'variants/ROWS4096_COLS6144/k2_transpose_add.tile-fuse.before-transform-interpreter-tile_add/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #0

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @transpose_elementwise(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr writeonly captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #2 {
  %22 = tail call dereferenceable_or_null(100663360) ptr @malloc(i64 100663360)
  %23 = ptrtoint ptr %22 to i64
  %24 = add i64 %23, 63
  %25 = and i64 %24, -64
  %26 = inttoptr i64 %25 to ptr
  br label %.preheader4

.preheader4:                                      ; preds = %21, %35
  %27 = phi i64 [ 0, %21 ], [ %36, %35 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %27
  %.idx2 = mul nuw nsw i64 %27, 24576
  %28 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx2
  br label %29

29:                                               ; preds = %.preheader4, %29
  %30 = phi i64 [ 0, %.preheader4 ], [ %33, %29 ]
  %.idx = shl nuw nsw i64 %30, 14
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %31 = load float, ptr %gep, align 4
  %32 = getelementptr inbounds nuw float, ptr %28, i64 %30
  store float %31, ptr %32, align 4
  %33 = add nuw nsw i64 %30, 1
  %34 = icmp samesign ult i64 %30, 6143
  br i1 %34, label %29, label %35

35:                                               ; preds = %29
  %36 = add nuw nsw i64 %27, 1
  %37 = icmp samesign ult i64 %27, 4095
  br i1 %37, label %.preheader4, label %.preheader

.preheader:                                       ; preds = %35, %51
  %38 = phi i64 [ %52, %51 ], [ 0, %35 ]
  %39 = mul nuw nsw i64 %38, 6144
  br label %40

40:                                               ; preds = %.preheader, %40
  %41 = phi i64 [ 0, %.preheader ], [ %49, %40 ]
  %42 = add nuw nsw i64 %41, %39
  %43 = getelementptr inbounds nuw float, ptr %26, i64 %42
  %44 = load float, ptr %43, align 4
  %45 = getelementptr inbounds nuw float, ptr %8, i64 %42
  %46 = load float, ptr %45, align 4
  %47 = fadd float %44, %46
  %48 = getelementptr inbounds nuw float, ptr %15, i64 %42
  store float %47, ptr %48, align 4
  %49 = add nuw nsw i64 %41, 1
  %50 = icmp samesign ult i64 %41, 6143
  br i1 %50, label %40, label %51

51:                                               ; preds = %40
  %52 = add nuw nsw i64 %38, 1
  %53 = icmp samesign ult i64 %38, 4095
  br i1 %53, label %.preheader, label %54

54:                                               ; preds = %51
  tail call void @free(ptr %22)
  ret void
}

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @_mlir_ciface_transpose_elementwise(ptr readonly captures(none) %0, ptr readonly captures(none) %1, ptr readonly captures(none) %2) local_unnamed_addr #2 {
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  %4 = tail call dereferenceable_or_null(100663360) ptr @malloc(i64 100663360)
  %5 = ptrtoint ptr %4 to i64
  %6 = add i64 %5, 63
  %7 = and i64 %6, -64
  %8 = inttoptr i64 %7 to ptr
  br label %.preheader4.i

.preheader4.i:                                    ; preds = %17, %3
  %9 = phi i64 [ 0, %3 ], [ %18, %17 ]
  %invariant.gep.i = getelementptr float, ptr %.unpack2, i64 %9
  %.idx2.i = mul nuw nsw i64 %9, 24576
  %10 = getelementptr inbounds nuw i8, ptr %8, i64 %.idx2.i
  br label %11

11:                                               ; preds = %11, %.preheader4.i
  %12 = phi i64 [ 0, %.preheader4.i ], [ %15, %11 ]
  %.idx.i = shl nuw nsw i64 %12, 14
  %gep.i = getelementptr i8, ptr %invariant.gep.i, i64 %.idx.i
  %13 = load float, ptr %gep.i, align 4
  %14 = getelementptr inbounds nuw float, ptr %10, i64 %12
  store float %13, ptr %14, align 4
  %15 = add nuw nsw i64 %12, 1
  %16 = icmp samesign ult i64 %12, 6143
  br i1 %16, label %11, label %17

17:                                               ; preds = %11
  %18 = add nuw nsw i64 %9, 1
  %19 = icmp samesign ult i64 %9, 4095
  br i1 %19, label %.preheader4.i, label %.preheader.i

.preheader.i:                                     ; preds = %17, %33
  %20 = phi i64 [ %34, %33 ], [ 0, %17 ]
  %21 = mul nuw nsw i64 %20, 6144
  br label %22

22:                                               ; preds = %22, %.preheader.i
  %23 = phi i64 [ 0, %.preheader.i ], [ %31, %22 ]
  %24 = add nuw nsw i64 %23, %21
  %25 = getelementptr inbounds nuw float, ptr %8, i64 %24
  %26 = load float, ptr %25, align 4
  %27 = getelementptr inbounds nuw float, ptr %.unpack17, i64 %24
  %28 = load float, ptr %27, align 4
  %29 = fadd float %26, %28
  %30 = getelementptr inbounds nuw float, ptr %.unpack32, i64 %24
  store float %29, ptr %30, align 4
  %31 = add nuw nsw i64 %23, 1
  %32 = icmp samesign ult i64 %23, 6143
  br i1 %32, label %22, label %33

33:                                               ; preds = %22
  %34 = add nuw nsw i64 %20, 1
  %35 = icmp samesign ult i64 %20, 4095
  br i1 %35, label %.preheader.i, label %transpose_elementwise.exit

transpose_elementwise.exit:                       ; preds = %33
  tail call void @free(ptr %4)
  ret void
}

attributes #0 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #2 = { nounwind memory(readwrite, target_mem0: none, target_mem1: none) }

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
