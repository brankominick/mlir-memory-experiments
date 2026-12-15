; ModuleID = 'variants/ROWS4096_COLS6144/k2_transpose_add.tile-fuse.end/kernel.ll'
source_filename = "LLVMDialectModule"

declare void @free(ptr)

declare ptr @malloc(i64)

define void @transpose_elementwise(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) {
  br label %.preheader6

.preheader6:                                      ; preds = %21, %67
  %22 = phi i64 [ 0, %21 ], [ %68, %67 ]
  %.idx2 = shl i64 %22, 7
  %invariant.gep7 = getelementptr i8, ptr %1, i64 %.idx2
  %23 = mul nuw nsw i64 %22, 196608
  br label %24

24:                                               ; preds = %.preheader6, %64
  %25 = phi i64 [ 0, %.preheader6 ], [ %65, %64 ]
  %26 = call ptr @malloc(i64 4160)
  %27 = ptrtoint ptr %26 to i64
  %28 = add i64 %27, 63
  %29 = and i64 %28, -64
  %30 = inttoptr i64 %29 to ptr
  %.idx1 = shl i64 %25, 19
  %gep8 = getelementptr i8, ptr %invariant.gep7, i64 %.idx1
  br label %.preheader5

.preheader5:                                      ; preds = %24, %39
  %31 = phi i64 [ 0, %24 ], [ %40, %39 ]
  %invariant.gep = getelementptr float, ptr %gep8, i64 %31
  %.idx4 = shl nuw nsw i64 %31, 7
  %32 = getelementptr inbounds nuw i8, ptr %30, i64 %.idx4
  br label %33

33:                                               ; preds = %.preheader5, %33
  %34 = phi i64 [ 0, %.preheader5 ], [ %37, %33 ]
  %.idx3 = shl nuw nsw i64 %34, 14
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx3
  %35 = load float, ptr %gep, align 4
  %36 = getelementptr inbounds nuw float, ptr %32, i64 %34
  store float %35, ptr %36, align 4
  %37 = add nuw nsw i64 %34, 1
  %38 = icmp samesign ult i64 %37, 32
  br i1 %38, label %33, label %39

39:                                               ; preds = %33
  %40 = add nuw nsw i64 %31, 1
  %41 = icmp samesign ult i64 %40, 32
  br i1 %41, label %.preheader5, label %42

42:                                               ; preds = %39
  %43 = shl nsw i64 %25, 5
  %44 = add nuw nsw i64 %23, %43
  %45 = getelementptr float, ptr %8, i64 %44
  %46 = getelementptr float, ptr %15, i64 %44
  br label %.preheader

.preheader:                                       ; preds = %42, %61
  %47 = phi i64 [ 0, %42 ], [ %62, %61 ]
  %.idx = shl nuw nsw i64 %47, 7
  %48 = getelementptr inbounds nuw i8, ptr %30, i64 %.idx
  %49 = mul nuw nsw i64 %47, 6144
  br label %50

50:                                               ; preds = %.preheader, %50
  %51 = phi i64 [ 0, %.preheader ], [ %59, %50 ]
  %52 = getelementptr inbounds nuw float, ptr %48, i64 %51
  %53 = load float, ptr %52, align 4
  %54 = add nuw nsw i64 %49, %51
  %55 = getelementptr inbounds nuw float, ptr %45, i64 %54
  %56 = load float, ptr %55, align 4
  %57 = fadd float %53, %56
  %58 = getelementptr inbounds nuw float, ptr %46, i64 %54
  store float %57, ptr %58, align 4
  %59 = add nuw nsw i64 %51, 1
  %60 = icmp samesign ult i64 %59, 32
  br i1 %60, label %50, label %61

61:                                               ; preds = %50
  %62 = add nuw nsw i64 %47, 1
  %63 = icmp samesign ult i64 %62, 32
  br i1 %63, label %.preheader, label %64

64:                                               ; preds = %61
  call void @free(ptr %26)
  %65 = add nuw nsw i64 %25, 1
  %66 = icmp samesign ult i64 %65, 192
  br i1 %66, label %24, label %67

67:                                               ; preds = %64
  %68 = add nuw nsw i64 %22, 1
  %69 = icmp samesign ult i64 %68, 128
  br i1 %69, label %.preheader6, label %70

70:                                               ; preds = %67
  ret void
}

define void @_mlir_ciface_transpose_elementwise(ptr %0, ptr %1, ptr %2) {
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
  call void @transpose_elementwise(ptr %.unpack, ptr %.unpack2, i64 %.unpack4, i64 %.unpack6.unpack, i64 %.unpack6.unpack10, i64 %.unpack8.unpack, i64 %.unpack8.unpack13, ptr %.unpack15, ptr %.unpack17, i64 %.unpack19, i64 %.unpack21.unpack, i64 %.unpack21.unpack25, i64 %.unpack23.unpack, i64 %.unpack23.unpack28, ptr %.unpack30, ptr %.unpack32, i64 %.unpack34, i64 %.unpack36.unpack, i64 %.unpack36.unpack40, i64 %.unpack38.unpack, i64 %.unpack38.unpack43)
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
