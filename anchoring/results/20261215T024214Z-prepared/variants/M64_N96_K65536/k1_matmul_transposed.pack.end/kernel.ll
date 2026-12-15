; ModuleID = 'LLVMDialectModule'
source_filename = "LLVMDialectModule"

declare void @free(ptr)

declare ptr @malloc(i64)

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
  %43 = call ptr @malloc(i64 16777280)
  %44 = ptrtoint ptr %43 to i64
  %45 = add i64 %44, 63
  %46 = urem i64 %45, 64
  %47 = sub i64 %45, %46
  %48 = inttoptr i64 %47 to ptr
  %49 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } poison, ptr %43, 0
  %50 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %49, ptr %48, 1
  %51 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %50, i64 0, 2
  %52 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %51, i64 4, 3, 0
  %53 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %52, i64 2048, 3, 1
  %54 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %53, i64 16, 3, 2
  %55 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %54, i64 32, 3, 3
  %56 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %55, i64 1048576, 4, 0
  %57 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %56, i64 512, 4, 1
  %58 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %57, i64 32, 4, 2
  %59 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %58, i64 1, 4, 3
  %60 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 0
  %61 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 1
  %62 = insertvalue { ptr, ptr, i64 } poison, ptr %60, 0
  %63 = insertvalue { ptr, ptr, i64 } %62, ptr %61, 1
  %64 = insertvalue { ptr, ptr, i64 } %63, i64 0, 2
  %65 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 2
  %66 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 3, 0
  %67 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 3, 1
  %68 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 4, 0
  %69 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 4, 1
  %70 = extractvalue { ptr, ptr, i64 } %64, 0
  %71 = extractvalue { ptr, ptr, i64 } %64, 1
  %72 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } poison, ptr %70, 0
  %73 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %72, ptr %71, 1
  %74 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %73, i64 0, 2
  %75 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %74, i64 2048, 3, 0
  %76 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %75, i64 2048, 4, 0
  %77 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %76, i64 32, 3, 1
  %78 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %77, i64 64, 4, 1
  %79 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %78, i64 4, 3, 2
  %80 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %79, i64 16, 4, 2
  %81 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %80, i64 16, 3, 3
  %82 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %81, i64 1, 4, 3
  br label %83

83:                                               ; preds = %121, %21
  %84 = phi i64 [ %122, %121 ], [ 0, %21 ]
  %85 = icmp slt i64 %84, 4
  br i1 %85, label %86, label %123

86:                                               ; preds = %83
  br label %87

87:                                               ; preds = %119, %86
  %88 = phi i64 [ %120, %119 ], [ 0, %86 ]
  %89 = icmp slt i64 %88, 2048
  br i1 %89, label %90, label %121

90:                                               ; preds = %87
  br label %91

91:                                               ; preds = %117, %90
  %92 = phi i64 [ %118, %117 ], [ 0, %90 ]
  %93 = icmp slt i64 %92, 16
  br i1 %93, label %94, label %119

94:                                               ; preds = %91
  br label %95

95:                                               ; preds = %98, %94
  %96 = phi i64 [ %116, %98 ], [ 0, %94 ]
  %97 = icmp slt i64 %96, 32
  br i1 %97, label %98, label %117

98:                                               ; preds = %95
  %99 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %82, 1
  %100 = mul nuw nsw i64 %88, 2048
  %101 = mul nuw nsw i64 %96, 64
  %102 = add nuw nsw i64 %100, %101
  %103 = mul nuw nsw i64 %84, 16
  %104 = add nuw nsw i64 %102, %103
  %105 = add nuw nsw i64 %104, %92
  %106 = getelementptr inbounds nuw float, ptr %99, i64 %105
  %107 = load float, ptr %106, align 4
  %108 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %59, 1
  %109 = mul nuw nsw i64 %84, 1048576
  %110 = mul nuw nsw i64 %88, 512
  %111 = add nuw nsw i64 %109, %110
  %112 = mul nuw nsw i64 %92, 32
  %113 = add nuw nsw i64 %111, %112
  %114 = add nuw nsw i64 %113, %96
  %115 = getelementptr inbounds nuw float, ptr %108, i64 %114
  store float %107, ptr %115, align 4
  %116 = add i64 %96, 1
  br label %95

117:                                              ; preds = %95
  %118 = add i64 %92, 1
  br label %91

119:                                              ; preds = %91
  %120 = add i64 %88, 1
  br label %87

