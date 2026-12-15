; ModuleID = 'variants/ROWS3072_COLS5120/k3_elemwise_chain.fold-fuse.before-linalg-fuse-elementwise-ops/kernel.ll'
source_filename = "LLVMDialectModule"

declare void @free(ptr)

declare ptr @malloc(i64)

define void @elementwise_chain(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20, ptr %21, ptr %22, i64 %23, i64 %24, i64 %25, i64 %26, i64 %27) {
  %29 = call ptr @malloc(i64 62914624)
  %30 = ptrtoint ptr %29 to i64
  %31 = add i64 %30, 63
  %32 = and i64 %31, -64
  %33 = inttoptr i64 %32 to ptr
  br label %.preheader2

.preheader2:                                      ; preds = %28, %46
  %34 = phi i64 [ 0, %28 ], [ %47, %46 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %34
  %35 = mul nuw nsw i64 %34, 5120
  br label %36

.preheader1:                                      ; preds = %46
  br label %.preheader

36:                                               ; preds = %.preheader2, %36
  %37 = phi i64 [ 0, %.preheader2 ], [ %44, %36 ]
  %.idx = mul nuw nsw i64 %37, 12288
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %38 = load float, ptr %gep, align 4
  %39 = add nuw nsw i64 %35, %37
  %40 = getelementptr inbounds nuw float, ptr %8, i64 %39
  %41 = load float, ptr %40, align 4
  %42 = fadd float %38, %41
  %43 = getelementptr inbounds nuw float, ptr %33, i64 %39
  store float %42, ptr %43, align 4
  %44 = add nuw nsw i64 %37, 1
  %45 = icmp samesign ult i64 %44, 5120
  br i1 %45, label %36, label %46

46:                                               ; preds = %36
  %47 = add nuw nsw i64 %34, 1
  %48 = icmp samesign ult i64 %47, 3072
  br i1 %48, label %.preheader2, label %.preheader1

.preheader:                                       ; preds = %.preheader1, %62
  %49 = phi i64 [ 0, %.preheader1 ], [ %63, %62 ]
  %50 = mul nuw nsw i64 %49, 5120
  br label %51

51:                                               ; preds = %.preheader, %51
  %52 = phi i64 [ 0, %.preheader ], [ %60, %51 ]
  %53 = add nuw nsw i64 %50, %52
  %54 = getelementptr inbounds nuw float, ptr %33, i64 %53
  %55 = load float, ptr %54, align 4
  %56 = getelementptr inbounds nuw float, ptr %15, i64 %53
  %57 = load float, ptr %56, align 4
  %58 = fmul float %55, %57
  %59 = getelementptr inbounds nuw float, ptr %22, i64 %53
  store float %58, ptr %59, align 4
  %60 = add nuw nsw i64 %52, 1
  %61 = icmp samesign ult i64 %60, 5120
  br i1 %61, label %51, label %62

62:                                               ; preds = %51
  %63 = add nuw nsw i64 %49, 1
  %64 = icmp samesign ult i64 %63, 3072
  br i1 %64, label %.preheader, label %65

65:                                               ; preds = %62
  call void @free(ptr %29)
  ret void
}

define void @_mlir_ciface_elementwise_chain(ptr %0, ptr %1, ptr %2, ptr %3) {
  %.unpack = load ptr, ptr %0, align 8
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt3 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %.unpack4 = load i64, ptr %.elt3, align 8
  %.elt5 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %.unpack6.unpack = load i64, ptr %.elt5, align 8
  %.unpack6.elt9 = getelementptr inbounds nuw i8, ptr %0, i64 32
  %.unpack6.unpack10 = load i64, ptr %.unpack6.elt9, align 8
  %.elt7 = getelementptr inbounds nuw i8, ptr %0, i64 40
  %.unpack8.unpack = load i64, ptr %.elt7, align 8
  %.unpack8.elt12 = getelementptr inbounds nuw i8, ptr %0, i64 48
  %.unpack8.unpack13 = load i64, ptr %.unpack8.elt12, align 8
  %.unpack15 = load ptr, ptr %1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt18 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %.unpack19 = load i64, ptr %.elt18, align 8
  %.elt20 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %.unpack21.unpack = load i64, ptr %.elt20, align 8
  %.unpack21.elt24 = getelementptr inbounds nuw i8, ptr %1, i64 32
  %.unpack21.unpack25 = load i64, ptr %.unpack21.elt24, align 8
  %.elt22 = getelementptr inbounds nuw i8, ptr %1, i64 40
  %.unpack23.unpack = load i64, ptr %.elt22, align 8
  %.unpack23.elt27 = getelementptr inbounds nuw i8, ptr %1, i64 48
  %.unpack23.unpack28 = load i64, ptr %.unpack23.elt27, align 8
  %.unpack30 = load ptr, ptr %2, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  %.elt33 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %.unpack34 = load i64, ptr %.elt33, align 8
  %.elt35 = getelementptr inbounds nuw i8, ptr %2, i64 24
  %.unpack36.unpack = load i64, ptr %.elt35, align 8
  %.unpack36.elt39 = getelementptr inbounds nuw i8, ptr %2, i64 32
  %.unpack36.unpack40 = load i64, ptr %.unpack36.elt39, align 8
  %.elt37 = getelementptr inbounds nuw i8, ptr %2, i64 40
  %.unpack38.unpack = load i64, ptr %.elt37, align 8
  %.unpack38.elt42 = getelementptr inbounds nuw i8, ptr %2, i64 48
  %.unpack38.unpack43 = load i64, ptr %.unpack38.elt42, align 8
  %.unpack45 = load ptr, ptr %3, align 8
  %.elt46 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %.unpack47 = load ptr, ptr %.elt46, align 8
  %.elt48 = getelementptr inbounds nuw i8, ptr %3, i64 16
  %.unpack49 = load i64, ptr %.elt48, align 8
  %.elt50 = getelementptr inbounds nuw i8, ptr %3, i64 24
  %.unpack51.unpack = load i64, ptr %.elt50, align 8
  %.unpack51.elt54 = getelementptr inbounds nuw i8, ptr %3, i64 32
  %.unpack51.unpack55 = load i64, ptr %.unpack51.elt54, align 8
  %.elt52 = getelementptr inbounds nuw i8, ptr %3, i64 40
  %.unpack53.unpack = load i64, ptr %.elt52, align 8
  %.unpack53.elt57 = getelementptr inbounds nuw i8, ptr %3, i64 48
  %.unpack53.unpack58 = load i64, ptr %.unpack53.elt57, align 8
  call void @elementwise_chain(ptr %.unpack, ptr %.unpack2, i64 %.unpack4, i64 %.unpack6.unpack, i64 %.unpack6.unpack10, i64 %.unpack8.unpack, i64 %.unpack8.unpack13, ptr %.unpack15, ptr %.unpack17, i64 %.unpack19, i64 %.unpack21.unpack, i64 %.unpack21.unpack25, i64 %.unpack23.unpack, i64 %.unpack23.unpack28, ptr %.unpack30, ptr %.unpack32, i64 %.unpack34, i64 %.unpack36.unpack, i64 %.unpack36.unpack40, i64 %.unpack38.unpack, i64 %.unpack38.unpack43, ptr %.unpack45, ptr %.unpack47, i64 %.unpack49, i64 %.unpack51.unpack, i64 %.unpack51.unpack55, i64 %.unpack53.unpack, i64 %.unpack53.unpack58)
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
