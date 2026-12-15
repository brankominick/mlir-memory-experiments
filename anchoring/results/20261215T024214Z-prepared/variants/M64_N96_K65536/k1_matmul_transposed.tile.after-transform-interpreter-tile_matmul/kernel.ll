; ModuleID = 'LLVMDialectModule'
source_filename = "LLVMDialectModule"

define void @matmul_transposed(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) {
  %22 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %14, 0
  %23 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %22, ptr %15, 1
  %24 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %23, i64 %16, 2
  %25 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %24, i64 %17, 3, 0
  %26 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %25, i64 %19, 4, 0
  %27 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %26, i64 %18, 3, 1
  %28 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %27, i64 %20, 4, 1
  %29 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %7, 0
  %30 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %29, ptr %8, 1
  %31 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %30, i64 %9, 2
  %32 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %31, i64 %10, 3, 0
  %33 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %32, i64 %12, 4, 0
  %34 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %33, i64 %11, 3, 1
  %35 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %34, i64 %13, 4, 1
  %36 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %0, 0
  %37 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %36, ptr %1, 1
  %38 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %37, i64 %2, 2
  %39 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %38, i64 %3, 3, 0
  %40 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %39, i64 %5, 4, 0
  %41 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %40, i64 %4, 3, 1
  %42 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %41, i64 %6, 4, 1
  br label %43

43:                                               ; preds = %158, %21
  %44 = phi i64 [ %159, %158 ], [ 0, %21 ]
  %45 = icmp slt i64 %44, 64
  br i1 %45, label %46, label %160

46:                                               ; preds = %43
  br label %47

47:                                               ; preds = %156, %46
  %48 = phi i64 [ %157, %156 ], [ 0, %46 ]
  %49 = icmp slt i64 %48, 96
  br i1 %49, label %50, label %158

50:                                               ; preds = %47
  %51 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 0
  %52 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 1
  %53 = insertvalue { ptr, ptr, i64 } poison, ptr %51, 0
  %54 = insertvalue { ptr, ptr, i64 } %53, ptr %52, 1
  %55 = insertvalue { ptr, ptr, i64 } %54, i64 0, 2
  %56 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 2
  %57 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 3, 0
  %58 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 3, 1
  %59 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 4, 0
  %60 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 4, 1
  %61 = extractvalue { ptr, ptr, i64 } %55, 0
  %62 = extractvalue { ptr, ptr, i64 } %55, 1
  %63 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %61, 0
  %64 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %63, ptr %62, 1
  %65 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %64, i64 %44, 2
  %66 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %65, i64 65536, 3, 0
  %67 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %66, i64 64, 4, 0
  %68 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %67, i64 16, 3, 1
  %69 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %68, i64 1, 4, 1
  %70 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 0
  %71 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 1
  %72 = insertvalue { ptr, ptr, i64 } poison, ptr %70, 0
  %73 = insertvalue { ptr, ptr, i64 } %72, ptr %71, 1
  %74 = insertvalue { ptr, ptr, i64 } %73, i64 0, 2
  %75 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 2
  %76 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 0
  %77 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 1
  %78 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 0
  %79 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 1
  %80 = extractvalue { ptr, ptr, i64 } %74, 0
  %81 = extractvalue { ptr, ptr, i64 } %74, 1
  %82 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %80, 0
  %83 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %82, ptr %81, 1
  %84 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %83, i64 %48, 2
  %85 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %84, i64 65536, 3, 0
  %86 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %85, i64 96, 4, 0
  %87 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %86, i64 24, 3, 1
  %88 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %87, i64 1, 4, 1
  %89 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 0
  %90 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 1
  %91 = insertvalue { ptr, ptr, i64 } poison, ptr %89, 0
  %92 = insertvalue { ptr, ptr, i64 } %91, ptr %90, 1
  %93 = insertvalue { ptr, ptr, i64 } %92, i64 0, 2
  %94 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 2
  %95 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 0
  %96 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 1
  %97 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 0
  %98 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 1
  %99 = mul nsw i64 %44, 96
  %100 = add i64 %99, %48
  %101 = extractvalue { ptr, ptr, i64 } %93, 0
  %102 = extractvalue { ptr, ptr, i64 } %93, 1
  %103 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %101, 0
  %104 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %103, ptr %102, 1
  %105 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %104, i64 %100, 2
  %106 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %105, i64 16, 3, 0
  %107 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %106, i64 96, 4, 0
  %108 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %107, i64 24, 3, 1
  %109 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %108, i64 1, 4, 1
  br label %110

110:                                              ; preds = %154, %50
  %111 = phi i64 [ %155, %154 ], [ 0, %50 ]
  %112 = icmp slt i64 %111, 16
  br i1 %112, label %113, label %156

113:                                              ; preds = %110
  br label %114

114:                                              ; preds = %152, %113
  %115 = phi i64 [ %153, %152 ], [ 0, %113 ]
  %116 = icmp slt i64 %115, 24
  br i1 %116, label %117, label %154

117:                                              ; preds = %114
  br label %118

118:                                              ; preds = %121, %117
  %119 = phi i64 [ %151, %121 ], [ 0, %117 ]
  %120 = icmp slt i64 %119, 65536
  br i1 %120, label %121, label %152

121:                                              ; preds = %118
  %122 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %69, 1
  %123 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %69, 2
  %124 = getelementptr float, ptr %122, i64 %123
  %125 = mul nuw nsw i64 %119, 64
  %126 = add nuw nsw i64 %125, %111
  %127 = getelementptr inbounds nuw float, ptr %124, i64 %126
  %128 = load float, ptr %127, align 4
  %129 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %88, 1
  %130 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %88, 2
  %131 = getelementptr float, ptr %129, i64 %130
  %132 = mul nuw nsw i64 %119, 96
  %133 = add nuw nsw i64 %132, %115
  %134 = getelementptr inbounds nuw float, ptr %131, i64 %133
  %135 = load float, ptr %134, align 4
  %136 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %109, 1
  %137 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %109, 2
  %138 = getelementptr float, ptr %136, i64 %137
  %139 = mul nuw nsw i64 %111, 96
  %140 = add nuw nsw i64 %139, %115
  %141 = getelementptr inbounds nuw float, ptr %138, i64 %140
  %142 = load float, ptr %141, align 4
  %143 = fmul float %128, %135
  %144 = fadd float %142, %143
  %145 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %109, 1
  %146 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %109, 2
  %147 = getelementptr float, ptr %145, i64 %146
  %148 = mul nuw nsw i64 %111, 96
  %149 = add nuw nsw i64 %148, %115
  %150 = getelementptr inbounds nuw float, ptr %147, i64 %149
  store float %144, ptr %150, align 4
  %151 = add i64 %119, 1
  br label %118

152:                                              ; preds = %118
  %153 = add i64 %115, 1
  br label %114

154:                                              ; preds = %114
  %155 = add i64 %111, 1
  br label %110

156:                                              ; preds = %110
  %157 = add i64 %48, 24
  br label %47

158:                                              ; preds = %47
  %159 = add i64 %44, 16
  br label %43

160:                                              ; preds = %43
  ret void
}