121:                                              ; preds = %87
  %122 = add i64 %84, 1
  br label %83

123:                                              ; preds = %83
  %124 = call ptr @malloc(i64 25165888)
  %125 = ptrtoint ptr %124 to i64
  %126 = add i64 %125, 63
  %127 = urem i64 %126, 64
  %128 = sub i64 %126, %127
  %129 = inttoptr i64 %128 to ptr
  %130 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } poison, ptr %124, 0
  %131 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %130, ptr %129, 1
  %132 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %131, i64 0, 2
  %133 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %132, i64 4, 3, 0
  %134 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %133, i64 2048, 3, 1
  %135 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %134, i64 24, 3, 2
  %136 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %135, i64 32, 3, 3
  %137 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %136, i64 1572864, 4, 0
  %138 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %137, i64 768, 4, 1
  %139 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %138, i64 32, 4, 2
  %140 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %139, i64 1, 4, 3
  %141 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 0
  %142 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 1
  %143 = insertvalue { ptr, ptr, i64 } poison, ptr %141, 0
  %144 = insertvalue { ptr, ptr, i64 } %143, ptr %142, 1
  %145 = insertvalue { ptr, ptr, i64 } %144, i64 0, 2
  %146 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 2
  %147 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 0
  %148 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 3, 1
  %149 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 0
  %150 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 4, 1
  %151 = extractvalue { ptr, ptr, i64 } %145, 0
  %152 = extractvalue { ptr, ptr, i64 } %145, 1
  %153 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } poison, ptr %151, 0
  %154 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %153, ptr %152, 1
  %155 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %154, i64 0, 2
  %156 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %155, i64 2048, 3, 0
  %157 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %156, i64 3072, 4, 0
  %158 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %157, i64 32, 3, 1
  %159 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %158, i64 96, 4, 1
  %160 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %159, i64 4, 3, 2
  %161 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %160, i64 24, 4, 2
  %162 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %161, i64 24, 3, 3
  %163 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %162, i64 1, 4, 3
  br label %164

164:                                              ; preds = %202, %123
  %165 = phi i64 [ %203, %202 ], [ 0, %123 ]
  %166 = icmp slt i64 %165, 4
  br i1 %166, label %167, label %204

167:                                              ; preds = %164
  br label %168

168:                                              ; preds = %200, %167
  %169 = phi i64 [ %201, %200 ], [ 0, %167 ]
  %170 = icmp slt i64 %169, 2048
  br i1 %170, label %171, label %202

171:                                              ; preds = %168
  br label %172

172:                                              ; preds = %198, %171
  %173 = phi i64 [ %199, %198 ], [ 0, %171 ]
  %174 = icmp slt i64 %173, 24
  br i1 %174, label %175, label %200

175:                                              ; preds = %172
  br label %176

176:                                              ; preds = %179, %175
  %177 = phi i64 [ %197, %179 ], [ 0, %175 ]
  %178 = icmp slt i64 %177, 32
  br i1 %178, label %179, label %198

179:                                              ; preds = %176
  %180 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %163, 1
  %181 = mul nuw nsw i64 %169, 3072
  %182 = mul nuw nsw i64 %177, 96
  %183 = add nuw nsw i64 %181, %182
  %184 = mul nuw nsw i64 %165, 24
  %185 = add nuw nsw i64 %183, %184
  %186 = add nuw nsw i64 %185, %173
  %187 = getelementptr inbounds nuw float, ptr %180, i64 %186
  %188 = load float, ptr %187, align 4
  %189 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %140, 1
  %190 = mul nuw nsw i64 %165, 1572864
  %191 = mul nuw nsw i64 %169, 768
  %192 = add nuw nsw i64 %190, %191
  %193 = mul nuw nsw i64 %173, 32
  %194 = add nuw nsw i64 %192, %193
  %195 = add nuw nsw i64 %194, %177
  %196 = getelementptr inbounds nuw float, ptr %189, i64 %195
  store float %188, ptr %196, align 4
  %197 = add i64 %177, 1
  br label %176

198:                                              ; preds = %176
  %199 = add i64 %173, 1
  br label %172

200:                                              ; preds = %172
  %201 = add i64 %169, 1
  br label %168

202:                                              ; preds = %168
  %203 = add i64 %165, 1
  br label %164

