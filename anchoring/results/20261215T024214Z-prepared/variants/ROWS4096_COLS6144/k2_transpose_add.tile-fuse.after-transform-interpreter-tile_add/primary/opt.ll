; ModuleID = 'variants/ROWS4096_COLS6144/k2_transpose_add.tile-fuse.after-transform-interpreter-tile_add/kernel.ll'
source_filename = "LLVMDialectModule"

declare void @free(ptr)

declare ptr @malloc(i64)

define void @transpose_elementwise(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) {
  %22 = call ptr @malloc(i64 100663360)
  %23 = ptrtoint ptr %22 to i64
  %24 = add i64 %23, 63
  %25 = and i64 %24, -64
  %26 = inttoptr i64 %25 to ptr
  br label %.preheader4

.preheader4:                                      ; preds = %21, %35
  %27 = phi i64 [ 0, %21 ], [ %36, %35 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %27
  %.idx1 = mul nuw nsw i64 %27, 24576
  %28 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx1
  br label %29

.preheader3:                                      ; preds = %35
  br label %.preheader2

29:                                               ; preds = %.preheader4, %29
  %30 = phi i64 [ 0, %.preheader4 ], [ %33, %29 ]
  %.idx = shl nuw nsw i64 %30, 14
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %31 = load float, ptr %gep, align 4
  %32 = getelementptr inbounds nuw float, ptr %28, i64 %30
  store float %31, ptr %32, align 4
  %33 = add nuw nsw i64 %30, 1
  %34 = icmp samesign ult i64 %33, 6144
  br i1 %34, label %29, label %35

35:                                               ; preds = %29
  %36 = add nuw nsw i64 %27, 1
  %37 = icmp samesign ult i64 %36, 4096
  br i1 %37, label %.preheader4, label %.preheader3

.preheader2:                                      ; preds = %.preheader3, %66
  %38 = phi i64 [ 0, %.preheader3 ], [ %67, %66 ]
  %39 = mul nuw nsw i64 %38, 196608
  br label %40

40:                                               ; preds = %.preheader2, %63
  %41 = phi i64 [ 0, %.preheader2 ], [ %64, %63 ]
  %42 = shl nsw i64 %41, 5
  %43 = add nuw nsw i64 %39, %42
  %44 = getelementptr float, ptr %26, i64 %43
  %45 = getelementptr float, ptr %8, i64 %43
  %46 = getelementptr float, ptr %15, i64 %43
  br label %.preheader

.preheader:                                       ; preds = %40, %60
  %47 = phi i64 [ 0, %40 ], [ %61, %60 ]
  %48 = mul nuw nsw i64 %47, 6144
  br label %49

49:                                               ; preds = %.preheader, %49
  %50 = phi i64 [ 0, %.preheader ], [ %58, %49 ]
  %51 = add nuw nsw i64 %48, %50
  %52 = getelementptr inbounds nuw float, ptr %44, i64 %51
  %53 = load float, ptr %52, align 4
  %54 = getelementptr inbounds nuw float, ptr %45, i64 %51
  %55 = load float, ptr %54, align 4
  %56 = fadd float %53, %55
  %57 = getelementptr inbounds nuw float, ptr %46, i64 %51
  store float %56, ptr %57, align 4
  %58 = add nuw nsw i64 %50, 1
  %59 = icmp samesign ult i64 %58, 32
  br i1 %59, label %49, label %60

60:                                               ; preds = %49
  %61 = add nuw nsw i64 %47, 1
  %62 = icmp samesign ult i64 %61, 32
  br i1 %62, label %.preheader, label %63

63:                                               ; preds = %60
  %64 = add nuw nsw i64 %41, 1
  %65 = icmp samesign ult i64 %64, 192
  br i1 %65, label %40, label %66

66:                                               ; preds = %63
  %67 = add nuw nsw i64 %38, 1
  %68 = icmp samesign ult i64 %67, 128
  br i1 %68, label %.preheader2, label %69

69:                                               ; preds = %66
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
