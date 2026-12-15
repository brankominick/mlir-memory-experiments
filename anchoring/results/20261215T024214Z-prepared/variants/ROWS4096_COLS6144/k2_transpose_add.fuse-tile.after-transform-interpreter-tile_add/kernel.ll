; ModuleID = 'LLVMDialectModule'
source_filename = "LLVMDialectModule"

declare void @free(ptr)

declare ptr @malloc(i64)

define void @transpose_elementwise(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) {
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
  %43 = call ptr @malloc(i64 100663360)
  %44 = ptrtoint ptr %43 to i64
  %45 = add i64 %44, 63
  %46 = urem i64 %45, 64
  %47 = sub i64 %45, %46
  %48 = inttoptr i64 %47 to ptr
  %49 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %43, 0
  %50 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %49, ptr %48, 1
  %51 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %50, i64 0, 2
  %52 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %51, i64 4096, 3, 0
  %53 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %52, i64 6144, 3, 1
  %54 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %53, i64 6144, 4, 0
  %55 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %54, i64 1, 4, 1
  br label %56

56:                                               ; preds = %74, %21
  %57 = phi i64 [ %75, %74 ], [ 0, %21 ]
  %58 = icmp slt i64 %57, 4096
  br i1 %58, label %59, label %76

59:                                               ; preds = %56
  br label %60

60:                                               ; preds = %63, %59
  %61 = phi i64 [ %73, %63 ], [ 0, %59 ]
  %62 = icmp slt i64 %61, 6144
  br i1 %62, label %63, label %74

63:                                               ; preds = %60
  %64 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 1
  %65 = mul nuw nsw i64 %61, 4096
  %66 = add nuw nsw i64 %65, %57
  %67 = getelementptr inbounds nuw float, ptr %64, i64 %66
  %68 = load float, ptr %67, align 4
  %69 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %55, 1
  %70 = mul nuw nsw i64 %57, 6144
  %71 = add nuw nsw i64 %70, %61
  %72 = getelementptr inbounds nuw float, ptr %69, i64 %71
  store float %68, ptr %72, align 4
  %73 = add i64 %61, 1
  br label %60

74:                                               ; preds = %60
  %75 = add i64 %57, 1
  br label %56

76:                                               ; preds = %56
  br label %77

77:                                               ; preds = %175, %76
  %78 = phi i64 [ %176, %175 ], [ 0, %76 ]
  %79 = icmp slt i64 %78, 128
  br i1 %79, label %80, label %177

80:                                               ; preds = %77
  br label %81

81:                                               ; preds = %173, %80
  %82 = phi i64 [ %174, %173 ], [ 0, %80 ]
  %83 = icmp slt i64 %82, 192
  br i1 %83, label %84, label %175

84:                                               ; preds = %81
  %85 = mul nsw i64 %78, 196608
  %86 = mul nsw i64 %82, 32
  %87 = add i64 %85, %86
  %88 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %55, 0
  %89 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %55, 1
  %90 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %88, 0
  %91 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %90, ptr %89, 1
  %92 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %91, i64 %87, 2
  %93 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %92, i64 32, 3, 0
  %94 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %93, i64 6144, 4, 0
  %95 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %94, i64 32, 3, 1
  %96 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %95, i64 1, 4, 1
  %97 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 0
  %98 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 1
  %99 = insertvalue { ptr, ptr, i64 } poison, ptr %97, 0
  %100 = insertvalue { ptr, ptr, i64 } %99, ptr %98, 1
  %101 = insertvalue { ptr, ptr, i64 } %100, i64 0, 2
  %102 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 2
  %103 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 0
  %104 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 1
  %105 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 0
  %106 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 1
  %107 = mul nsw i64 %78, 196608
  %108 = mul nsw i64 %82, 32
  %109 = add i64 %107, %108
  %110 = extractvalue { ptr, ptr, i64 } %101, 0
  %111 = extractvalue { ptr, ptr, i64 } %101, 1
  %112 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %110, 0
  %113 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %112, ptr %111, 1
  %114 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %113, i64 %109, 2
  %115 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %114, i64 32, 3, 0
  %116 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %115, i64 6144, 4, 0
  %117 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %116, i64 32, 3, 1
  %118 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %117, i64 1, 4, 1
  %119 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 0
  %120 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 1
  %121 = insertvalue { ptr, ptr, i64 } poison, ptr %119, 0
  %122 = insertvalue { ptr, ptr, i64 } %121, ptr %120, 1
  %123 = insertvalue { ptr, ptr, i64 } %122, i64 0, 2
  %124 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 2
  %125 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 0
  %126 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 1
  %127 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 0
  %128 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 1
  %129 = mul nsw i64 %78, 196608
  %130 = mul nsw i64 %82, 32
  %131 = add i64 %129, %130
  %132 = extractvalue { ptr, ptr, i64 } %123, 0
  %133 = extractvalue { ptr, ptr, i64 } %123, 1
  %134 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %132, 0
  %135 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %134, ptr %133, 1
  %136 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %135, i64 %131, 2
  %137 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %136, i64 32, 3, 0
  %138 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %137, i64 6144, 4, 0
  %139 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %138, i64 32, 3, 1
  %140 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %139, i64 1, 4, 1
  br label %141

141:                                              ; preds = %171, %84
  %142 = phi i64 [ %172, %171 ], [ 0, %84 ]
  %143 = icmp slt i64 %142, 32
  br i1 %143, label %144, label %173

144:                                              ; preds = %141
  br label %145

145:                                              ; preds = %148, %144
  %146 = phi i64 [ %170, %148 ], [ 0, %144 ]
  %147 = icmp slt i64 %146, 32
  br i1 %147, label %148, label %171

148:                                              ; preds = %145
  %149 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %96, 1
  %150 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %96, 2
  %151 = getelementptr float, ptr %149, i64 %150
  %152 = mul nuw nsw i64 %142, 6144
  %153 = add nuw nsw i64 %152, %146
  %154 = getelementptr inbounds nuw float, ptr %151, i64 %153
  %155 = load float, ptr %154, align 4
  %156 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %118, 1
  %157 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %118, 2
  %158 = getelementptr float, ptr %156, i64 %157
  %159 = mul nuw nsw i64 %142, 6144
  %160 = add nuw nsw i64 %159, %146
  %161 = getelementptr inbounds nuw float, ptr %158, i64 %160
  %162 = load float, ptr %161, align 4
  %163 = fadd float %155, %162
  %164 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %140, 1
  %165 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %140, 2
  %166 = getelementptr float, ptr %164, i64 %165
  %167 = mul nuw nsw i64 %142, 6144
  %168 = add nuw nsw i64 %167, %146
  %169 = getelementptr inbounds nuw float, ptr %166, i64 %168
  store float %163, ptr %169, align 4
  %170 = add i64 %146, 1
  br label %145

171:                                              ; preds = %145
  %172 = add i64 %142, 1
  br label %141

173:                                              ; preds = %141
  %174 = add i64 %82, 1
  br label %81

175:                                              ; preds = %81
  %176 = add i64 %78, 1
  br label %77

177:                                              ; preds = %77
  %178 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %55, 0
  call void @free(ptr %178)
  ret void
}

define void @_mlir_ciface_transpose_elementwise(ptr %0, ptr %1, ptr %2) {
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
  call void @transpose_elementwise(ptr %5, ptr %6, i64 %7, i64 %8, i64 %9, i64 %10, i64 %11, ptr %13, ptr %14, i64 %15, i64 %16, i64 %17, i64 %18, i64 %19, ptr %21, ptr %22, i64 %23, i64 %24, i64 %25, i64 %26, i64 %27)
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