204:                                              ; preds = %164
  %205 = call ptr @malloc(i64 24640)
  %206 = ptrtoint ptr %205 to i64
  %207 = add i64 %206, 63
  %208 = urem i64 %207, 64
  %209 = sub i64 %207, %208
  %210 = inttoptr i64 %209 to ptr
  %211 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } poison, ptr %205, 0
  %212 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %211, ptr %210, 1
  %213 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %212, i64 0, 2
  %214 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %213, i64 4, 3, 0
  %215 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %214, i64 4, 3, 1
  %216 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %215, i64 16, 3, 2
  %217 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %216, i64 24, 3, 3
  %218 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %217, i64 1536, 4, 0
  %219 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %218, i64 384, 4, 1
  %220 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %219, i64 24, 4, 2
  %221 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %220, i64 1, 4, 3
  %222 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 0
  %223 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 1
  %224 = insertvalue { ptr, ptr, i64 } poison, ptr %222, 0
  %225 = insertvalue { ptr, ptr, i64 } %224, ptr %223, 1
  %226 = insertvalue { ptr, ptr, i64 } %225, i64 0, 2
  %227 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 2
  %228 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 0
  %229 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 3, 1
  %230 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 0
  %231 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 4, 1
  %232 = extractvalue { ptr, ptr, i64 } %226, 0
  %233 = extractvalue { ptr, ptr, i64 } %226, 1
  %234 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } poison, ptr %232, 0
  %235 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %234, ptr %233, 1
  %236 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %235, i64 0, 2
  %237 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %236, i64 4, 3, 0
  %238 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %237, i64 1536, 4, 0
  %239 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %238, i64 16, 3, 1
  %240 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %239, i64 96, 4, 1
  %241 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %240, i64 4, 3, 2
  %242 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %241, i64 24, 4, 2
  %243 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %242, i64 24, 3, 3
  %244 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %243, i64 1, 4, 3
  br label %245

245:                                              ; preds = %283, %204
  %246 = phi i64 [ %284, %283 ], [ 0, %204 ]
  %247 = icmp slt i64 %246, 4
  br i1 %247, label %248, label %285

248:                                              ; preds = %245
  br label %249

249:                                              ; preds = %281, %248
  %250 = phi i64 [ %282, %281 ], [ 0, %248 ]
  %251 = icmp slt i64 %250, 4
  br i1 %251, label %252, label %283

252:                                              ; preds = %249
  br label %253

253:                                              ; preds = %279, %252
  %254 = phi i64 [ %280, %279 ], [ 0, %252 ]
  %255 = icmp slt i64 %254, 16
  br i1 %255, label %256, label %281

256:                                              ; preds = %253
  br label %257

257:                                              ; preds = %260, %256
  %258 = phi i64 [ %278, %260 ], [ 0, %256 ]
  %259 = icmp slt i64 %258, 24
  br i1 %259, label %260, label %279

260:                                              ; preds = %257
  %261 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %244, 1
  %262 = mul nuw nsw i64 %246, 1536
  %263 = mul nuw nsw i64 %254, 96
  %264 = add nuw nsw i64 %262, %263
  %265 = mul nuw nsw i64 %250, 24
  %266 = add nuw nsw i64 %264, %265
  %267 = add nuw nsw i64 %266, %258
  %268 = getelementptr inbounds nuw float, ptr %261, i64 %267
  %269 = load float, ptr %268, align 4
  %270 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %221, 1
  %271 = mul nuw nsw i64 %246, 1536
  %272 = mul nuw nsw i64 %250, 384
  %273 = add nuw nsw i64 %271, %272
  %274 = mul nuw nsw i64 %254, 24
  %275 = add nuw nsw i64 %273, %274
  %276 = add nuw nsw i64 %275, %258
  %277 = getelementptr inbounds nuw float, ptr %270, i64 %276
  store float %269, ptr %277, align 4
  %278 = add i64 %258, 1
  br label %257

279:                                              ; preds = %257
  %280 = add i64 %254, 1
  br label %253

281:                                              ; preds = %253
  %282 = add i64 %250, 1
  br label %249

283:                                              ; preds = %249
  %284 = add i64 %246, 1
  br label %245

285:                                              ; preds = %245
  br label %286

286:                                              ; preds = %356, %285
  %287 = phi i64 [ %357, %356 ], [ 0, %285 ]
  %288 = icmp slt i64 %287, 4
  br i1 %288, label %289, label %358

289:                                              ; preds = %286
  br label %290

