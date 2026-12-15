; ModuleID = 'variants/M64_N96_K65536/k1_matmul_transposed.tile.after-transform-interpreter-tile_matmul/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define void @matmul_transposed(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #0 {
  %22 = getelementptr i8, ptr %8, i64 96
  %23 = getelementptr i8, ptr %8, i64 192
  %24 = getelementptr i8, ptr %8, i64 288
  br label %.preheader7

.preheader7:                                      ; preds = %21, %107
  %25 = phi i64 [ 0, %21 ], [ %108, %107 ]
  %26 = getelementptr float, ptr %1, i64 %25
  %.idx3 = mul nuw nsw i64 %25, 384
  %27 = getelementptr i8, ptr %15, i64 %.idx3
  br label %.preheader5

.preheader5:                                      ; preds = %.preheader7, %44
  %28 = phi i64 [ 0, %.preheader7 ], [ %45, %44 ]
  %invariant.gep = getelementptr float, ptr %26, i64 %28
  %.idx4 = mul nuw nsw i64 %28, 384
  %29 = getelementptr inbounds nuw i8, ptr %27, i64 %.idx4
  br label %.preheader

.preheader:                                       ; preds = %.preheader5, %41
  %30 = phi i64 [ 0, %.preheader5 ], [ %42, %41 ]
  %invariant.gep8 = getelementptr float, ptr %8, i64 %30
  %31 = getelementptr inbounds nuw float, ptr %29, i64 %30
  %.promoted = load float, ptr %31, align 4
  br label %32

32:                                               ; preds = %.preheader, %32
  %33 = phi i64 [ 0, %.preheader ], [ %39, %32 ]
  %34 = phi float [ %.promoted, %.preheader ], [ %38, %32 ]
  %.idx = shl nuw nsw i64 %33, 8
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %35 = load float, ptr %gep, align 4
  %.idx2 = mul nuw nsw i64 %33, 384
  %gep9 = getelementptr i8, ptr %invariant.gep8, i64 %.idx2
  %36 = load float, ptr %gep9, align 4
  %37 = fmul float %35, %36
  %38 = fadd float %34, %37
  store float %38, ptr %31, align 4
  %39 = add nuw nsw i64 %33, 1
  %40 = icmp samesign ult i64 %33, 65535
  br i1 %40, label %32, label %41

41:                                               ; preds = %32
  %42 = add nuw nsw i64 %30, 1
  %43 = icmp samesign ult i64 %30, 23
  br i1 %43, label %.preheader, label %44

44:                                               ; preds = %41
  %45 = add nuw nsw i64 %28, 1
  %46 = icmp samesign ult i64 %28, 15
  br i1 %46, label %.preheader5, label %.preheader6.1

.preheader6.1:                                    ; preds = %44
  %47 = getelementptr i8, ptr %27, i64 96
  br label %.preheader5.1

.preheader5.1:                                    ; preds = %64, %.preheader6.1
  %48 = phi i64 [ 0, %.preheader6.1 ], [ %65, %64 ]
  %invariant.gep.1 = getelementptr float, ptr %26, i64 %48
  %.idx4.1 = mul nuw nsw i64 %48, 384
  %49 = getelementptr inbounds nuw i8, ptr %47, i64 %.idx4.1
  br label %.preheader.1

.preheader.1:                                     ; preds = %61, %.preheader5.1
  %50 = phi i64 [ 0, %.preheader5.1 ], [ %62, %61 ]
  %invariant.gep8.1 = getelementptr float, ptr %22, i64 %50
  %51 = getelementptr inbounds nuw float, ptr %49, i64 %50
  %.promoted.1 = load float, ptr %51, align 4
  br label %52

52:                                               ; preds = %52, %.preheader.1
  %53 = phi i64 [ 0, %.preheader.1 ], [ %59, %52 ]
  %54 = phi float [ %.promoted.1, %.preheader.1 ], [ %58, %52 ]
  %.idx.1 = shl nuw nsw i64 %53, 8
  %gep.1 = getelementptr i8, ptr %invariant.gep.1, i64 %.idx.1
  %55 = load float, ptr %gep.1, align 4
  %.idx2.1 = mul nuw nsw i64 %53, 384
  %gep9.1 = getelementptr i8, ptr %invariant.gep8.1, i64 %.idx2.1
  %56 = load float, ptr %gep9.1, align 4
  %57 = fmul float %55, %56
  %58 = fadd float %54, %57
  store float %58, ptr %51, align 4
  %59 = add nuw nsw i64 %53, 1
  %60 = icmp samesign ult i64 %53, 65535
  br i1 %60, label %52, label %61

61:                                               ; preds = %52
  %62 = add nuw nsw i64 %50, 1
  %63 = icmp samesign ult i64 %50, 23
  br i1 %63, label %.preheader.1, label %64

64:                                               ; preds = %61
  %65 = add nuw nsw i64 %48, 1
  %66 = icmp samesign ult i64 %48, 15
  br i1 %66, label %.preheader5.1, label %.preheader6.2

.preheader6.2:                                    ; preds = %64
  %67 = getelementptr i8, ptr %27, i64 192
  br label %.preheader5.2

