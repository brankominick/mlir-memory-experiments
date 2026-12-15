; ModuleID = 'variants/ROWS4096_COLS6144/k2_transpose_add.tile-fuse.after-transform-interpreter-fuse_transpose/kernel.ll'
source_filename = "LLVMDialectModule"

declare void @free(ptr)

declare ptr @malloc(i64)

define void @transpose_elementwise(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) {
  %22 = call ptr @malloc(i64 100663360)
  %23 = ptrtoint ptr %22 to i64
  %24 = add i64 %23, 63
  %25 = and i64 %24, -64
  %26 = inttoptr i64 %25 to ptr
  br label %.preheader10

.preheader10:                                     ; preds = %21, %35
  %27 = phi i64 [ 0, %21 ], [ %36, %35 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %27
  %.idx6 = mul nuw nsw i64 %27, 24576
  %28 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx6
  br label %29

.preheader9:                                      ; preds = %35
  br label %.preheader8

29:                                               ; preds = %.preheader10, %29
  %30 = phi i64 [ 0, %.preheader10 ], [ %33, %29 ]
  %.idx5 = shl nuw nsw i64 %30, 14
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx5
  %31 = load float, ptr %gep, align 4
  %32 = getelementptr inbounds nuw float, ptr %28, i64 %30
  store float %31, ptr %32, align 4
  %33 = add nuw nsw i64 %30, 1
  %34 = icmp samesign ult i64 %33, 6144
  br i1 %34, label %29, label %35

35:                                               ; preds = %29
  %36 = add nuw nsw i64 %27, 1
  %37 = icmp samesign ult i64 %36, 4096
  br i1 %37, label %.preheader10, label %.preheader9

.preheader8:                                      ; preds = %.preheader9, %83
  %38 = phi i64 [ 0, %.preheader9 ], [ %84, %83 ]
  %.idx2 = shl i64 %38, 7
  %invariant.gep13 = getelementptr i8, ptr %1, i64 %.idx2
  %39 = mul nuw nsw i64 %38, 196608
  br label %40

40:                                               ; preds = %.preheader8, %80
  %41 = phi i64 [ 0, %.preheader8 ], [ %81, %80 ]
  %42 = call ptr @malloc(i64 4160)
  %43 = ptrtoint ptr %42 to i64
  %44 = add i64 %43, 63
  %45 = and i64 %44, -64
  %46 = inttoptr i64 %45 to ptr
  %.idx1 = shl i64 %41, 19
  %gep14 = getelementptr i8, ptr %invariant.gep13, i64 %.idx1
  br label %.preheader7

.preheader7:                                      ; preds = %40, %55
  %47 = phi i64 [ 0, %40 ], [ %56, %55 ]
  %invariant.gep11 = getelementptr float, ptr %gep14, i64 %47
  %.idx4 = shl nuw nsw i64 %47, 7
  %48 = getelementptr inbounds nuw i8, ptr %46, i64 %.idx4
  br label %49

49:                                               ; preds = %.preheader7, %49
  %50 = phi i64 [ 0, %.preheader7 ], [ %53, %49 ]
  %.idx3 = shl nuw nsw i64 %50, 14
  %gep12 = getelementptr i8, ptr %invariant.gep11, i64 %.idx3
  %51 = load float, ptr %gep12, align 4
  %52 = getelementptr inbounds nuw float, ptr %48, i64 %50
  store float %51, ptr %52, align 4
  %53 = add nuw nsw i64 %50, 1
  %54 = icmp samesign ult i64 %53, 32
  br i1 %54, label %49, label %55

55:                                               ; preds = %49
  %56 = add nuw nsw i64 %47, 1
  %57 = icmp samesign ult i64 %56, 32
  br i1 %57, label %.preheader7, label %58

58:                                               ; preds = %55
  %59 = shl nsw i64 %41, 5
  %60 = add nuw nsw i64 %39, %59
  %61 = getelementptr float, ptr %8, i64 %60
  %62 = getelementptr float, ptr %15, i64 %60
  br label %.preheader

.preheader:                                       ; preds = %58, %77
  %63 = phi i64 [ 0, %58 ], [ %78, %77 ]
  %.idx = shl nuw nsw i64 %63, 7
  %64 = getelementptr inbounds nuw i8, ptr %46, i64 %.idx
  %65 = mul nuw nsw i64 %63, 6144
  br label %66

66:                                               ; preds = %.preheader, %66
  %67 = phi i64 [ 0, %.preheader ], [ %75, %66 ]
  %68 = getelementptr inbounds nuw float, ptr %64, i64 %67
  %69 = load float, ptr %68, align 4
  %70 = add nuw nsw i64 %65, %67
  %71 = getelementptr inbounds nuw float, ptr %61, i64 %70
  %72 = load float, ptr %71, align 4
  %73 = fadd float %69, %72
  %74 = getelementptr inbounds nuw float, ptr %62, i64 %70
  store float %73, ptr %74, align 4
  %75 = add nuw nsw i64 %67, 1
  %76 = icmp samesign ult i64 %75, 32
  br i1 %76, label %66, label %77

77:                                               ; preds = %66
  %78 = add nuw nsw i64 %63, 1
  %79 = icmp samesign ult i64 %78, 32
  br i1 %79, label %.preheader, label %80

80:                                               ; preds = %77
  call void @free(ptr %42)
  %81 = add nuw nsw i64 %41, 1
  %82 = icmp samesign ult i64 %81, 192
  br i1 %82, label %40, label %83

83:                                               ; preds = %80
  %84 = add nuw nsw i64 %38, 1
  %85 = icmp samesign ult i64 %84, 128
  br i1 %85, label %.preheader8, label %86

86:                                               ; preds = %83
  call void @free(ptr %22)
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
