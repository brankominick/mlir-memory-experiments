; ModuleID = 'variants/ROWS3072_COLS5120/k3_elemwise_chain.fold-fuse.after-linalg-fuse-elementwise-ops/kernel.ll'
source_filename = "LLVMDialectModule"

declare ptr @malloc(i64)

define { ptr, ptr, i64, [2 x i64], [2 x i64] } @elementwise_chain(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20, ptr %21, ptr %22, i64 %23, i64 %24, i64 %25, i64 %26, i64 %27) {
  %29 = call ptr @malloc(i64 62914624)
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
  %39 = add nuw nsw i64 %35, %37
  %40 = getelementptr inbounds nuw float, ptr %8, i64 %39
  %41 = load float, ptr %40, align 4
  %42 = getelementptr inbounds nuw float, ptr %15, i64 %39
  %43 = load float, ptr %42, align 4
  %44 = fadd float %38, %41
  %45 = fmul float %44, %43
  %46 = getelementptr inbounds nuw float, ptr %33, i64 %39
  store float %45, ptr %46, align 4
  %47 = add nuw nsw i64 %37, 1
  %48 = icmp samesign ult i64 %47, 5120
  br i1 %48, label %36, label %49

49:                                               ; preds = %36
  %50 = add nuw nsw i64 %34, 1
  %51 = icmp samesign ult i64 %50, 3072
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

define void @_mlir_ciface_elementwise_chain(ptr %0, ptr %1, ptr %2, ptr %3, ptr %4) {
  %.unpack = load ptr, ptr %1, align 8
  %.elt1 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt3 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %.unpack4 = load i64, ptr %.elt3, align 8
  %.elt5 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %.unpack6.unpack = load i64, ptr %.elt5, align 8
  %.unpack6.elt9 = getelementptr inbounds nuw i8, ptr %1, i64 32
  %.unpack6.unpack10 = load i64, ptr %.unpack6.elt9, align 8
  %.elt7 = getelementptr inbounds nuw i8, ptr %1, i64 40
  %.unpack8.unpack = load i64, ptr %.elt7, align 8
  %.unpack8.elt12 = getelementptr inbounds nuw i8, ptr %1, i64 48
  %.unpack8.unpack13 = load i64, ptr %.unpack8.elt12, align 8
  %.unpack15 = load ptr, ptr %2, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt18 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %.unpack19 = load i64, ptr %.elt18, align 8
  %.elt20 = getelementptr inbounds nuw i8, ptr %2, i64 24
  %.unpack21.unpack = load i64, ptr %.elt20, align 8
  %.unpack21.elt24 = getelementptr inbounds nuw i8, ptr %2, i64 32
  %.unpack21.unpack25 = load i64, ptr %.unpack21.elt24, align 8
  %.elt22 = getelementptr inbounds nuw i8, ptr %2, i64 40
  %.unpack23.unpack = load i64, ptr %.elt22, align 8
  %.unpack23.elt27 = getelementptr inbounds nuw i8, ptr %2, i64 48
  %.unpack23.unpack28 = load i64, ptr %.unpack23.elt27, align 8
  %.unpack30 = load ptr, ptr %3, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  %.elt33 = getelementptr inbounds nuw i8, ptr %3, i64 16
  %.unpack34 = load i64, ptr %.elt33, align 8
  %.elt35 = getelementptr inbounds nuw i8, ptr %3, i64 24
  %.unpack36.unpack = load i64, ptr %.elt35, align 8
  %.unpack36.elt39 = getelementptr inbounds nuw i8, ptr %3, i64 32
  %.unpack36.unpack40 = load i64, ptr %.unpack36.elt39, align 8
  %.elt37 = getelementptr inbounds nuw i8, ptr %3, i64 40
  %.unpack38.unpack = load i64, ptr %.elt37, align 8
  %.unpack38.elt42 = getelementptr inbounds nuw i8, ptr %3, i64 48
  %.unpack38.unpack43 = load i64, ptr %.unpack38.elt42, align 8
  %.unpack45 = load ptr, ptr %4, align 8
  %.elt46 = getelementptr inbounds nuw i8, ptr %4, i64 8
  %.unpack47 = load ptr, ptr %.elt46, align 8
  %.elt48 = getelementptr inbounds nuw i8, ptr %4, i64 16
  %.unpack49 = load i64, ptr %.elt48, align 8
  %.elt50 = getelementptr inbounds nuw i8, ptr %4, i64 24
  %.unpack51.unpack = load i64, ptr %.elt50, align 8
  %.unpack51.elt54 = getelementptr inbounds nuw i8, ptr %4, i64 32
  %.unpack51.unpack55 = load i64, ptr %.unpack51.elt54, align 8
  %.elt52 = getelementptr inbounds nuw i8, ptr %4, i64 40
  %.unpack53.unpack = load i64, ptr %.elt52, align 8
  %.unpack53.elt57 = getelementptr inbounds nuw i8, ptr %4, i64 48
  %.unpack53.unpack58 = load i64, ptr %.unpack53.elt57, align 8
  %6 = call { ptr, ptr, i64, [2 x i64], [2 x i64] } @elementwise_chain(ptr %.unpack, ptr %.unpack2, i64 %.unpack4, i64 %.unpack6.unpack, i64 %.unpack6.unpack10, i64 %.unpack8.unpack, i64 %.unpack8.unpack13, ptr %.unpack15, ptr %.unpack17, i64 %.unpack19, i64 %.unpack21.unpack, i64 %.unpack21.unpack25, i64 %.unpack23.unpack, i64 %.unpack23.unpack28, ptr %.unpack30, ptr %.unpack32, i64 %.unpack34, i64 %.unpack36.unpack, i64 %.unpack36.unpack40, i64 %.unpack38.unpack, i64 %.unpack38.unpack43, ptr %.unpack45, ptr %.unpack47, i64 %.unpack49, i64 %.unpack51.unpack, i64 %.unpack51.unpack55, i64 %.unpack53.unpack, i64 %.unpack53.unpack58)
  %.elt = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 0
  store ptr %.elt, ptr %0, align 8
  %.repack60 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.elt61 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 1
  store ptr %.elt61, ptr %.repack60, align 8
  %.repack62 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %.elt63 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 2
  store i64 %.elt63, ptr %.repack62, align 8
  %.repack64 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %.elt65 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 3
  %.elt65.elt = extractvalue [2 x i64] %.elt65, 0
  store i64 %.elt65.elt, ptr %.repack64, align 8
  %.repack64.repack68 = getelementptr inbounds nuw i8, ptr %0, i64 32
  %.elt65.elt69 = extractvalue [2 x i64] %.elt65, 1
  store i64 %.elt65.elt69, ptr %.repack64.repack68, align 8
  %.repack66 = getelementptr inbounds nuw i8, ptr %0, i64 40
  %.elt67 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 4
  %.elt67.elt = extractvalue [2 x i64] %.elt67, 0
  store i64 %.elt67.elt, ptr %.repack66, align 8
  %.repack66.repack70 = getelementptr inbounds nuw i8, ptr %0, i64 48
  %.elt67.elt71 = extractvalue [2 x i64] %.elt67, 1
  store i64 %.elt67.elt71, ptr %.repack66.repack70, align 8
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
