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
  br label %43

43:                                               ; preds = %186, %21
  %44 = phi i64 [ %187, %186 ], [ 0, %21 ]
  %45 = icmp slt i64 %44, 128
  br i1 %45, label %46, label %188

46:                                               ; preds = %43
  br label %47

47:                                               ; preds = %183, %46
  %48 = phi i64 [ %185, %183 ], [ 0, %46 ]
  %49 = icmp slt i64 %48, 192
  br i1 %49, label %50, label %186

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
  %61 = mul nsw i64 %48, 131072
  %62 = mul nsw i64 %44, 32
  %63 = add i64 %61, %62
  %64 = extractvalue { ptr, ptr, i64 } %55, 0
  %65 = extractvalue { ptr, ptr, i64 } %55, 1
  %66 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %64, 0
  %67 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %66, ptr %65, 1
  %68 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %67, i64 %63, 2
  %69 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %68, i64 32, 3, 0
  %70 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %69, i64 4096, 4, 0
  %71 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %70, i64 32, 3, 1
  %72 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %71, i64 1, 4, 1
  %73 = call ptr @malloc(i64 4160)
  %74 = ptrtoint ptr %73 to i64
  %75 = add i64 %74, 63
  %76 = urem i64 %75, 64
  %77 = sub i64 %75, %76
  %78 = inttoptr i64 %77 to ptr
  %79 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %73, 0
  %80 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %79, ptr %78, 1
  %81 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %80, i64 0, 2
  %82 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %81, i64 32, 3, 0
  %83 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %82, i64 32, 3, 1
  %84 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %83, i64 32, 4, 0
  %85 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %84, i64 1, 4, 1
  br label %86

86:                                               ; preds = %106, %50
  %87 = phi i64 [ %107, %106 ], [ 0, %50 ]
  %88 = icmp slt i64 %87, 32
  br i1 %88, label %89, label %108

89:                                               ; preds = %86
  br label %90

90:                                               ; preds = %93, %89
  %91 = phi i64 [ %105, %93 ], [ 0, %89 ]
  %92 = icmp slt i64 %91, 32
  br i1 %92, label %93, label %106

93:                                               ; preds = %90
  %94 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %72, 1
  %95 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %72, 2
  %96 = getelementptr float, ptr %94, i64 %95
  %97 = mul nuw nsw i64 %91, 4096
  %98 = add nuw nsw i64 %97, %87
  %99 = getelementptr inbounds nuw float, ptr %96, i64 %98
  %100 = load float, ptr %99, align 4
  %101 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %85, 1
  %102 = mul nuw nsw i64 %87, 32
  %103 = add nuw nsw i64 %102, %91
  %104 = getelementptr inbounds nuw float, ptr %101, i64 %103
  store float %100, ptr %104, align 4
  %105 = add i64 %91, 1
  br label %90

106:                                              ; preds = %90
  %107 = add i64 %87, 1
  br label %86

108:                                              ; preds = %86
  %109 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 0
  %110 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 1
  %111 = insertvalue { ptr, ptr, i64 } poison, ptr %109, 0
  %112 = insertvalue { ptr, ptr, i64 } %111, ptr %110, 1
  %113 = insertvalue { ptr, ptr, i64 } %112, i64 0, 2
  %114 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 2
  %115 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 0
  %116 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 1
  %117 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 0
  %118 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 1
  %119 = mul nsw i64 %44, 196608
  %120 = mul nsw i64 %48, 32
  %121 = add i64 %119, %120
  %122 = extractvalue { ptr, ptr, i64 } %113, 0
  %123 = extractvalue { ptr, ptr, i64 } %113, 1
  %124 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %122, 0
  %125 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %124, ptr %123, 1
  %126 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %125, i64 %121, 2
  %127 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %126, i64 32, 3, 0
  %128 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %127, i64 6144, 4, 0
  %129 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %128, i64 32, 3, 1
  %130 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %129, i64 1, 4, 1
  %131 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 0
  %132 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 1
  %133 = insertvalue { ptr, ptr, i64 } poison, ptr %131, 0
  %134 = insertvalue { ptr, ptr, i64 } %133, ptr %132, 1
  %135 = insertvalue { ptr, ptr, i64 } %134, i64 0, 2
  %136 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 2
  %137 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 0
  %138 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 1
  %139 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 0
  %140 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 1
  %141 = mul nsw i64 %44, 196608
  %142 = mul nsw i64 %48, 32
  %143 = add i64 %141, %142
  %144 = extractvalue { ptr, ptr, i64 } %135, 0
  %145 = extractvalue { ptr, ptr, i64 } %135, 1
  %146 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %144, 0
  %147 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %146, ptr %145, 1
  %148 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %147, i64 %143, 2
  %149 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %148, i64 32, 3, 0
  %150 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %149, i64 6144, 4, 0
  %151 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %150, i64 32, 3, 1
  %152 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %151, i64 1, 4, 1
  br label %153

153:                                              ; preds = %181, %108
  %154 = phi i64 [ %182, %181 ], [ 0, %108 ]
  %155 = icmp slt i64 %154, 32
  br i1 %155, label %156, label %183

156:                                              ; preds = %153
  br label %157

157:                                              ; preds = %160, %156
  %158 = phi i64 [ %180, %160 ], [ 0, %156 ]
  %159 = icmp slt i64 %158, 32
  br i1 %159, label %160, label %181

160:                                              ; preds = %157
  %161 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %85, 1
  %162 = mul nuw nsw i64 %154, 32
  %163 = add nuw nsw i64 %162, %158
  %164 = getelementptr inbounds nuw float, ptr %161, i64 %163
  %165 = load float, ptr %164, align 4
  %166 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %130, 1
  %167 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %130, 2
  %168 = getelementptr float, ptr %166, i64 %167
  %169 = mul nuw nsw i64 %154, 6144
  %170 = add nuw nsw i64 %169, %158
  %171 = getelementptr inbounds nuw float, ptr %168, i64 %170
  %172 = load float, ptr %171, align 4
  %173 = fadd float %165, %172
  %174 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %152, 1
  %175 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %152, 2
  %176 = getelementptr float, ptr %174, i64 %175
  %177 = mul nuw nsw i64 %154, 6144
  %178 = add nuw nsw i64 %177, %158
  %179 = getelementptr inbounds nuw float, ptr %176, i64 %178
  store float %173, ptr %179, align 4
  %180 = add i64 %158, 1
  br label %157

181:                                              ; preds = %157
  %182 = add i64 %154, 1
  br label %153

183:                                              ; preds = %153
  %184 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %85, 0
  call void @free(ptr %184)
  %185 = add i64 %48, 1
  br label %47

186:                                              ; preds = %47
  %187 = add i64 %44, 1
  br label %43

188:                                              ; preds = %43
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