.preheader5.2:                                    ; preds = %84, %.preheader6.2
  %68 = phi i64 [ 0, %.preheader6.2 ], [ %85, %84 ]
  %invariant.gep.2 = getelementptr float, ptr %26, i64 %68
  %.idx4.2 = mul nuw nsw i64 %68, 384
  %69 = getelementptr inbounds nuw i8, ptr %67, i64 %.idx4.2
  br label %.preheader.2

.preheader.2:                                     ; preds = %81, %.preheader5.2
  %70 = phi i64 [ 0, %.preheader5.2 ], [ %82, %81 ]
  %invariant.gep8.2 = getelementptr float, ptr %23, i64 %70
  %71 = getelementptr inbounds nuw float, ptr %69, i64 %70
  %.promoted.2 = load float, ptr %71, align 4
  br label %72

72:                                               ; preds = %72, %.preheader.2
  %73 = phi i64 [ 0, %.preheader.2 ], [ %79, %72 ]
  %74 = phi float [ %.promoted.2, %.preheader.2 ], [ %78, %72 ]
  %.idx.2 = shl nuw nsw i64 %73, 8
  %gep.2 = getelementptr i8, ptr %invariant.gep.2, i64 %.idx.2
  %75 = load float, ptr %gep.2, align 4
  %.idx2.2 = mul nuw nsw i64 %73, 384
  %gep9.2 = getelementptr i8, ptr %invariant.gep8.2, i64 %.idx2.2
  %76 = load float, ptr %gep9.2, align 4
  %77 = fmul float %75, %76
  %78 = fadd float %74, %77
  store float %78, ptr %71, align 4
  %79 = add nuw nsw i64 %73, 1
  %80 = icmp samesign ult i64 %73, 65535
  br i1 %80, label %72, label %81

81:                                               ; preds = %72
  %82 = add nuw nsw i64 %70, 1
  %83 = icmp samesign ult i64 %70, 23
  br i1 %83, label %.preheader.2, label %84

84:                                               ; preds = %81
  %85 = add nuw nsw i64 %68, 1
  %86 = icmp samesign ult i64 %68, 15
  br i1 %86, label %.preheader5.2, label %.preheader6.3

.preheader6.3:                                    ; preds = %84
  %87 = getelementptr i8, ptr %27, i64 288
  br label %.preheader5.3

.preheader5.3:                                    ; preds = %104, %.preheader6.3
  %88 = phi i64 [ 0, %.preheader6.3 ], [ %105, %104 ]
  %invariant.gep.3 = getelementptr float, ptr %26, i64 %88
  %.idx4.3 = mul nuw nsw i64 %88, 384
  %89 = getelementptr inbounds nuw i8, ptr %87, i64 %.idx4.3
  br label %.preheader.3

.preheader.3:                                     ; preds = %101, %.preheader5.3
  %90 = phi i64 [ 0, %.preheader5.3 ], [ %102, %101 ]
  %invariant.gep8.3 = getelementptr float, ptr %24, i64 %90
  %91 = getelementptr inbounds nuw float, ptr %89, i64 %90
  %.promoted.3 = load float, ptr %91, align 4
  br label %92

92:                                               ; preds = %92, %.preheader.3
  %93 = phi i64 [ 0, %.preheader.3 ], [ %99, %92 ]
  %94 = phi float [ %.promoted.3, %.preheader.3 ], [ %98, %92 ]
  %.idx.3 = shl nuw nsw i64 %93, 8
  %gep.3 = getelementptr i8, ptr %invariant.gep.3, i64 %.idx.3
  %95 = load float, ptr %gep.3, align 4
  %.idx2.3 = mul nuw nsw i64 %93, 384
  %gep9.3 = getelementptr i8, ptr %invariant.gep8.3, i64 %.idx2.3
  %96 = load float, ptr %gep9.3, align 4
  %97 = fmul float %95, %96
  %98 = fadd float %94, %97
  store float %98, ptr %91, align 4
  %99 = add nuw nsw i64 %93, 1
  %100 = icmp samesign ult i64 %93, 65535
  br i1 %100, label %92, label %101

101:                                              ; preds = %92
  %102 = add nuw nsw i64 %90, 1
  %103 = icmp samesign ult i64 %90, 23
  br i1 %103, label %.preheader.3, label %104

104:                                              ; preds = %101
  %105 = add nuw nsw i64 %88, 1
  %106 = icmp samesign ult i64 %88, 15
  br i1 %106, label %.preheader5.3, label %107

107:                                              ; preds = %104
  %108 = add nuw nsw i64 %25, 16
  %109 = icmp samesign ult i64 %25, 48
  br i1 %109, label %.preheader7, label %110

110:                                              ; preds = %107
  ret void
}

; Function Attrs: nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem0: none, target_mem1: none)
define void @_mlir_ciface_matmul_transposed(ptr readonly captures(none) %0, ptr readonly captures(none) %1, ptr readonly captures(none) %2) local_unnamed_addr #1 {
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  tail call void @matmul_transposed(ptr poison, ptr %.unpack2, i64 poison, i64 poison, i64 poison, i64 poison, i64 poison, ptr poison, ptr %.unpack17, i64 poison, i64 poison, i64 poison, i64 poison, i64 poison, ptr poison, ptr %.unpack32, i64 poison, i64 poison, i64 poison, i64 poison, i64 poison)
  ret void
}

attributes #0 = { nofree norecurse nosync nounwind memory(argmem: readwrite) }
attributes #1 = { nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem0: none, target_mem1: none) }

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
