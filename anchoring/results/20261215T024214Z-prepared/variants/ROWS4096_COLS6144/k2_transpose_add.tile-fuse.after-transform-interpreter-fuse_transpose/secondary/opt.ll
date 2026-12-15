; ModuleID = 'variants/ROWS4096_COLS6144/k2_transpose_add.tile-fuse.after-transform-interpreter-fuse_transpose/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #0

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @transpose_elementwise(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr writeonly captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #2 {
  %22 = tail call dereferenceable_or_null(100663360) ptr @malloc(i64 100663360)
  %23 = ptrtoint ptr %22 to i64
  %24 = add i64 %23, 63
  %25 = and i64 %24, -64
  %26 = inttoptr i64 %25 to ptr
  br label %.preheader13

.preheader13:                                     ; preds = %21, %35
  %27 = phi i64 [ 0, %21 ], [ %36, %35 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %27
  %.idx9 = mul nuw nsw i64 %27, 24576
  %28 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx9
  br label %29

29:                                               ; preds = %.preheader13, %29
  %30 = phi i64 [ 0, %.preheader13 ], [ %33, %29 ]
  %.idx8 = shl nuw nsw i64 %30, 14
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx8
  %31 = load float, ptr %gep, align 4
  %32 = getelementptr inbounds nuw float, ptr %28, i64 %30
  store float %31, ptr %32, align 4
  %33 = add nuw nsw i64 %30, 1
  %34 = icmp samesign ult i64 %30, 6143
  br i1 %34, label %29, label %35

35:                                               ; preds = %29
  %36 = add nuw nsw i64 %27, 1
  %37 = icmp samesign ult i64 %27, 4095
  br i1 %37, label %.preheader13, label %.preheader11

.preheader11:                                     ; preds = %35, %349
  %38 = phi i64 [ %350, %349 ], [ 0, %35 ]
  %.idx5 = shl nuw nsw i64 %38, 7
  %invariant.gep16 = getelementptr i8, ptr %1, i64 %.idx5
  %39 = mul nuw nsw i64 %38, 196608
  br label %40

40:                                               ; preds = %.preheader11, %346
  %41 = phi i64 [ 0, %.preheader11 ], [ %347, %346 ]
  %42 = tail call dereferenceable_or_null(4160) ptr @malloc(i64 4160)
  %43 = ptrtoint ptr %42 to i64
  %44 = add i64 %43, 63
  %45 = and i64 %44, -64
  %46 = inttoptr i64 %45 to ptr
  %.idx4 = shl nuw nsw i64 %41, 19
  %gep17 = getelementptr i8, ptr %invariant.gep16, i64 %.idx4
  br label %.preheader10

.preheader10:                                     ; preds = %40, %.preheader10
  %47 = phi i64 [ 0, %40 ], [ %112, %.preheader10 ]
  %invariant.gep14 = getelementptr float, ptr %gep17, i64 %47
  %.idx7 = shl nuw nsw i64 %47, 7
  %48 = getelementptr inbounds nuw i8, ptr %46, i64 %.idx7
  %49 = load float, ptr %invariant.gep14, align 4
  store float %49, ptr %48, align 64
  %gep15.1 = getelementptr i8, ptr %invariant.gep14, i64 16384
  %50 = load float, ptr %gep15.1, align 4
  %51 = getelementptr inbounds nuw i8, ptr %48, i64 4
  store float %50, ptr %51, align 4
  %gep15.2 = getelementptr i8, ptr %invariant.gep14, i64 32768
  %52 = load float, ptr %gep15.2, align 4
  %53 = getelementptr inbounds nuw i8, ptr %48, i64 8
  store float %52, ptr %53, align 8
  %gep15.3 = getelementptr i8, ptr %invariant.gep14, i64 49152
  %54 = load float, ptr %gep15.3, align 4
  %55 = getelementptr inbounds nuw i8, ptr %48, i64 12
  store float %54, ptr %55, align 4
  %gep15.4 = getelementptr i8, ptr %invariant.gep14, i64 65536
  %56 = load float, ptr %gep15.4, align 4
  %57 = getelementptr inbounds nuw i8, ptr %48, i64 16
  store float %56, ptr %57, align 16
  %gep15.5 = getelementptr i8, ptr %invariant.gep14, i64 81920
  %58 = load float, ptr %gep15.5, align 4
  %59 = getelementptr inbounds nuw i8, ptr %48, i64 20
  store float %58, ptr %59, align 4
  %gep15.6 = getelementptr i8, ptr %invariant.gep14, i64 98304
  %60 = load float, ptr %gep15.6, align 4
  %61 = getelementptr inbounds nuw i8, ptr %48, i64 24
  store float %60, ptr %61, align 8
  %gep15.7 = getelementptr i8, ptr %invariant.gep14, i64 114688
  %62 = load float, ptr %gep15.7, align 4
  %63 = getelementptr inbounds nuw i8, ptr %48, i64 28
  store float %62, ptr %63, align 4
  %gep15.8 = getelementptr i8, ptr %invariant.gep14, i64 131072
  %64 = load float, ptr %gep15.8, align 4
  %65 = getelementptr inbounds nuw i8, ptr %48, i64 32
  store float %64, ptr %65, align 32
  %gep15.9 = getelementptr i8, ptr %invariant.gep14, i64 147456
  %66 = load float, ptr %gep15.9, align 4
  %67 = getelementptr inbounds nuw i8, ptr %48, i64 36
  store float %66, ptr %67, align 4
  %gep15.10 = getelementptr i8, ptr %invariant.gep14, i64 163840
  %68 = load float, ptr %gep15.10, align 4
  %69 = getelementptr inbounds nuw i8, ptr %48, i64 40
  store float %68, ptr %69, align 8
  %gep15.11 = getelementptr i8, ptr %invariant.gep14, i64 180224
  %70 = load float, ptr %gep15.11, align 4
  %71 = getelementptr inbounds nuw i8, ptr %48, i64 44
  store float %70, ptr %71, align 4
  %gep15.12 = getelementptr i8, ptr %invariant.gep14, i64 196608
  %72 = load float, ptr %gep15.12, align 4
  %73 = getelementptr inbounds nuw i8, ptr %48, i64 48
  store float %72, ptr %73, align 16
  %gep15.13 = getelementptr i8, ptr %invariant.gep14, i64 212992
  %74 = load float, ptr %gep15.13, align 4
  %75 = getelementptr inbounds nuw i8, ptr %48, i64 52
  store float %74, ptr %75, align 4
  %gep15.14 = getelementptr i8, ptr %invariant.gep14, i64 229376
  %76 = load float, ptr %gep15.14, align 4
  %77 = getelementptr inbounds nuw i8, ptr %48, i64 56
  store float %76, ptr %77, align 8
  %gep15.15 = getelementptr i8, ptr %invariant.gep14, i64 245760
  %78 = load float, ptr %gep15.15, align 4
  %79 = getelementptr inbounds nuw i8, ptr %48, i64 60
  store float %78, ptr %79, align 4
  %gep15.16 = getelementptr i8, ptr %invariant.gep14, i64 262144
  %80 = load float, ptr %gep15.16, align 4
  %81 = getelementptr inbounds nuw i8, ptr %48, i64 64
  store float %80, ptr %81, align 64
  %gep15.17 = getelementptr i8, ptr %invariant.gep14, i64 278528
  %82 = load float, ptr %gep15.17, align 4
  %83 = getelementptr inbounds nuw i8, ptr %48, i64 68
  store float %82, ptr %83, align 4
  %gep15.18 = getelementptr i8, ptr %invariant.gep14, i64 294912
  %84 = load float, ptr %gep15.18, align 4
  %85 = getelementptr inbounds nuw i8, ptr %48, i64 72
  store float %84, ptr %85, align 8
  %gep15.19 = getelementptr i8, ptr %invariant.gep14, i64 311296
  %86 = load float, ptr %gep15.19, align 4
  %87 = getelementptr inbounds nuw i8, ptr %48, i64 76
  store float %86, ptr %87, align 4
  %gep15.20 = getelementptr i8, ptr %invariant.gep14, i64 327680
  %88 = load float, ptr %gep15.20, align 4
  %89 = getelementptr inbounds nuw i8, ptr %48, i64 80
  store float %88, ptr %89, align 16
  %gep15.21 = getelementptr i8, ptr %invariant.gep14, i64 344064
  %90 = load float, ptr %gep15.21, align 4
  %91 = getelementptr inbounds nuw i8, ptr %48, i64 84
  store float %90, ptr %91, align 4
  %gep15.22 = getelementptr i8, ptr %invariant.gep14, i64 360448
  %92 = load float, ptr %gep15.22, align 4
  %93 = getelementptr inbounds nuw i8, ptr %48, i64 88
  store float %92, ptr %93, align 8
  %gep15.23 = getelementptr i8, ptr %invariant.gep14, i64 376832
  %94 = load float, ptr %gep15.23, align 4
  %95 = getelementptr inbounds nuw i8, ptr %48, i64 92
  store float %94, ptr %95, align 4
  %gep15.24 = getelementptr i8, ptr %invariant.gep14, i64 393216
  %96 = load float, ptr %gep15.24, align 4
  %97 = getelementptr inbounds nuw i8, ptr %48, i64 96
  store float %96, ptr %97, align 32
  %gep15.25 = getelementptr i8, ptr %invariant.gep14, i64 409600
  %98 = load float, ptr %gep15.25, align 4
  %99 = getelementptr inbounds nuw i8, ptr %48, i64 100
  store float %98, ptr %99, align 4
  %gep15.26 = getelementptr i8, ptr %invariant.gep14, i64 425984
  %100 = load float, ptr %gep15.26, align 4
  %101 = getelementptr inbounds nuw i8, ptr %48, i64 104
  store float %100, ptr %101, align 8
  %gep15.27 = getelementptr i8, ptr %invariant.gep14, i64 442368
  %102 = load float, ptr %gep15.27, align 4
  %103 = getelementptr inbounds nuw i8, ptr %48, i64 108
  store float %102, ptr %103, align 4
  %gep15.28 = getelementptr i8, ptr %invariant.gep14, i64 458752
  %104 = load float, ptr %gep15.28, align 4
  %105 = getelementptr inbounds nuw i8, ptr %48, i64 112
  store float %104, ptr %105, align 16
  %gep15.29 = getelementptr i8, ptr %invariant.gep14, i64 475136
  %106 = load float, ptr %gep15.29, align 4
  %107 = getelementptr inbounds nuw i8, ptr %48, i64 116
  store float %106, ptr %107, align 4
  %gep15.30 = getelementptr i8, ptr %invariant.gep14, i64 491520
  %108 = load float, ptr %gep15.30, align 4
  %109 = getelementptr inbounds nuw i8, ptr %48, i64 120
  store float %108, ptr %109, align 8
  %gep15.31 = getelementptr i8, ptr %invariant.gep14, i64 507904
  %110 = load float, ptr %gep15.31, align 4
  %111 = getelementptr inbounds nuw i8, ptr %48, i64 124
  store float %110, ptr %111, align 4
  %112 = add nuw nsw i64 %47, 1
  %113 = icmp samesign ult i64 %47, 31
  br i1 %113, label %.preheader10, label %114

114:                                              ; preds = %.preheader10
  %115 = shl nuw nsw i64 %41, 5
  %116 = add nuw nsw i64 %115, %39
  %117 = getelementptr float, ptr %8, i64 %116
  %118 = getelementptr float, ptr %15, i64 %116
  br label %.preheader

.preheader:                                       ; preds = %114, %.preheader
  %119 = phi i64 [ 0, %114 ], [ %344, %.preheader ]
  %.idx = shl nuw nsw i64 %119, 7
  %120 = getelementptr inbounds nuw i8, ptr %46, i64 %.idx
  %121 = mul nuw nsw i64 %119, 6144
  %122 = load float, ptr %120, align 64
  %123 = getelementptr inbounds nuw float, ptr %117, i64 %121
  %124 = load float, ptr %123, align 4
  %125 = fadd float %122, %124
  %126 = getelementptr inbounds nuw float, ptr %118, i64 %121
  store float %125, ptr %126, align 4
  %127 = getelementptr inbounds nuw i8, ptr %120, i64 4
  %128 = load float, ptr %127, align 4
  %129 = or disjoint i64 %121, 1
  %130 = getelementptr inbounds nuw float, ptr %117, i64 %129
  %131 = load float, ptr %130, align 4
  %132 = fadd float %128, %131
  %133 = getelementptr inbounds nuw float, ptr %118, i64 %129
  store float %132, ptr %133, align 4
  %134 = getelementptr inbounds nuw i8, ptr %120, i64 8
  %135 = load float, ptr %134, align 8
  %136 = or disjoint i64 %121, 2
  %137 = getelementptr inbounds nuw float, ptr %117, i64 %136
  %138 = load float, ptr %137, align 4
  %139 = fadd float %135, %138
  %140 = getelementptr inbounds nuw float, ptr %118, i64 %136
  store float %139, ptr %140, align 4
  %141 = getelementptr inbounds nuw i8, ptr %120, i64 12
  %142 = load float, ptr %141, align 4
  %143 = or disjoint i64 %121, 3
  %144 = getelementptr inbounds nuw float, ptr %117, i64 %143
  %145 = load float, ptr %144, align 4
  %146 = fadd float %142, %145
  %147 = getelementptr inbounds nuw float, ptr %118, i64 %143
  store float %146, ptr %147, align 4
  %148 = getelementptr inbounds nuw i8, ptr %120, i64 16
  %149 = load float, ptr %148, align 16
  %150 = or disjoint i64 %121, 4
  %151 = getelementptr inbounds nuw float, ptr %117, i64 %150
  %152 = load float, ptr %151, align 4
  %153 = fadd float %149, %152
  %154 = getelementptr inbounds nuw float, ptr %118, i64 %150
  store float %153, ptr %154, align 4
  %155 = getelementptr inbounds nuw i8, ptr %120, i64 20
  %156 = load float, ptr %155, align 4
  %157 = or disjoint i64 %121, 5
  %158 = getelementptr inbounds nuw float, ptr %117, i64 %157
  %159 = load float, ptr %158, align 4
  %160 = fadd float %156, %159
  %161 = getelementptr inbounds nuw float, ptr %118, i64 %157
  store float %160, ptr %161, align 4
  %162 = getelementptr inbounds nuw i8, ptr %120, i64 24
  %163 = load float, ptr %162, align 8
  %164 = or disjoint i64 %121, 6
  %165 = getelementptr inbounds nuw float, ptr %117, i64 %164
  %166 = load float, ptr %165, align 4
  %167 = fadd float %163, %166
  %168 = getelementptr inbounds nuw float, ptr %118, i64 %164
  store float %167, ptr %168, align 4
  %169 = getelementptr inbounds nuw i8, ptr %120, i64 28
  %170 = load float, ptr %169, align 4
  %171 = or disjoint i64 %121, 7
  %172 = getelementptr inbounds nuw float, ptr %117, i64 %171
  %173 = load float, ptr %172, align 4
  %174 = fadd float %170, %173
  %175 = getelementptr inbounds nuw float, ptr %118, i64 %171
  store float %174, ptr %175, align 4
  %176 = getelementptr inbounds nuw i8, ptr %120, i64 32
  %177 = load float, ptr %176, align 32
  %178 = or disjoint i64 %121, 8
  %179 = getelementptr inbounds nuw float, ptr %117, i64 %178
  %180 = load float, ptr %179, align 4
  %181 = fadd float %177, %180
  %182 = getelementptr inbounds nuw float, ptr %118, i64 %178
  store float %181, ptr %182, align 4
  %183 = getelementptr inbounds nuw i8, ptr %120, i64 36
  %184 = load float, ptr %183, align 4
  %185 = or disjoint i64 %121, 9
  %186 = getelementptr inbounds nuw float, ptr %117, i64 %185
  %187 = load float, ptr %186, align 4
  %188 = fadd float %184, %187
  %189 = getelementptr inbounds nuw float, ptr %118, i64 %185
  store float %188, ptr %189, align 4
  %190 = getelementptr inbounds nuw i8, ptr %120, i64 40
  %191 = load float, ptr %190, align 8
  %192 = or disjoint i64 %121, 10
  %193 = getelementptr inbounds nuw float, ptr %117, i64 %192
  %194 = load float, ptr %193, align 4
  %195 = fadd float %191, %194
  %196 = getelementptr inbounds nuw float, ptr %118, i64 %192
  store float %195, ptr %196, align 4
  %197 = getelementptr inbounds nuw i8, ptr %120, i64 44
  %198 = load float, ptr %197, align 4
  %199 = or disjoint i64 %121, 11
  %200 = getelementptr inbounds nuw float, ptr %117, i64 %199
  %201 = load float, ptr %200, align 4
  %202 = fadd float %198, %201
  %203 = getelementptr inbounds nuw float, ptr %118, i64 %199
  store float %202, ptr %203, align 4
  %204 = getelementptr inbounds nuw i8, ptr %120, i64 48
  %205 = load float, ptr %204, align 16
  %206 = or disjoint i64 %121, 12
  %207 = getelementptr inbounds nuw float, ptr %117, i64 %206
  %208 = load float, ptr %207, align 4
  %209 = fadd float %205, %208
  %210 = getelementptr inbounds nuw float, ptr %118, i64 %206
  store float %209, ptr %210, align 4
  %211 = getelementptr inbounds nuw i8, ptr %120, i64 52
  %212 = load float, ptr %211, align 4
  %213 = or disjoint i64 %121, 13
  %214 = getelementptr inbounds nuw float, ptr %117, i64 %213
  %215 = load float, ptr %214, align 4
  %216 = fadd float %212, %215
  %217 = getelementptr inbounds nuw float, ptr %118, i64 %213
  store float %216, ptr %217, align 4
  %218 = getelementptr inbounds nuw i8, ptr %120, i64 56
  %219 = load float, ptr %218, align 8
  %220 = or disjoint i64 %121, 14
  %221 = getelementptr inbounds nuw float, ptr %117, i64 %220
  %222 = load float, ptr %221, align 4
  %223 = fadd float %219, %222
  %224 = getelementptr inbounds nuw float, ptr %118, i64 %220
  store float %223, ptr %224, align 4
  %225 = getelementptr inbounds nuw i8, ptr %120, i64 60
  %226 = load float, ptr %225, align 4
  %227 = or disjoint i64 %121, 15
  %228 = getelementptr inbounds nuw float, ptr %117, i64 %227
  %229 = load float, ptr %228, align 4
  %230 = fadd float %226, %229
  %231 = getelementptr inbounds nuw float, ptr %118, i64 %227
  store float %230, ptr %231, align 4
  %232 = getelementptr inbounds nuw i8, ptr %120, i64 64
  %233 = load float, ptr %232, align 64
  %234 = or disjoint i64 %121, 16
  %235 = getelementptr inbounds nuw float, ptr %117, i64 %234
  %236 = load float, ptr %235, align 4
  %237 = fadd float %233, %236
  %238 = getelementptr inbounds nuw float, ptr %118, i64 %234
  store float %237, ptr %238, align 4
  %239 = getelementptr inbounds nuw i8, ptr %120, i64 68
  %240 = load float, ptr %239, align 4
  %241 = or disjoint i64 %121, 17
  %242 = getelementptr inbounds nuw float, ptr %117, i64 %241
  %243 = load float, ptr %242, align 4
  %244 = fadd float %240, %243
  %245 = getelementptr inbounds nuw float, ptr %118, i64 %241
  store float %244, ptr %245, align 4
  %246 = getelementptr inbounds nuw i8, ptr %120, i64 72
  %247 = load float, ptr %246, align 8
  %248 = or disjoint i64 %121, 18
  %249 = getelementptr inbounds nuw float, ptr %117, i64 %248
  %250 = load float, ptr %249, align 4
  %251 = fadd float %247, %250
  %252 = getelementptr inbounds nuw float, ptr %118, i64 %248
  store float %251, ptr %252, align 4
  %253 = getelementptr inbounds nuw i8, ptr %120, i64 76
  %254 = load float, ptr %253, align 4
  %255 = or disjoint i64 %121, 19
  %256 = getelementptr inbounds nuw float, ptr %117, i64 %255
  %257 = load float, ptr %256, align 4
  %258 = fadd float %254, %257
  %259 = getelementptr inbounds nuw float, ptr %118, i64 %255
  store float %258, ptr %259, align 4
  %260 = getelementptr inbounds nuw i8, ptr %120, i64 80
  %261 = load float, ptr %260, align 16
  %262 = or disjoint i64 %121, 20
  %263 = getelementptr inbounds nuw float, ptr %117, i64 %262
  %264 = load float, ptr %263, align 4
  %265 = fadd float %261, %264
  %266 = getelementptr inbounds nuw float, ptr %118, i64 %262
  store float %265, ptr %266, align 4
  %267 = getelementptr inbounds nuw i8, ptr %120, i64 84
  %268 = load float, ptr %267, align 4
  %269 = or disjoint i64 %121, 21
  %270 = getelementptr inbounds nuw float, ptr %117, i64 %269
  %271 = load float, ptr %270, align 4
  %272 = fadd float %268, %271
  %273 = getelementptr inbounds nuw float, ptr %118, i64 %269
  store float %272, ptr %273, align 4
  %274 = getelementptr inbounds nuw i8, ptr %120, i64 88
  %275 = load float, ptr %274, align 8
  %276 = or disjoint i64 %121, 22
  %277 = getelementptr inbounds nuw float, ptr %117, i64 %276
  %278 = load float, ptr %277, align 4
  %279 = fadd float %275, %278
  %280 = getelementptr inbounds nuw float, ptr %118, i64 %276
  store float %279, ptr %280, align 4
  %281 = getelementptr inbounds nuw i8, ptr %120, i64 92
  %282 = load float, ptr %281, align 4
  %283 = or disjoint i64 %121, 23
  %284 = getelementptr inbounds nuw float, ptr %117, i64 %283
  %285 = load float, ptr %284, align 4
  %286 = fadd float %282, %285
  %287 = getelementptr inbounds nuw float, ptr %118, i64 %283
  store float %286, ptr %287, align 4
  %288 = getelementptr inbounds nuw i8, ptr %120, i64 96
  %289 = load float, ptr %288, align 32
  %290 = or disjoint i64 %121, 24
  %291 = getelementptr inbounds nuw float, ptr %117, i64 %290
  %292 = load float, ptr %291, align 4
  %293 = fadd float %289, %292
  %294 = getelementptr inbounds nuw float, ptr %118, i64 %290
  store float %293, ptr %294, align 4
  %295 = getelementptr inbounds nuw i8, ptr %120, i64 100
  %296 = load float, ptr %295, align 4
  %297 = or disjoint i64 %121, 25
  %298 = getelementptr inbounds nuw float, ptr %117, i64 %297
  %299 = load float, ptr %298, align 4
  %300 = fadd float %296, %299
  %301 = getelementptr inbounds nuw float, ptr %118, i64 %297
  store float %300, ptr %301, align 4
  %302 = getelementptr inbounds nuw i8, ptr %120, i64 104
  %303 = load float, ptr %302, align 8
  %304 = or disjoint i64 %121, 26
  %305 = getelementptr inbounds nuw float, ptr %117, i64 %304
  %306 = load float, ptr %305, align 4
  %307 = fadd float %303, %306
  %308 = getelementptr inbounds nuw float, ptr %118, i64 %304
  store float %307, ptr %308, align 4
  %309 = getelementptr inbounds nuw i8, ptr %120, i64 108
  %310 = load float, ptr %309, align 4
  %311 = or disjoint i64 %121, 27
  %312 = getelementptr inbounds nuw float, ptr %117, i64 %311
  %313 = load float, ptr %312, align 4
  %314 = fadd float %310, %313
  %315 = getelementptr inbounds nuw float, ptr %118, i64 %311
  store float %314, ptr %315, align 4
  %316 = getelementptr inbounds nuw i8, ptr %120, i64 112
  %317 = load float, ptr %316, align 16
  %318 = or disjoint i64 %121, 28
  %319 = getelementptr inbounds nuw float, ptr %117, i64 %318
  %320 = load float, ptr %319, align 4
  %321 = fadd float %317, %320
  %322 = getelementptr inbounds nuw float, ptr %118, i64 %318
  store float %321, ptr %322, align 4
  %323 = getelementptr inbounds nuw i8, ptr %120, i64 116
  %324 = load float, ptr %323, align 4
  %325 = or disjoint i64 %121, 29
  %326 = getelementptr inbounds nuw float, ptr %117, i64 %325
  %327 = load float, ptr %326, align 4
  %328 = fadd float %324, %327
  %329 = getelementptr inbounds nuw float, ptr %118, i64 %325
  store float %328, ptr %329, align 4
  %330 = getelementptr inbounds nuw i8, ptr %120, i64 120
  %331 = load float, ptr %330, align 8
  %332 = or disjoint i64 %121, 30
  %333 = getelementptr inbounds nuw float, ptr %117, i64 %332
  %334 = load float, ptr %333, align 4
  %335 = fadd float %331, %334
  %336 = getelementptr inbounds nuw float, ptr %118, i64 %332
  store float %335, ptr %336, align 4
  %337 = getelementptr inbounds nuw i8, ptr %120, i64 124
  %338 = load float, ptr %337, align 4
  %339 = or disjoint i64 %121, 31
  %340 = getelementptr inbounds nuw float, ptr %117, i64 %339
  %341 = load float, ptr %340, align 4
  %342 = fadd float %338, %341
  %343 = getelementptr inbounds nuw float, ptr %118, i64 %339
  store float %342, ptr %343, align 4
  %344 = add nuw nsw i64 %119, 1
  %345 = icmp samesign ult i64 %119, 31
  br i1 %345, label %.preheader, label %346

346:                                              ; preds = %.preheader
  tail call void @free(ptr %42)
  %347 = add nuw nsw i64 %41, 1
  %348 = icmp samesign ult i64 %41, 191
  br i1 %348, label %40, label %349

349:                                              ; preds = %346
  %350 = add nuw nsw i64 %38, 1
  %351 = icmp samesign ult i64 %38, 127
  br i1 %351, label %.preheader11, label %352

352:                                              ; preds = %349
  tail call void @free(ptr %22)
  ret void
}

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @_mlir_ciface_transpose_elementwise(ptr readonly captures(none) %0, ptr readonly captures(none) %1, ptr readonly captures(none) %2) local_unnamed_addr #2 {
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  tail call void @transpose_elementwise(ptr poison, ptr %.unpack2, i64 poison, i64 poison, i64 poison, i64 poison, i64 poison, ptr poison, ptr %.unpack17, i64 poison, i64 poison, i64 poison, i64 poison, i64 poison, ptr poison, ptr %.unpack32, i64 poison, i64 poison, i64 poison, i64 poison, i64 poison)
  ret void
}

attributes #0 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #2 = { nounwind memory(readwrite, target_mem0: none, target_mem1: none) }

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
