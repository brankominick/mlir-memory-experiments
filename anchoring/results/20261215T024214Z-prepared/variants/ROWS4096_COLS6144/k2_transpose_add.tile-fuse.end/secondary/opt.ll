; ModuleID = 'variants/ROWS4096_COLS6144/k2_transpose_add.tile-fuse.end/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #0

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @transpose_elementwise(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr writeonly captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #2 {
  br label %.preheader8

.preheader8:                                      ; preds = %21, %333
  %22 = phi i64 [ 0, %21 ], [ %334, %333 ]
  %.idx4 = shl nuw nsw i64 %22, 7
  %invariant.gep9 = getelementptr i8, ptr %1, i64 %.idx4
  %23 = mul nuw nsw i64 %22, 196608
  br label %24

24:                                               ; preds = %.preheader8, %330
  %25 = phi i64 [ 0, %.preheader8 ], [ %331, %330 ]
  %26 = tail call dereferenceable_or_null(4160) ptr @malloc(i64 4160)
  %27 = ptrtoint ptr %26 to i64
  %28 = add i64 %27, 63
  %29 = and i64 %28, -64
  %30 = inttoptr i64 %29 to ptr
  %.idx3 = shl nuw nsw i64 %25, 19
  %gep10 = getelementptr i8, ptr %invariant.gep9, i64 %.idx3
  br label %.preheader7

.preheader7:                                      ; preds = %24, %.preheader7
  %31 = phi i64 [ 0, %24 ], [ %96, %.preheader7 ]
  %invariant.gep = getelementptr float, ptr %gep10, i64 %31
  %.idx6 = shl nuw nsw i64 %31, 7
  %32 = getelementptr inbounds nuw i8, ptr %30, i64 %.idx6
  %33 = load float, ptr %invariant.gep, align 4
  store float %33, ptr %32, align 64
  %gep.1 = getelementptr i8, ptr %invariant.gep, i64 16384
  %34 = load float, ptr %gep.1, align 4
  %35 = getelementptr inbounds nuw i8, ptr %32, i64 4
  store float %34, ptr %35, align 4
  %gep.2 = getelementptr i8, ptr %invariant.gep, i64 32768
  %36 = load float, ptr %gep.2, align 4
  %37 = getelementptr inbounds nuw i8, ptr %32, i64 8
  store float %36, ptr %37, align 8
  %gep.3 = getelementptr i8, ptr %invariant.gep, i64 49152
  %38 = load float, ptr %gep.3, align 4
  %39 = getelementptr inbounds nuw i8, ptr %32, i64 12
  store float %38, ptr %39, align 4
  %gep.4 = getelementptr i8, ptr %invariant.gep, i64 65536
  %40 = load float, ptr %gep.4, align 4
  %41 = getelementptr inbounds nuw i8, ptr %32, i64 16
  store float %40, ptr %41, align 16
  %gep.5 = getelementptr i8, ptr %invariant.gep, i64 81920
  %42 = load float, ptr %gep.5, align 4
  %43 = getelementptr inbounds nuw i8, ptr %32, i64 20
  store float %42, ptr %43, align 4
  %gep.6 = getelementptr i8, ptr %invariant.gep, i64 98304
  %44 = load float, ptr %gep.6, align 4
  %45 = getelementptr inbounds nuw i8, ptr %32, i64 24
  store float %44, ptr %45, align 8
  %gep.7 = getelementptr i8, ptr %invariant.gep, i64 114688
  %46 = load float, ptr %gep.7, align 4
  %47 = getelementptr inbounds nuw i8, ptr %32, i64 28
  store float %46, ptr %47, align 4
  %gep.8 = getelementptr i8, ptr %invariant.gep, i64 131072
  %48 = load float, ptr %gep.8, align 4
  %49 = getelementptr inbounds nuw i8, ptr %32, i64 32
  store float %48, ptr %49, align 32
  %gep.9 = getelementptr i8, ptr %invariant.gep, i64 147456
  %50 = load float, ptr %gep.9, align 4
  %51 = getelementptr inbounds nuw i8, ptr %32, i64 36
  store float %50, ptr %51, align 4
  %gep.10 = getelementptr i8, ptr %invariant.gep, i64 163840
  %52 = load float, ptr %gep.10, align 4
  %53 = getelementptr inbounds nuw i8, ptr %32, i64 40
  store float %52, ptr %53, align 8
  %gep.11 = getelementptr i8, ptr %invariant.gep, i64 180224
  %54 = load float, ptr %gep.11, align 4
  %55 = getelementptr inbounds nuw i8, ptr %32, i64 44
  store float %54, ptr %55, align 4
  %gep.12 = getelementptr i8, ptr %invariant.gep, i64 196608
  %56 = load float, ptr %gep.12, align 4
  %57 = getelementptr inbounds nuw i8, ptr %32, i64 48
  store float %56, ptr %57, align 16
  %gep.13 = getelementptr i8, ptr %invariant.gep, i64 212992
  %58 = load float, ptr %gep.13, align 4
  %59 = getelementptr inbounds nuw i8, ptr %32, i64 52
  store float %58, ptr %59, align 4
  %gep.14 = getelementptr i8, ptr %invariant.gep, i64 229376
  %60 = load float, ptr %gep.14, align 4
  %61 = getelementptr inbounds nuw i8, ptr %32, i64 56
  store float %60, ptr %61, align 8
  %gep.15 = getelementptr i8, ptr %invariant.gep, i64 245760
  %62 = load float, ptr %gep.15, align 4
  %63 = getelementptr inbounds nuw i8, ptr %32, i64 60
  store float %62, ptr %63, align 4
  %gep.16 = getelementptr i8, ptr %invariant.gep, i64 262144
  %64 = load float, ptr %gep.16, align 4
  %65 = getelementptr inbounds nuw i8, ptr %32, i64 64
  store float %64, ptr %65, align 64
  %gep.17 = getelementptr i8, ptr %invariant.gep, i64 278528
  %66 = load float, ptr %gep.17, align 4
  %67 = getelementptr inbounds nuw i8, ptr %32, i64 68
  store float %66, ptr %67, align 4
  %gep.18 = getelementptr i8, ptr %invariant.gep, i64 294912
  %68 = load float, ptr %gep.18, align 4
  %69 = getelementptr inbounds nuw i8, ptr %32, i64 72
  store float %68, ptr %69, align 8
  %gep.19 = getelementptr i8, ptr %invariant.gep, i64 311296
  %70 = load float, ptr %gep.19, align 4
  %71 = getelementptr inbounds nuw i8, ptr %32, i64 76
  store float %70, ptr %71, align 4
  %gep.20 = getelementptr i8, ptr %invariant.gep, i64 327680
  %72 = load float, ptr %gep.20, align 4
  %73 = getelementptr inbounds nuw i8, ptr %32, i64 80
  store float %72, ptr %73, align 16
  %gep.21 = getelementptr i8, ptr %invariant.gep, i64 344064
  %74 = load float, ptr %gep.21, align 4
  %75 = getelementptr inbounds nuw i8, ptr %32, i64 84
  store float %74, ptr %75, align 4
  %gep.22 = getelementptr i8, ptr %invariant.gep, i64 360448
  %76 = load float, ptr %gep.22, align 4
  %77 = getelementptr inbounds nuw i8, ptr %32, i64 88
  store float %76, ptr %77, align 8
  %gep.23 = getelementptr i8, ptr %invariant.gep, i64 376832
  %78 = load float, ptr %gep.23, align 4
  %79 = getelementptr inbounds nuw i8, ptr %32, i64 92
  store float %78, ptr %79, align 4
  %gep.24 = getelementptr i8, ptr %invariant.gep, i64 393216
  %80 = load float, ptr %gep.24, align 4
  %81 = getelementptr inbounds nuw i8, ptr %32, i64 96
  store float %80, ptr %81, align 32
  %gep.25 = getelementptr i8, ptr %invariant.gep, i64 409600
  %82 = load float, ptr %gep.25, align 4
  %83 = getelementptr inbounds nuw i8, ptr %32, i64 100
  store float %82, ptr %83, align 4
  %gep.26 = getelementptr i8, ptr %invariant.gep, i64 425984
  %84 = load float, ptr %gep.26, align 4
  %85 = getelementptr inbounds nuw i8, ptr %32, i64 104
  store float %84, ptr %85, align 8
  %gep.27 = getelementptr i8, ptr %invariant.gep, i64 442368
  %86 = load float, ptr %gep.27, align 4
  %87 = getelementptr inbounds nuw i8, ptr %32, i64 108
  store float %86, ptr %87, align 4
  %gep.28 = getelementptr i8, ptr %invariant.gep, i64 458752
  %88 = load float, ptr %gep.28, align 4
  %89 = getelementptr inbounds nuw i8, ptr %32, i64 112
  store float %88, ptr %89, align 16
  %gep.29 = getelementptr i8, ptr %invariant.gep, i64 475136
  %90 = load float, ptr %gep.29, align 4
  %91 = getelementptr inbounds nuw i8, ptr %32, i64 116
  store float %90, ptr %91, align 4
  %gep.30 = getelementptr i8, ptr %invariant.gep, i64 491520
  %92 = load float, ptr %gep.30, align 4
  %93 = getelementptr inbounds nuw i8, ptr %32, i64 120
  store float %92, ptr %93, align 8
  %gep.31 = getelementptr i8, ptr %invariant.gep, i64 507904
  %94 = load float, ptr %gep.31, align 4
  %95 = getelementptr inbounds nuw i8, ptr %32, i64 124
  store float %94, ptr %95, align 4
  %96 = add nuw nsw i64 %31, 1
  %97 = icmp samesign ult i64 %31, 31
  br i1 %97, label %.preheader7, label %98

98:                                               ; preds = %.preheader7
  %99 = shl nuw nsw i64 %25, 5
  %100 = add nuw nsw i64 %99, %23
  %101 = getelementptr float, ptr %8, i64 %100
  %102 = getelementptr float, ptr %15, i64 %100
  br label %.preheader

.preheader:                                       ; preds = %98, %.preheader
  %103 = phi i64 [ 0, %98 ], [ %328, %.preheader ]
  %.idx = shl nuw nsw i64 %103, 7
  %104 = getelementptr inbounds nuw i8, ptr %30, i64 %.idx
  %105 = mul nuw nsw i64 %103, 6144
  %106 = load float, ptr %104, align 64
  %107 = getelementptr inbounds nuw float, ptr %101, i64 %105
  %108 = load float, ptr %107, align 4
  %109 = fadd float %106, %108
  %110 = getelementptr inbounds nuw float, ptr %102, i64 %105
  store float %109, ptr %110, align 4
  %111 = getelementptr inbounds nuw i8, ptr %104, i64 4
  %112 = load float, ptr %111, align 4
  %113 = or disjoint i64 %105, 1
  %114 = getelementptr inbounds nuw float, ptr %101, i64 %113
  %115 = load float, ptr %114, align 4
  %116 = fadd float %112, %115
  %117 = getelementptr inbounds nuw float, ptr %102, i64 %113
  store float %116, ptr %117, align 4
  %118 = getelementptr inbounds nuw i8, ptr %104, i64 8
  %119 = load float, ptr %118, align 8
  %120 = or disjoint i64 %105, 2
  %121 = getelementptr inbounds nuw float, ptr %101, i64 %120
  %122 = load float, ptr %121, align 4
  %123 = fadd float %119, %122
  %124 = getelementptr inbounds nuw float, ptr %102, i64 %120
  store float %123, ptr %124, align 4
  %125 = getelementptr inbounds nuw i8, ptr %104, i64 12
  %126 = load float, ptr %125, align 4
  %127 = or disjoint i64 %105, 3
  %128 = getelementptr inbounds nuw float, ptr %101, i64 %127
  %129 = load float, ptr %128, align 4
  %130 = fadd float %126, %129
  %131 = getelementptr inbounds nuw float, ptr %102, i64 %127
  store float %130, ptr %131, align 4
  %132 = getelementptr inbounds nuw i8, ptr %104, i64 16
  %133 = load float, ptr %132, align 16
  %134 = or disjoint i64 %105, 4
  %135 = getelementptr inbounds nuw float, ptr %101, i64 %134
  %136 = load float, ptr %135, align 4
  %137 = fadd float %133, %136
  %138 = getelementptr inbounds nuw float, ptr %102, i64 %134
  store float %137, ptr %138, align 4
  %139 = getelementptr inbounds nuw i8, ptr %104, i64 20
  %140 = load float, ptr %139, align 4
  %141 = or disjoint i64 %105, 5
  %142 = getelementptr inbounds nuw float, ptr %101, i64 %141
  %143 = load float, ptr %142, align 4
  %144 = fadd float %140, %143
  %145 = getelementptr inbounds nuw float, ptr %102, i64 %141
  store float %144, ptr %145, align 4
  %146 = getelementptr inbounds nuw i8, ptr %104, i64 24
  %147 = load float, ptr %146, align 8
  %148 = or disjoint i64 %105, 6
  %149 = getelementptr inbounds nuw float, ptr %101, i64 %148
  %150 = load float, ptr %149, align 4
  %151 = fadd float %147, %150
  %152 = getelementptr inbounds nuw float, ptr %102, i64 %148
  store float %151, ptr %152, align 4
  %153 = getelementptr inbounds nuw i8, ptr %104, i64 28
  %154 = load float, ptr %153, align 4
  %155 = or disjoint i64 %105, 7
  %156 = getelementptr inbounds nuw float, ptr %101, i64 %155
  %157 = load float, ptr %156, align 4
  %158 = fadd float %154, %157
  %159 = getelementptr inbounds nuw float, ptr %102, i64 %155
  store float %158, ptr %159, align 4
  %160 = getelementptr inbounds nuw i8, ptr %104, i64 32
  %161 = load float, ptr %160, align 32
  %162 = or disjoint i64 %105, 8
  %163 = getelementptr inbounds nuw float, ptr %101, i64 %162
  %164 = load float, ptr %163, align 4
  %165 = fadd float %161, %164
  %166 = getelementptr inbounds nuw float, ptr %102, i64 %162
  store float %165, ptr %166, align 4
  %167 = getelementptr inbounds nuw i8, ptr %104, i64 36
  %168 = load float, ptr %167, align 4
  %169 = or disjoint i64 %105, 9
  %170 = getelementptr inbounds nuw float, ptr %101, i64 %169
  %171 = load float, ptr %170, align 4
  %172 = fadd float %168, %171
  %173 = getelementptr inbounds nuw float, ptr %102, i64 %169
  store float %172, ptr %173, align 4
  %174 = getelementptr inbounds nuw i8, ptr %104, i64 40
  %175 = load float, ptr %174, align 8
  %176 = or disjoint i64 %105, 10
  %177 = getelementptr inbounds nuw float, ptr %101, i64 %176
  %178 = load float, ptr %177, align 4
  %179 = fadd float %175, %178
  %180 = getelementptr inbounds nuw float, ptr %102, i64 %176
  store float %179, ptr %180, align 4
  %181 = getelementptr inbounds nuw i8, ptr %104, i64 44
  %182 = load float, ptr %181, align 4
  %183 = or disjoint i64 %105, 11
  %184 = getelementptr inbounds nuw float, ptr %101, i64 %183
  %185 = load float, ptr %184, align 4
  %186 = fadd float %182, %185
  %187 = getelementptr inbounds nuw float, ptr %102, i64 %183
  store float %186, ptr %187, align 4
  %188 = getelementptr inbounds nuw i8, ptr %104, i64 48
  %189 = load float, ptr %188, align 16
  %190 = or disjoint i64 %105, 12
  %191 = getelementptr inbounds nuw float, ptr %101, i64 %190
  %192 = load float, ptr %191, align 4
  %193 = fadd float %189, %192
  %194 = getelementptr inbounds nuw float, ptr %102, i64 %190
  store float %193, ptr %194, align 4
  %195 = getelementptr inbounds nuw i8, ptr %104, i64 52
  %196 = load float, ptr %195, align 4
  %197 = or disjoint i64 %105, 13
  %198 = getelementptr inbounds nuw float, ptr %101, i64 %197
  %199 = load float, ptr %198, align 4
  %200 = fadd float %196, %199
  %201 = getelementptr inbounds nuw float, ptr %102, i64 %197
  store float %200, ptr %201, align 4
  %202 = getelementptr inbounds nuw i8, ptr %104, i64 56
  %203 = load float, ptr %202, align 8
  %204 = or disjoint i64 %105, 14
  %205 = getelementptr inbounds nuw float, ptr %101, i64 %204
  %206 = load float, ptr %205, align 4
  %207 = fadd float %203, %206
  %208 = getelementptr inbounds nuw float, ptr %102, i64 %204
  store float %207, ptr %208, align 4
  %209 = getelementptr inbounds nuw i8, ptr %104, i64 60
  %210 = load float, ptr %209, align 4
  %211 = or disjoint i64 %105, 15
  %212 = getelementptr inbounds nuw float, ptr %101, i64 %211
  %213 = load float, ptr %212, align 4
  %214 = fadd float %210, %213
  %215 = getelementptr inbounds nuw float, ptr %102, i64 %211
  store float %214, ptr %215, align 4
  %216 = getelementptr inbounds nuw i8, ptr %104, i64 64
  %217 = load float, ptr %216, align 64
  %218 = or disjoint i64 %105, 16
  %219 = getelementptr inbounds nuw float, ptr %101, i64 %218
  %220 = load float, ptr %219, align 4
  %221 = fadd float %217, %220
  %222 = getelementptr inbounds nuw float, ptr %102, i64 %218
  store float %221, ptr %222, align 4
  %223 = getelementptr inbounds nuw i8, ptr %104, i64 68
  %224 = load float, ptr %223, align 4
  %225 = or disjoint i64 %105, 17
  %226 = getelementptr inbounds nuw float, ptr %101, i64 %225
  %227 = load float, ptr %226, align 4
  %228 = fadd float %224, %227
  %229 = getelementptr inbounds nuw float, ptr %102, i64 %225
  store float %228, ptr %229, align 4
  %230 = getelementptr inbounds nuw i8, ptr %104, i64 72
  %231 = load float, ptr %230, align 8
  %232 = or disjoint i64 %105, 18
  %233 = getelementptr inbounds nuw float, ptr %101, i64 %232
  %234 = load float, ptr %233, align 4
  %235 = fadd float %231, %234
  %236 = getelementptr inbounds nuw float, ptr %102, i64 %232
  store float %235, ptr %236, align 4
  %237 = getelementptr inbounds nuw i8, ptr %104, i64 76
  %238 = load float, ptr %237, align 4
  %239 = or disjoint i64 %105, 19
  %240 = getelementptr inbounds nuw float, ptr %101, i64 %239
  %241 = load float, ptr %240, align 4
  %242 = fadd float %238, %241
  %243 = getelementptr inbounds nuw float, ptr %102, i64 %239
  store float %242, ptr %243, align 4
  %244 = getelementptr inbounds nuw i8, ptr %104, i64 80
  %245 = load float, ptr %244, align 16
  %246 = or disjoint i64 %105, 20
  %247 = getelementptr inbounds nuw float, ptr %101, i64 %246
  %248 = load float, ptr %247, align 4
  %249 = fadd float %245, %248
  %250 = getelementptr inbounds nuw float, ptr %102, i64 %246
  store float %249, ptr %250, align 4
  %251 = getelementptr inbounds nuw i8, ptr %104, i64 84
  %252 = load float, ptr %251, align 4
  %253 = or disjoint i64 %105, 21
  %254 = getelementptr inbounds nuw float, ptr %101, i64 %253
  %255 = load float, ptr %254, align 4
  %256 = fadd float %252, %255
  %257 = getelementptr inbounds nuw float, ptr %102, i64 %253
  store float %256, ptr %257, align 4
  %258 = getelementptr inbounds nuw i8, ptr %104, i64 88
  %259 = load float, ptr %258, align 8
  %260 = or disjoint i64 %105, 22
  %261 = getelementptr inbounds nuw float, ptr %101, i64 %260
  %262 = load float, ptr %261, align 4
  %263 = fadd float %259, %262
  %264 = getelementptr inbounds nuw float, ptr %102, i64 %260
  store float %263, ptr %264, align 4
  %265 = getelementptr inbounds nuw i8, ptr %104, i64 92
  %266 = load float, ptr %265, align 4
  %267 = or disjoint i64 %105, 23
  %268 = getelementptr inbounds nuw float, ptr %101, i64 %267
  %269 = load float, ptr %268, align 4
  %270 = fadd float %266, %269
  %271 = getelementptr inbounds nuw float, ptr %102, i64 %267
  store float %270, ptr %271, align 4
  %272 = getelementptr inbounds nuw i8, ptr %104, i64 96
  %273 = load float, ptr %272, align 32
  %274 = or disjoint i64 %105, 24
  %275 = getelementptr inbounds nuw float, ptr %101, i64 %274
  %276 = load float, ptr %275, align 4
  %277 = fadd float %273, %276
  %278 = getelementptr inbounds nuw float, ptr %102, i64 %274
  store float %277, ptr %278, align 4
  %279 = getelementptr inbounds nuw i8, ptr %104, i64 100
  %280 = load float, ptr %279, align 4
  %281 = or disjoint i64 %105, 25
  %282 = getelementptr inbounds nuw float, ptr %101, i64 %281
  %283 = load float, ptr %282, align 4
  %284 = fadd float %280, %283
  %285 = getelementptr inbounds nuw float, ptr %102, i64 %281
  store float %284, ptr %285, align 4
  %286 = getelementptr inbounds nuw i8, ptr %104, i64 104
  %287 = load float, ptr %286, align 8
  %288 = or disjoint i64 %105, 26
  %289 = getelementptr inbounds nuw float, ptr %101, i64 %288
  %290 = load float, ptr %289, align 4
  %291 = fadd float %287, %290
  %292 = getelementptr inbounds nuw float, ptr %102, i64 %288
  store float %291, ptr %292, align 4
  %293 = getelementptr inbounds nuw i8, ptr %104, i64 108
  %294 = load float, ptr %293, align 4
  %295 = or disjoint i64 %105, 27
  %296 = getelementptr inbounds nuw float, ptr %101, i64 %295
  %297 = load float, ptr %296, align 4
  %298 = fadd float %294, %297
  %299 = getelementptr inbounds nuw float, ptr %102, i64 %295
  store float %298, ptr %299, align 4
  %300 = getelementptr inbounds nuw i8, ptr %104, i64 112
  %301 = load float, ptr %300, align 16
  %302 = or disjoint i64 %105, 28
  %303 = getelementptr inbounds nuw float, ptr %101, i64 %302
  %304 = load float, ptr %303, align 4
  %305 = fadd float %301, %304
  %306 = getelementptr inbounds nuw float, ptr %102, i64 %302
  store float %305, ptr %306, align 4
  %307 = getelementptr inbounds nuw i8, ptr %104, i64 116
  %308 = load float, ptr %307, align 4
  %309 = or disjoint i64 %105, 29
  %310 = getelementptr inbounds nuw float, ptr %101, i64 %309
  %311 = load float, ptr %310, align 4
  %312 = fadd float %308, %311
  %313 = getelementptr inbounds nuw float, ptr %102, i64 %309
  store float %312, ptr %313, align 4
  %314 = getelementptr inbounds nuw i8, ptr %104, i64 120
  %315 = load float, ptr %314, align 8
  %316 = or disjoint i64 %105, 30
  %317 = getelementptr inbounds nuw float, ptr %101, i64 %316
  %318 = load float, ptr %317, align 4
  %319 = fadd float %315, %318
  %320 = getelementptr inbounds nuw float, ptr %102, i64 %316
  store float %319, ptr %320, align 4
  %321 = getelementptr inbounds nuw i8, ptr %104, i64 124
  %322 = load float, ptr %321, align 4
  %323 = or disjoint i64 %105, 31
  %324 = getelementptr inbounds nuw float, ptr %101, i64 %323
  %325 = load float, ptr %324, align 4
  %326 = fadd float %322, %325
  %327 = getelementptr inbounds nuw float, ptr %102, i64 %323
  store float %326, ptr %327, align 4
  %328 = add nuw nsw i64 %103, 1
  %329 = icmp samesign ult i64 %103, 31
  br i1 %329, label %.preheader, label %330

330:                                              ; preds = %.preheader
  tail call void @free(ptr %26)
  %331 = add nuw nsw i64 %25, 1
  %332 = icmp samesign ult i64 %25, 191
  br i1 %332, label %24, label %333

333:                                              ; preds = %330
  %334 = add nuw nsw i64 %22, 1
  %335 = icmp samesign ult i64 %22, 127
  br i1 %335, label %.preheader8, label %336

336:                                              ; preds = %333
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