290:                                              ; preds = %354, %289
  %291 = phi i64 [ %355, %354 ], [ 0, %289 ]
  %292 = icmp slt i64 %291, 4
  br i1 %292, label %293, label %356

293:                                              ; preds = %290
  br label %294

294:                                              ; preds = %352, %293
  %295 = phi i64 [ %353, %352 ], [ 0, %293 ]
  %296 = icmp slt i64 %295, 2048
  br i1 %296, label %297, label %354

297:                                              ; preds = %294
  br label %298

298:                                              ; preds = %350, %297
  %299 = phi i64 [ %351, %350 ], [ 0, %297 ]
  %300 = icmp slt i64 %299, 16
  br i1 %300, label %301, label %352

301:                                              ; preds = %298
  br label %302

302:                                              ; preds = %348, %301
  %303 = phi i64 [ %349, %348 ], [ 0, %301 ]
  %304 = icmp slt i64 %303, 24
  br i1 %304, label %305, label %350

305:                                              ; preds = %302
  br label %306

306:                                              ; preds = %309, %305
  %307 = phi i64 [ %347, %309 ], [ 0, %305 ]
  %308 = icmp slt i64 %307, 32
  br i1 %308, label %309, label %348

309:                                              ; preds = %306
  %310 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %59, 1
  %311 = mul nuw nsw i64 %287, 1048576
  %312 = mul nuw nsw i64 %295, 512
  %313 = add nuw nsw i64 %311, %312
  %314 = mul nuw nsw i64 %299, 32
  %315 = add nuw nsw i64 %313, %314
  %316 = add nuw nsw i64 %315, %307
  %317 = getelementptr inbounds nuw float, ptr %310, i64 %316
  %318 = load float, ptr %317, align 4
  %319 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %140, 1
  %320 = mul nuw nsw i64 %291, 1572864
  %321 = mul nuw nsw i64 %295, 768
  %322 = add nuw nsw i64 %320, %321
  %323 = mul nuw nsw i64 %303, 32
  %324 = add nuw nsw i64 %322, %323
  %325 = add nuw nsw i64 %324, %307
  %326 = getelementptr inbounds nuw float, ptr %319, i64 %325
  %327 = load float, ptr %326, align 4
  %328 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %221, 1
  %329 = mul nuw nsw i64 %287, 1536
  %330 = mul nuw nsw i64 %291, 384
  %331 = add nuw nsw i64 %329, %330
  %332 = mul nuw nsw i64 %299, 24
  %333 = add nuw nsw i64 %331, %332
  %334 = add nuw nsw i64 %333, %303
  %335 = getelementptr inbounds nuw float, ptr %328, i64 %334
  %336 = load float, ptr %335, align 4
  %337 = fmul float %318, %327
  %338 = fadd float %336, %337
  %339 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %221, 1
  %340 = mul nuw nsw i64 %287, 1536
  %341 = mul nuw nsw i64 %291, 384
  %342 = add nuw nsw i64 %340, %341
  %343 = mul nuw nsw i64 %299, 24
  %344 = add nuw nsw i64 %342, %343
  %345 = add nuw nsw i64 %344, %303
  %346 = getelementptr inbounds nuw float, ptr %339, i64 %345
  store float %338, ptr %346, align 4
  %347 = add i64 %307, 1
  br label %306

348:                                              ; preds = %306
  %349 = add i64 %303, 1
  br label %302

350:                                              ; preds = %302
  %351 = add i64 %299, 1
  br label %298

352:                                              ; preds = %298
  %353 = add i64 %295, 1
  br label %294

354:                                              ; preds = %294
  %355 = add i64 %291, 1
  br label %290

356:                                              ; preds = %290
  %357 = add i64 %287, 1
  br label %286

358:                                              ; preds = %286
  %359 = call ptr @malloc(i64 24640)
  %360 = ptrtoint ptr %359 to i64
  %361 = add i64 %360, 63
  %362 = urem i64 %361, 64
  %363 = sub i64 %361, %362
  %364 = inttoptr i64 %363 to ptr
  %365 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } poison, ptr %359, 0
  %366 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %365, ptr %364, 1
  %367 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %366, i64 0, 2
  %368 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %367, i64 4, 3, 0
  %369 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %368, i64 16, 3, 1
  %370 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %369, i64 4, 3, 2
  %371 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %370, i64 24, 3, 3
  %372 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %371, i64 1536, 4, 0
  %373 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %372, i64 96, 4, 1
  %374 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %373, i64 24, 4, 2
  %375 = insertvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %374, i64 1, 4, 3
  br label %376

