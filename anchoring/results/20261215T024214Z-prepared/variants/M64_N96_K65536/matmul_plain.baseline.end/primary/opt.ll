; ModuleID = 'variants/M64_N96_K65536/matmul_plain.baseline.end/kernel.ll'
source_filename = "LLVMDialectModule"

define void @matmul_plain(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) {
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
  %28 = phi float [ %.promoted, %.preheader ], [ %34, %27 ]
  %29 = phi i64 [ 0, %.preheader ], [ %35, %27 ]
  %30 = getelementptr inbounds nuw float, ptr %23, i64 %29
  %31 = load float, ptr %30, align 4
  %.idx1 = mul nuw nsw i64 %29, 384
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx1
  %32 = load float, ptr %gep, align 4
  %33 = fmul float %31, %32
  %34 = fadd float %28, %33
  store float %34, ptr %26, align 4
  %35 = add nuw nsw i64 %29, 1
  %36 = icmp samesign ult i64 %35, 65536
  br i1 %36, label %27, label %37

37:                                               ; preds = %27
  %38 = add nuw nsw i64 %25, 1
  %39 = icmp samesign ult i64 %38, 96
  br i1 %39, label %.preheader, label %40

40:                                               ; preds = %37
  %41 = add nuw nsw i64 %22, 1
  %42 = icmp samesign ult i64 %41, 64
  br i1 %42, label %.preheader3, label %43

43:                                               ; preds = %40
  ret void
}

define void @_mlir_ciface_matmul_plain(ptr %0, ptr %1, ptr %2) {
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
  call void @matmul_plain(ptr %.unpack, ptr %.unpack2, i64 %.unpack4, i64 %.unpack6.unpack, i64 %.unpack6.unpack10, i64 %.unpack8.unpack, i64 %.unpack8.unpack13, ptr %.unpack15, ptr %.unpack17, i64 %.unpack19, i64 %.unpack21.unpack, i64 %.unpack21.unpack25, i64 %.unpack23.unpack, i64 %.unpack23.unpack28, ptr %.unpack30, ptr %.unpack32, i64 %.unpack34, i64 %.unpack36.unpack, i64 %.unpack36.unpack40, i64 %.unpack38.unpack, i64 %.unpack38.unpack43)
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
