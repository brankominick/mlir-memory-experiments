; ModuleID = 'variants/M64_N96_K65536/k1_matmul_transposed.tile.after-transform-interpreter-tile_matmul/kernel.ll'
source_filename = "LLVMDialectModule"

define void @matmul_transposed(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) {
  br label %.preheader6

.preheader6:                                      ; preds = %21, %50
  %22 = phi i64 [ 0, %21 ], [ %51, %50 ]
  %23 = getelementptr float, ptr %1, i64 %22
  %.idx2 = mul nuw nsw i64 %22, 384
  %24 = getelementptr i8, ptr %15, i64 %.idx2
  br label %.preheader5

.preheader5:                                      ; preds = %.preheader6, %47
  %25 = phi i64 [ 0, %.preheader6 ], [ %48, %47 ]
  %26 = getelementptr float, ptr %8, i64 %25
  %27 = getelementptr float, ptr %24, i64 %25
  br label %.preheader4

.preheader4:                                      ; preds = %.preheader5, %44
  %28 = phi i64 [ 0, %.preheader5 ], [ %45, %44 ]
  %invariant.gep = getelementptr float, ptr %23, i64 %28
  %.idx3 = mul nuw nsw i64 %28, 384
  %29 = getelementptr inbounds nuw i8, ptr %27, i64 %.idx3
  br label %.preheader

.preheader:                                       ; preds = %.preheader4, %41
  %30 = phi i64 [ 0, %.preheader4 ], [ %42, %41 ]
  %invariant.gep7 = getelementptr float, ptr %26, i64 %30
  %31 = getelementptr inbounds nuw float, ptr %29, i64 %30
  %.promoted = load float, ptr %31, align 4
  br label %32

32:                                               ; preds = %.preheader, %32
  %33 = phi float [ %.promoted, %.preheader ], [ %38, %32 ]
  %34 = phi i64 [ 0, %.preheader ], [ %39, %32 ]
  %.idx = shl nuw nsw i64 %34, 8
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %35 = load float, ptr %gep, align 4
  %.idx1 = mul nuw nsw i64 %34, 384
  %gep8 = getelementptr i8, ptr %invariant.gep7, i64 %.idx1
  %36 = load float, ptr %gep8, align 4
  %37 = fmul float %35, %36
  %38 = fadd float %33, %37
  store float %38, ptr %31, align 4
  %39 = add nuw nsw i64 %34, 1
  %40 = icmp samesign ult i64 %39, 65536
  br i1 %40, label %32, label %41

41:                                               ; preds = %32
  %42 = add nuw nsw i64 %30, 1
  %43 = icmp samesign ult i64 %42, 24
  br i1 %43, label %.preheader, label %44

44:                                               ; preds = %41
  %45 = add nuw nsw i64 %28, 1
  %46 = icmp samesign ult i64 %45, 16
  br i1 %46, label %.preheader4, label %47

47:                                               ; preds = %44
  %48 = add nuw nsw i64 %25, 24
  %49 = icmp samesign ult i64 %48, 96
  br i1 %49, label %.preheader5, label %50

50:                                               ; preds = %47
  %51 = add nuw nsw i64 %22, 16
  %52 = icmp samesign ult i64 %51, 64
  br i1 %52, label %.preheader6, label %53

53:                                               ; preds = %50
  ret void
}

define void @_mlir_ciface_matmul_transposed(ptr %0, ptr %1, ptr %2) {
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
  call void @matmul_transposed(ptr %.unpack, ptr %.unpack2, i64 %.unpack4, i64 %.unpack6.unpack, i64 %.unpack6.unpack10, i64 %.unpack8.unpack, i64 %.unpack8.unpack13, ptr %.unpack15, ptr %.unpack17, i64 %.unpack19, i64 %.unpack21.unpack, i64 %.unpack21.unpack25, i64 %.unpack23.unpack, i64 %.unpack23.unpack28, ptr %.unpack30, ptr %.unpack32, i64 %.unpack34, i64 %.unpack36.unpack, i64 %.unpack36.unpack40, i64 %.unpack38.unpack, i64 %.unpack38.unpack43)
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
