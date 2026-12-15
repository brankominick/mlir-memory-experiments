; ModuleID = 'variants/ROWS4096_COLS6144/k2_transpose_add.fuse-tile.after-transform-interpreter-tile_add/kernel.ll'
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
  br label %.preheader6

.preheader6:                                      ; preds = %21, %35
  %27 = phi i64 [ 0, %21 ], [ %36, %35 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %27
  %.idx3 = mul nuw nsw i64 %27, 24576
  %28 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx3
  br label %29

29:                                               ; preds = %.preheader6, %29
  %30 = phi i64 [ 0, %.preheader6 ], [ %33, %29 ]
  %.idx = shl nuw nsw i64 %30, 14
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx
  %31 = load float, ptr %gep, align 4
  %32 = getelementptr inbounds nuw float, ptr %28, i64 %30
  store float %31, ptr %32, align 4
  %33 = add nuw nsw i64 %30, 1
  %34 = icmp samesign ult i64 %30, 6143
  br i1 %34, label %29, label %35

35:                                               ; preds = %29
  %36 = add nuw nsw i64 %27, 1
  %37 = icmp samesign ult i64 %27, 4095
  br i1 %37, label %.preheader6, label %.preheader4

.preheader4:                                      ; preds = %35, %277
  %38 = phi i64 [ %278, %277 ], [ 0, %35 ]
  %39 = mul nuw nsw i64 %38, 196608
  br label %40

40:                                               ; preds = %.preheader4, %274
  %41 = phi i64 [ 0, %.preheader4 ], [ %275, %274 ]
  %42 = shl nuw nsw i64 %41, 5
  %43 = add nuw nsw i64 %42, %39
  %44 = getelementptr float, ptr %26, i64 %43
  %45 = getelementptr float, ptr %8, i64 %43
  %46 = getelementptr float, ptr %15, i64 %43
  br label %.preheader

.preheader:                                       ; preds = %40, %.preheader
  %47 = phi i64 [ 0, %40 ], [ %272, %.preheader ]
  %48 = mul nuw nsw i64 %47, 6144
  %49 = getelementptr inbounds nuw float, ptr %44, i64 %48
  %50 = load float, ptr %49, align 64
  %51 = getelementptr inbounds nuw float, ptr %45, i64 %48
  %52 = load float, ptr %51, align 4
  %53 = fadd float %50, %52
  %54 = getelementptr inbounds nuw float, ptr %46, i64 %48
  store float %53, ptr %54, align 4
  %55 = or disjoint i64 %48, 1
  %56 = getelementptr inbounds nuw float, ptr %44, i64 %55
  %57 = load float, ptr %56, align 4
  %58 = getelementptr inbounds nuw float, ptr %45, i64 %55
  %59 = load float, ptr %58, align 4
  %60 = fadd float %57, %59
  %61 = getelementptr inbounds nuw float, ptr %46, i64 %55
  store float %60, ptr %61, align 4
  %62 = or disjoint i64 %48, 2
  %63 = getelementptr inbounds nuw float, ptr %44, i64 %62
  %64 = load float, ptr %63, align 8
  %65 = getelementptr inbounds nuw float, ptr %45, i64 %62
  %66 = load float, ptr %65, align 4
  %67 = fadd float %64, %66
  %68 = getelementptr inbounds nuw float, ptr %46, i64 %62
  store float %67, ptr %68, align 4
  %69 = or disjoint i64 %48, 3
  %70 = getelementptr inbounds nuw float, ptr %44, i64 %69
  %71 = load float, ptr %70, align 4
  %72 = getelementptr inbounds nuw float, ptr %45, i64 %69
  %73 = load float, ptr %72, align 4
  %74 = fadd float %71, %73
  %75 = getelementptr inbounds nuw float, ptr %46, i64 %69
  store float %74, ptr %75, align 4
  %76 = or disjoint i64 %48, 4
  %77 = getelementptr inbounds nuw float, ptr %44, i64 %76
  %78 = load float, ptr %77, align 16
  %79 = getelementptr inbounds nuw float, ptr %45, i64 %76
  %80 = load float, ptr %79, align 4
  %81 = fadd float %78, %80
  %82 = getelementptr inbounds nuw float, ptr %46, i64 %76
  store float %81, ptr %82, align 4
  %83 = or disjoint i64 %48, 5
  %84 = getelementptr inbounds nuw float, ptr %44, i64 %83
  %85 = load float, ptr %84, align 4
  %86 = getelementptr inbounds nuw float, ptr %45, i64 %83
  %87 = load float, ptr %86, align 4
  %88 = fadd float %85, %87
  %89 = getelementptr inbounds nuw float, ptr %46, i64 %83
  store float %88, ptr %89, align 4
  %90 = or disjoint i64 %48, 6
  %91 = getelementptr inbounds nuw float, ptr %44, i64 %90
  %92 = load float, ptr %91, align 8
  %93 = getelementptr inbounds nuw float, ptr %45, i64 %90
  %94 = load float, ptr %93, align 4
  %95 = fadd float %92, %94
  %96 = getelementptr inbounds nuw float, ptr %46, i64 %90
  store float %95, ptr %96, align 4
  %97 = or disjoint i64 %48, 7
  %98 = getelementptr inbounds nuw float, ptr %44, i64 %97
  %99 = load float, ptr %98, align 4
  %100 = getelementptr inbounds nuw float, ptr %45, i64 %97
  %101 = load float, ptr %100, align 4
  %102 = fadd float %99, %101
  %103 = getelementptr inbounds nuw float, ptr %46, i64 %97
  store float %102, ptr %103, align 4
  %104 = or disjoint i64 %48, 8
  %105 = getelementptr inbounds nuw float, ptr %44, i64 %104
  %106 = load float, ptr %105, align 32
  %107 = getelementptr inbounds nuw float, ptr %45, i64 %104
  %108 = load float, ptr %107, align 4
  %109 = fadd float %106, %108
  %110 = getelementptr inbounds nuw float, ptr %46, i64 %104
  store float %109, ptr %110, align 4
  %111 = or disjoint i64 %48, 9
  %112 = getelementptr inbounds nuw float, ptr %44, i64 %111
  %113 = load float, ptr %112, align 4
  %114 = getelementptr inbounds nuw float, ptr %45, i64 %111
  %115 = load float, ptr %114, align 4
  %116 = fadd float %113, %115
  %117 = getelementptr inbounds nuw float, ptr %46, i64 %111
  store float %116, ptr %117, align 4
  %118 = or disjoint i64 %48, 10
  %119 = getelementptr inbounds nuw float, ptr %44, i64 %118
  %120 = load float, ptr %119, align 8
  %121 = getelementptr inbounds nuw float, ptr %45, i64 %118
  %122 = load float, ptr %121, align 4
  %123 = fadd float %120, %122
  %124 = getelementptr inbounds nuw float, ptr %46, i64 %118
  store float %123, ptr %124, align 4
  %125 = or disjoint i64 %48, 11
  %126 = getelementptr inbounds nuw float, ptr %44, i64 %125
  %127 = load float, ptr %126, align 4
  %128 = getelementptr inbounds nuw float, ptr %45, i64 %125
  %129 = load float, ptr %128, align 4
  %130 = fadd float %127, %129
  %131 = getelementptr inbounds nuw float, ptr %46, i64 %125
  store float %130, ptr %131, align 4
  %132 = or disjoint i64 %48, 12
  %133 = getelementptr inbounds nuw float, ptr %44, i64 %132
  %134 = load float, ptr %133, align 16
  %135 = getelementptr inbounds nuw float, ptr %45, i64 %132
  %136 = load float, ptr %135, align 4
  %137 = fadd float %134, %136
  %138 = getelementptr inbounds nuw float, ptr %46, i64 %132
  store float %137, ptr %138, align 4
  %139 = or disjoint i64 %48, 13
  %140 = getelementptr inbounds nuw float, ptr %44, i64 %139
  %141 = load float, ptr %140, align 4
  %142 = getelementptr inbounds nuw float, ptr %45, i64 %139
  %143 = load float, ptr %142, align 4
  %144 = fadd float %141, %143
  %145 = getelementptr inbounds nuw float, ptr %46, i64 %139
  store float %144, ptr %145, align 4
  %146 = or disjoint i64 %48, 14
  %147 = getelementptr inbounds nuw float, ptr %44, i64 %146
  %148 = load float, ptr %147, align 8
  %149 = getelementptr inbounds nuw float, ptr %45, i64 %146
  %150 = load float, ptr %149, align 4
  %151 = fadd float %148, %150
  %152 = getelementptr inbounds nuw float, ptr %46, i64 %146
  store float %151, ptr %152, align 4
  %153 = or disjoint i64 %48, 15
  %154 = getelementptr inbounds nuw float, ptr %44, i64 %153
  %155 = load float, ptr %154, align 4
  %156 = getelementptr inbounds nuw float, ptr %45, i64 %153
  %157 = load float, ptr %156, align 4
  %158 = fadd float %155, %157
  %159 = getelementptr inbounds nuw float, ptr %46, i64 %153
  store float %158, ptr %159, align 4
  %160 = or disjoint i64 %48, 16
  %161 = getelementptr inbounds nuw float, ptr %44, i64 %160
  %162 = load float, ptr %161, align 64
  %163 = getelementptr inbounds nuw float, ptr %45, i64 %160
  %164 = load float, ptr %163, align 4
  %165 = fadd float %162, %164
  %166 = getelementptr inbounds nuw float, ptr %46, i64 %160
  store float %165, ptr %166, align 4
  %167 = or disjoint i64 %48, 17
  %168 = getelementptr inbounds nuw float, ptr %44, i64 %167
  %169 = load float, ptr %168, align 4
  %170 = getelementptr inbounds nuw float, ptr %45, i64 %167
  %171 = load float, ptr %170, align 4
  %172 = fadd float %169, %171
  %173 = getelementptr inbounds nuw float, ptr %46, i64 %167
  store float %172, ptr %173, align 4
  %174 = or disjoint i64 %48, 18
  %175 = getelementptr inbounds nuw float, ptr %44, i64 %174
  %176 = load float, ptr %175, align 8
  %177 = getelementptr inbounds nuw float, ptr %45, i64 %174
  %178 = load float, ptr %177, align 4
  %179 = fadd float %176, %178
  %180 = getelementptr inbounds nuw float, ptr %46, i64 %174
  store float %179, ptr %180, align 4
  %181 = or disjoint i64 %48, 19
  %182 = getelementptr inbounds nuw float, ptr %44, i64 %181
  %183 = load float, ptr %182, align 4
  %184 = getelementptr inbounds nuw float, ptr %45, i64 %181
  %185 = load float, ptr %184, align 4
  %186 = fadd float %183, %185
  %187 = getelementptr inbounds nuw float, ptr %46, i64 %181
  store float %186, ptr %187, align 4
  %188 = or disjoint i64 %48, 20
  %189 = getelementptr inbounds nuw float, ptr %44, i64 %188
  %190 = load float, ptr %189, align 16
  %191 = getelementptr inbounds nuw float, ptr %45, i64 %188
  %192 = load float, ptr %191, align 4
  %193 = fadd float %190, %192
  %194 = getelementptr inbounds nuw float, ptr %46, i64 %188
  store float %193, ptr %194, align 4
  %195 = or disjoint i64 %48, 21
  %196 = getelementptr inbounds nuw float, ptr %44, i64 %195
  %197 = load float, ptr %196, align 4
  %198 = getelementptr inbounds nuw float, ptr %45, i64 %195
  %199 = load float, ptr %198, align 4
  %200 = fadd float %197, %199
  %201 = getelementptr inbounds nuw float, ptr %46, i64 %195
  store float %200, ptr %201, align 4
  %202 = or disjoint i64 %48, 22
  %203 = getelementptr inbounds nuw float, ptr %44, i64 %202
  %204 = load float, ptr %203, align 8
  %205 = getelementptr inbounds nuw float, ptr %45, i64 %202
  %206 = load float, ptr %205, align 4
  %207 = fadd float %204, %206
  %208 = getelementptr inbounds nuw float, ptr %46, i64 %202
  store float %207, ptr %208, align 4
  %209 = or disjoint i64 %48, 23
  %210 = getelementptr inbounds nuw float, ptr %44, i64 %209
  %211 = load float, ptr %210, align 4
  %212 = getelementptr inbounds nuw float, ptr %45, i64 %209
  %213 = load float, ptr %212, align 4
  %214 = fadd float %211, %213
  %215 = getelementptr inbounds nuw float, ptr %46, i64 %209
  store float %214, ptr %215, align 4
  %216 = or disjoint i64 %48, 24
  %217 = getelementptr inbounds nuw float, ptr %44, i64 %216
  %218 = load float, ptr %217, align 32
  %219 = getelementptr inbounds nuw float, ptr %45, i64 %216
  %220 = load float, ptr %219, align 4
  %221 = fadd float %218, %220
  %222 = getelementptr inbounds nuw float, ptr %46, i64 %216
  store float %221, ptr %222, align 4
  %223 = or disjoint i64 %48, 25
  %224 = getelementptr inbounds nuw float, ptr %44, i64 %223
  %225 = load float, ptr %224, align 4
  %226 = getelementptr inbounds nuw float, ptr %45, i64 %223
  %227 = load float, ptr %226, align 4
  %228 = fadd float %225, %227
  %229 = getelementptr inbounds nuw float, ptr %46, i64 %223
  store float %228, ptr %229, align 4
  %230 = or disjoint i64 %48, 26
  %231 = getelementptr inbounds nuw float, ptr %44, i64 %230
  %232 = load float, ptr %231, align 8
  %233 = getelementptr inbounds nuw float, ptr %45, i64 %230
  %234 = load float, ptr %233, align 4
  %235 = fadd float %232, %234
  %236 = getelementptr inbounds nuw float, ptr %46, i64 %230
  store float %235, ptr %236, align 4
  %237 = or disjoint i64 %48, 27
  %238 = getelementptr inbounds nuw float, ptr %44, i64 %237
  %239 = load float, ptr %238, align 4
  %240 = getelementptr inbounds nuw float, ptr %45, i64 %237
  %241 = load float, ptr %240, align 4
  %242 = fadd float %239, %241
  %243 = getelementptr inbounds nuw float, ptr %46, i64 %237
  store float %242, ptr %243, align 4
  %244 = or disjoint i64 %48, 28
  %245 = getelementptr inbounds nuw float, ptr %44, i64 %244
  %246 = load float, ptr %245, align 16
  %247 = getelementptr inbounds nuw float, ptr %45, i64 %244
  %248 = load float, ptr %247, align 4
  %249 = fadd float %246, %248
  %250 = getelementptr inbounds nuw float, ptr %46, i64 %244
  store float %249, ptr %250, align 4
  %251 = or disjoint i64 %48, 29
  %252 = getelementptr inbounds nuw float, ptr %44, i64 %251
  %253 = load float, ptr %252, align 4
  %254 = getelementptr inbounds nuw float, ptr %45, i64 %251
  %255 = load float, ptr %254, align 4
  %256 = fadd float %253, %255
  %257 = getelementptr inbounds nuw float, ptr %46, i64 %251
  store float %256, ptr %257, align 4
  %258 = or disjoint i64 %48, 30
  %259 = getelementptr inbounds nuw float, ptr %44, i64 %258
  %260 = load float, ptr %259, align 8
  %261 = getelementptr inbounds nuw float, ptr %45, i64 %258
  %262 = load float, ptr %261, align 4
  %263 = fadd float %260, %262
  %264 = getelementptr inbounds nuw float, ptr %46, i64 %258
  store float %263, ptr %264, align 4
  %265 = or disjoint i64 %48, 31
  %266 = getelementptr inbounds nuw float, ptr %44, i64 %265
  %267 = load float, ptr %266, align 4
  %268 = getelementptr inbounds nuw float, ptr %45, i64 %265
  %269 = load float, ptr %268, align 4
  %270 = fadd float %267, %269
  %271 = getelementptr inbounds nuw float, ptr %46, i64 %265
  store float %270, ptr %271, align 4
  %272 = add nuw nsw i64 %47, 1
  %273 = icmp samesign ult i64 %47, 31
  br i1 %273, label %.preheader, label %274

274:                                              ; preds = %.preheader
  %275 = add nuw nsw i64 %41, 1
  %276 = icmp samesign ult i64 %41, 191
  br i1 %276, label %40, label %277

277:                                              ; preds = %274
  %278 = add nuw nsw i64 %38, 1
  %279 = icmp samesign ult i64 %38, 127
  br i1 %279, label %.preheader4, label %280

280:                                              ; preds = %277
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