define void @_mlir_ciface_matmul_transposed(ptr %0, ptr %1, ptr %2) {
  %4 = load { ptr, ptr, i64, [2 x i64], [2 x i64] }, ptr %0, align 8
  %5 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %4, 0
  %6 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %4, 1
  %7 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %4, 2
  %8 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %4, 3, 0
  %9 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %4, 3, 1
  %10 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %4, 4, 0
  %11 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %4, 4, 1
  %12 = load { ptr, ptr, i64, [2 x i64], [2 x i64] }, ptr %1, align 8
  %13 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %12, 0
  %14 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %12, 1
  %15 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %12, 2
  %16 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %12, 3, 0
  %17 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %12, 3, 1
  %18 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %12, 4, 0
  %19 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %12, 4, 1
  %20 = load { ptr, ptr, i64, [2 x i64], [2 x i64] }, ptr %2, align 8
  %21 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %20, 0
  %22 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %20, 1
  %23 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %20, 2
  %24 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %20, 3, 0
  %25 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %20, 3, 1
  %26 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %20, 4, 0
  %27 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %20, 4, 1
  call void @matmul_transposed(ptr %5, ptr %6, i64 %7, i64 %8, i64 %9, i64 %10, i64 %11, ptr %13, ptr %14, i64 %15, i64 %16, i64 %17, i64 %18, i64 %19, ptr %21, ptr %22, i64 %23, i64 %24, i64 %25, i64 %26, i64 %27)
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
