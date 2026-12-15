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

77:                                               ; preds = %220, %76
  %78 = phi i64 [ %221, %220 ], [ 0, %76 ]
  %79 = icmp slt i64 %78, 128
  br i1 %79, label %80, label %222

80:                                               ; preds = %77
  br label %81

81:                                               ; preds = %217, %80
  %82 = phi i64 [ %219, %217 ], [ 0, %80 ]
  %83 = icmp slt i64 %82, 192
  br i1 %83, label %84, label %220

84:                                               ; preds = %81
  %85 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 0
  %86 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 1
  %87 = insertvalue { ptr, ptr, i64 } poison, ptr %85, 0
  %88 = insertvalue { ptr, ptr, i64 } %87, ptr %86, 1
  %89 = insertvalue { ptr, ptr, i64 } %88, i64 0, 2
  %90 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 2
  %91 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 3, 0
  %92 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 3, 1
  %93 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 4, 0
  %94 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 4, 1
  %95 = mul nsw i64 %82, 131072
  %96 = mul nsw i64 %78, 32
  %97 = add i64 %95, %96
  %98 = extractvalue { ptr, ptr, i64 } %89, 0
  %99 = extractvalue { ptr, ptr, i64 } %89, 1
  %100 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %98, 0
  %101 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %100, ptr %99, 1
  %102 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %101, i64 %97, 2
  %103 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %102, i64 32, 3, 0
  %104 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %103, i64 4096, 4, 0
  %105 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %104, i64 32, 3, 1
  %106 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %105, i64 1, 4, 1
  %107 = call ptr @malloc(i64 4160)
  %108 = ptrtoint ptr %107 to i64
  %109 = add i64 %108, 63
  %110 = urem i64 %109, 64
  %111 = sub i64 %109, %110
  %112 = inttoptr i64 %111 to ptr
  %113 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %107, 0
  %114 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %113, ptr %112, 1
  %115 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %114, i64 0, 2
  %116 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %115, i64 32, 3, 0
  %117 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %116, i64 32, 3, 1
  %118 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %117, i64 32, 4, 0
  %119 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %118, i64 1, 4, 1
  br label %120

120:                                              ; preds = %140, %84
  %121 = phi i64 [ %141, %140 ], [ 0, %84 ]
  %122 = icmp slt i64 %121, 32
  br i1 %122, label %123, label %142

123:                                              ; preds = %120
  br label %124

124:                                              ; preds = %127, %123
  %125 = phi i64 [ %139, %127 ], [ 0, %123 ]
  %126 = icmp slt i64 %125, 32
  br i1 %126, label %127, label %140

127:                                              ; preds = %124
  %128 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %106, 1
  %129 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %106, 2
  %130 = getelementptr float, ptr %128, i64 %129
  %131 = mul nuw nsw i64 %125, 4096
  %132 = add nuw nsw i64 %131, %121
  %133 = getelementptr inbounds nuw float, ptr %130, i64 %132
  %134 = load float, ptr %133, align 4
  %135 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %119, 1
  %136 = mul nuw nsw i64 %121, 32
  %137 = add nuw nsw i64 %136, %125
  %138 = getelementptr inbounds nuw float, ptr %135, i64 %137
  store float %134, ptr %138, align 4
  %139 = add i64 %125, 1
  br label %124

140:                                              ; preds = %124
  %141 = add i64 %121, 1
  br label %120

142:                                              ; preds = %120
  %143 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 0
  %144 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 1
  %145 = insertvalue { ptr, ptr, i64 } poison, ptr %143, 0
  %146 = insertvalue { ptr, ptr, i64 } %145, ptr %144, 1
  %147 = insertvalue { ptr, ptr, i64 } %146, i64 0, 2
  %148 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 2
  %149 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 0
  %150 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 1
  %151 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 0
  %152 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 1
  %153 = mul nsw i64 %78, 196608
  %154 = mul nsw i64 %82, 32
  %155 = add i64 %153, %154
  %156 = extractvalue { ptr, ptr, i64 } %147, 0
  %157 = extractvalue { ptr, ptr, i64 } %147, 1
  %158 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %156, 0
  %159 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %158, ptr %157, 1
  %160 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %159, i64 %155, 2
  %161 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %160, i64 32, 3, 0
  %162 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %161, i64 6144, 4, 0
  %163 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %162, i64 32, 3, 1
  %164 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %163, i64 1, 4, 1
  %165 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 0
  %166 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 1
  %167 = insertvalue { ptr, ptr, i64 } poison, ptr %165, 0
  %168 = insertvalue { ptr, ptr, i64 } %167, ptr %166, 1
  %169 = insertvalue { ptr, ptr, i64 } %168, i64 0, 2
  %170 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 2
  %171 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 0
  %172 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 1
  %173 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 0
  %174 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 1
  %175 = mul nsw i64 %78, 196608
  %176 = mul nsw i64 %82, 32
  %177 = add i64 %175, %176
  %178 = extractvalue { ptr, ptr, i64 } %169, 0
  %179 = extractvalue { ptr, ptr, i64 } %169, 1
  %180 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %178, 0
  %181 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %180, ptr %179, 1
  %182 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %181, i64 %177, 2
  %183 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %182, i64 32, 3, 0
  %184 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %183, i64 6144, 4, 0
  %185 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %184, i64 32, 3, 1
  %186 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %185, i64 1, 4, 1
  br label %187

187:                                              ; preds = %215, %142
  %188 = phi i64 [ %216, %215 ], [ 0, %142 ]
  %189 = icmp slt i64 %188, 32
  br i1 %189, label %190, label %217

190:                                              ; preds = %187
  br label %191

191:                                              ; preds = %194, %190
  %192 = phi i64 [ %214, %194 ], [ 0, %190 ]
  %193 = icmp slt i64 %192, 32
  br i1 %193, label %194, label %215

194:                                              ; preds = %191
  %195 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %119, 1
  %196 = mul nuw nsw i64 %188, 32
  %197 = add nuw nsw i64 %196, %192
  %198 = getelementptr inbounds nuw float, ptr %195, i64 %197
  %199 = load float, ptr %198, align 4
  %200 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %164, 1
  %201 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %164, 2
  %202 = getelementptr float, ptr %200, i64 %201
  %203 = mul nuw nsw i64 %188, 6144
  %204 = add nuw nsw i64 %203, %192
  %205 = getelementptr inbounds nuw float, ptr %202, i64 %204
  %206 = load float, ptr %205, align 4
  %207 = fadd float %199, %206
  %208 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %186, 1
  %209 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %186, 2
  %210 = getelementptr float, ptr %208, i64 %209
  %211 = mul nuw nsw i64 %188, 6144
  %212 = add nuw nsw i64 %211, %192
  %213 = getelementptr inbounds nuw float, ptr %210, i64 %212
  store float %207, ptr %213, align 4
  %214 = add i64 %192, 1
  br label %191

215:                                              ; preds = %191
  %216 = add i64 %188, 1
  br label %187

217:                                              ; preds = %187
  %218 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %119, 0
  call void @free(ptr %218)
  %219 = add i64 %82, 1
  br label %81

220:                                              ; preds = %81
  %221 = add i64 %78, 1
  br label %77

222:                                              ; preds = %77
  %223 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %55, 0
  call void @free(ptr %223)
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