376:                                              ; preds = %414, %358
  %377 = phi i64 [ %415, %414 ], [ 0, %358 ]
  %378 = icmp slt i64 %377, 4
  br i1 %378, label %379, label %416

379:                                              ; preds = %376
  br label %380

380:                                              ; preds = %412, %379
  %381 = phi i64 [ %413, %412 ], [ 0, %379 ]
  %382 = icmp slt i64 %381, 16
  br i1 %382, label %383, label %414

383:                                              ; preds = %380
  br label %384

384:                                              ; preds = %410, %383
  %385 = phi i64 [ %411, %410 ], [ 0, %383 ]
  %386 = icmp slt i64 %385, 4
  br i1 %386, label %387, label %412

387:                                              ; preds = %384
  br label %388

388:                                              ; preds = %391, %387
  %389 = phi i64 [ %409, %391 ], [ 0, %387 ]
  %390 = icmp slt i64 %389, 24
  br i1 %390, label %391, label %410

391:                                              ; preds = %388
  %392 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %221, 1
  %393 = mul nuw nsw i64 %377, 1536
  %394 = mul nuw nsw i64 %385, 384
  %395 = add nuw nsw i64 %393, %394
  %396 = mul nuw nsw i64 %381, 24
  %397 = add nuw nsw i64 %395, %396
  %398 = add nuw nsw i64 %397, %389
  %399 = getelementptr inbounds nuw float, ptr %392, i64 %398
  %400 = load float, ptr %399, align 4
  %401 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %375, 1
  %402 = mul nuw nsw i64 %377, 1536
  %403 = mul nuw nsw i64 %381, 96
  %404 = add nuw nsw i64 %402, %403
  %405 = mul nuw nsw i64 %385, 24
  %406 = add nuw nsw i64 %404, %405
  %407 = add nuw nsw i64 %406, %389
  %408 = getelementptr inbounds nuw float, ptr %401, i64 %407
  store float %400, ptr %408, align 4
  %409 = add i64 %389, 1
  br label %388

410:                                              ; preds = %388
  %411 = add i64 %385, 1
  br label %384

412:                                              ; preds = %384
  %413 = add i64 %381, 1
  br label %380

414:                                              ; preds = %380
  %415 = add i64 %377, 1
  br label %376

416:                                              ; preds = %376
  %417 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %375, 0
  %418 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %375, 1
  %419 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %417, 0
  %420 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %419, ptr %418, 1
  %421 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %420, i64 0, 2
  %422 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %421, i64 64, 3, 0
  %423 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %422, i64 96, 4, 0
  %424 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %423, i64 96, 3, 1
  %425 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %424, i64 1, 4, 1
  br label %426

426:                                              ; preds = %444, %416
  %427 = phi i64 [ %445, %444 ], [ 0, %416 ]
  %428 = icmp slt i64 %427, 64
  br i1 %428, label %429, label %446

429:                                              ; preds = %426
  br label %430

430:                                              ; preds = %433, %429
  %431 = phi i64 [ %443, %433 ], [ 0, %429 ]
  %432 = icmp slt i64 %431, 96
  br i1 %432, label %433, label %444

433:                                              ; preds = %430
  %434 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %425, 1
  %435 = mul nuw nsw i64 %427, 96
  %436 = add nuw nsw i64 %435, %431
  %437 = getelementptr inbounds nuw float, ptr %434, i64 %436
  %438 = load float, ptr %437, align 4
  %439 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %28, 1
  %440 = mul nuw nsw i64 %427, 96
  %441 = add nuw nsw i64 %440, %431
  %442 = getelementptr inbounds nuw float, ptr %439, i64 %441
  store float %438, ptr %442, align 4
  %443 = add i64 %431, 1
  br label %430

444:                                              ; preds = %430
  %445 = add i64 %427, 1
  br label %426

446:                                              ; preds = %426
  %447 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %59, 0
  call void @free(ptr %447)
  %448 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %140, 0
  call void @free(ptr %448)
  %449 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %221, 0
  call void @free(ptr %449)
  %450 = extractvalue { ptr, ptr, i64, [4 x i64], [4 x i64] } %375, 0
  call void @free(ptr %450)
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
