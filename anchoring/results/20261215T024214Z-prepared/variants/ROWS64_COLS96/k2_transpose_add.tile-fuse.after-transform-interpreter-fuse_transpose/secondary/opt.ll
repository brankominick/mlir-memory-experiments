; ModuleID = 'variants/ROWS64_COLS96/k2_transpose_add.tile-fuse.after-transform-interpreter-fuse_transpose/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #0

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @transpose_elementwise(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr writeonly captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #2 {
  %22 = tail call dereferenceable_or_null(24640) ptr @malloc(i64 24640)
  %23 = ptrtoint ptr %22 to i64
  %24 = add i64 %23, 63
  %25 = and i64 %24, -64
  %26 = inttoptr i64 %25 to ptr
  br label %.preheader13

.preheader13:                                     ; preds = %21, %35
  %27 = phi i64 [ 0, %21 ], [ %36, %35 ]
  %invariant.gep = getelementptr float, ptr %1, i64 %27
  %.idx9 = mul nuw nsw i64 %27, 384
  %28 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx9
  br label %29

29:                                               ; preds = %.preheader13, %29
  %30 = phi i64 [ 0, %.preheader13 ], [ %33, %29 ]
  %.idx8 = shl nuw nsw i64 %30, 8
  %gep = getelementptr i8, ptr %invariant.gep, i64 %.idx8
  %31 = load float, ptr %gep, align 4
  %32 = getelementptr inbounds nuw float, ptr %28, i64 %30
  store float %31, ptr %32, align 4
  %33 = add nuw nsw i64 %30, 1
  %34 = icmp samesign ult i64 %30, 95
  br i1 %34, label %29, label %35

35:                                               ; preds = %29
  %36 = add nuw nsw i64 %27, 1
  %37 = icmp samesign ult i64 %27, 63
  br i1 %37, label %.preheader13, label %.preheader11

.preheader11:                                     ; preds = %35, %350
  %38 = phi i1 [ false, %350 ], [ true, %35 ]
  %39 = phi i64 [ 1, %350 ], [ 0, %35 ]
  %.idx5 = shl nuw nsw i64 %39, 7
  %invariant.gep16 = getelementptr i8, ptr %1, i64 %.idx5
  %40 = mul nuw nsw i64 %39, 3072
  br label %41

41:                                               ; preds = %.preheader11, %347
  %42 = phi i64 [ 0, %.preheader11 ], [ %348, %347 ]
  %43 = tail call dereferenceable_or_null(4160) ptr @malloc(i64 4160)
  %44 = ptrtoint ptr %43 to i64
  %45 = add i64 %44, 63
  %46 = and i64 %45, -64
  %47 = inttoptr i64 %46 to ptr
  %.idx4 = shl nuw nsw i64 %42, 13
  %gep17 = getelementptr i8, ptr %invariant.gep16, i64 %.idx4
  br label %.preheader10

.preheader10:                                     ; preds = %41, %.preheader10
  %48 = phi i64 [ 0, %41 ], [ %113, %.preheader10 ]
  %invariant.gep14 = getelementptr float, ptr %gep17, i64 %48
  %.idx7 = shl nuw nsw i64 %48, 7
  %49 = getelementptr inbounds nuw i8, ptr %47, i64 %.idx7
  %50 = load float, ptr %invariant.gep14, align 4
  store float %50, ptr %49, align 64
  %gep15.1 = getelementptr i8, ptr %invariant.gep14, i64 256
  %51 = load float, ptr %gep15.1, align 4
  %52 = getelementptr inbounds nuw i8, ptr %49, i64 4
  store float %51, ptr %52, align 4
  %gep15.2 = getelementptr i8, ptr %invariant.gep14, i64 512
  %53 = load float, ptr %gep15.2, align 4
  %54 = getelementptr inbounds nuw i8, ptr %49, i64 8
  store float %53, ptr %54, align 8
  %gep15.3 = getelementptr i8, ptr %invariant.gep14, i64 768
  %55 = load float, ptr %gep15.3, align 4
  %56 = getelementptr inbounds nuw i8, ptr %49, i64 12
  store float %55, ptr %56, align 4
  %gep15.4 = getelementptr i8, ptr %invariant.gep14, i64 1024
  %57 = load float, ptr %gep15.4, align 4
  %58 = getelementptr inbounds nuw i8, ptr %49, i64 16
  store float %57, ptr %58, align 16
  %gep15.5 = getelementptr i8, ptr %invariant.gep14, i64 1280
  %59 = load float, ptr %gep15.5, align 4
  %60 = getelementptr inbounds nuw i8, ptr %49, i64 20
  store float %59, ptr %60, align 4
  %gep15.6 = getelementptr i8, ptr %invariant.gep14, i64 1536
  %61 = load float, ptr %gep15.6, align 4
  %62 = getelementptr inbounds nuw i8, ptr %49, i64 24
  store float %61, ptr %62, align 8
  %gep15.7 = getelementptr i8, ptr %invariant.gep14, i64 1792
  %63 = load float, ptr %gep15.7, align 4
  %64 = getelementptr inbounds nuw i8, ptr %49, i64 28
  store float %63, ptr %64, align 4
  %gep15.8 = getelementptr i8, ptr %invariant.gep14, i64 2048
  %65 = load float, ptr %gep15.8, align 4
  %66 = getelementptr inbounds nuw i8, ptr %49, i64 32
  store float %65, ptr %66, align 32
  %gep15.9 = getelementptr i8, ptr %invariant.gep14, i64 2304
  %67 = load float, ptr %gep15.9, align 4
  %68 = getelementptr inbounds nuw i8, ptr %49, i64 36
  store float %67, ptr %68, align 4
  %gep15.10 = getelementptr i8, ptr %invariant.gep14, i64 2560
  %69 = load float, ptr %gep15.10, align 4
  %70 = getelementptr inbounds nuw i8, ptr %49, i64 40
  store float %69, ptr %70, align 8
  %gep15.11 = getelementptr i8, ptr %invariant.gep14, i64 2816
  %71 = load float, ptr %gep15.11, align 4
  %72 = getelementptr inbounds nuw i8, ptr %49, i64 44
  store float %71, ptr %72, align 4
  %gep15.12 = getelementptr i8, ptr %invariant.gep14, i64 3072
  %73 = load float, ptr %gep15.12, align 4
  %74 = getelementptr inbounds nuw i8, ptr %49, i64 48
  store float %73, ptr %74, align 16
  %gep15.13 = getelementptr i8, ptr %invariant.gep14, i64 3328
  %75 = load float, ptr %gep15.13, align 4
  %76 = getelementptr inbounds nuw i8, ptr %49, i64 52
  store float %75, ptr %76, align 4
  %gep15.14 = getelementptr i8, ptr %invariant.gep14, i64 3584
  %77 = load float, ptr %gep15.14, align 4
  %78 = getelementptr inbounds nuw i8, ptr %49, i64 56
  store float %77, ptr %78, align 8
  %gep15.15 = getelementptr i8, ptr %invariant.gep14, i64 3840
  %79 = load float, ptr %gep15.15, align 4
  %80 = getelementptr inbounds nuw i8, ptr %49, i64 60
  store float %79, ptr %80, align 4
  %gep15.16 = getelementptr i8, ptr %invariant.gep14, i64 4096
  %81 = load float, ptr %gep15.16, align 4
  %82 = getelementptr inbounds nuw i8, ptr %49, i64 64
  store float %81, ptr %82, align 64
  %gep15.17 = getelementptr i8, ptr %invariant.gep14, i64 4352
  %83 = load float, ptr %gep15.17, align 4
  %84 = getelementptr inbounds nuw i8, ptr %49, i64 68
  store float %83, ptr %84, align 4
  %gep15.18 = getelementptr i8, ptr %invariant.gep14, i64 4608
  %85 = load float, ptr %gep15.18, align 4
  %86 = getelementptr inbounds nuw i8, ptr %49, i64 72
  store float %85, ptr %86, align 8
  %gep15.19 = getelementptr i8, ptr %invariant.gep14, i64 4864
  %87 = load float, ptr %gep15.19, align 4
  %88 = getelementptr inbounds nuw i8, ptr %49, i64 76
  store float %87, ptr %88, align 4
  %gep15.20 = getelementptr i8, ptr %invariant.gep14, i64 5120
  %89 = load float, ptr %gep15.20, align 4
  %90 = getelementptr inbounds nuw i8, ptr %49, i64 80
  store float %89, ptr %90, align 16
  %gep15.21 = getelementptr i8, ptr %invariant.gep14, i64 5376
  %91 = load float, ptr %gep15.21, align 4
  %92 = getelementptr inbounds nuw i8, ptr %49, i64 84
  store float %91, ptr %92, align 4
  %gep15.22 = getelementptr i8, ptr %invariant.gep14, i64 5632
  %93 = load float, ptr %gep15.22, align 4
  %94 = getelementptr inbounds nuw i8, ptr %49, i64 88
  store float %93, ptr %94, align 8
  %gep15.23 = getelementptr i8, ptr %invariant.gep14, i64 5888
  %95 = load float, ptr %gep15.23, align 4
  %96 = getelementptr inbounds nuw i8, ptr %49, i64 92
  store float %95, ptr %96, align 4
  %gep15.24 = getelementptr i8, ptr %invariant.gep14, i64 6144
  %97 = load float, ptr %gep15.24, align 4
  %98 = getelementptr inbounds nuw i8, ptr %49, i64 96
  store float %97, ptr %98, align 32
  %gep15.25 = getelementptr i8, ptr %invariant.gep14, i64 6400
  %99 = load float, ptr %gep15.25, align 4
  %100 = getelementptr inbounds nuw i8, ptr %49, i64 100
  store float %99, ptr %100, align 4
  %gep15.26 = getelementptr i8, ptr %invariant.gep14, i64 6656
  %101 = load float, ptr %gep15.26, align 4
  %102 = getelementptr inbounds nuw i8, ptr %49, i64 104
  store float %101, ptr %102, align 8
  %gep15.27 = getelementptr i8, ptr %invariant.gep14, i64 6912
  %103 = load float, ptr %gep15.27, align 4
  %104 = getelementptr inbounds nuw i8, ptr %49, i64 108
  store float %103, ptr %104, align 4
  %gep15.28 = getelementptr i8, ptr %invariant.gep14, i64 7168
  %105 = load float, ptr %gep15.28, align 4
  %106 = getelementptr inbounds nuw i8, ptr %49, i64 112
  store float %105, ptr %106, align 16
  %gep15.29 = getelementptr i8, ptr %invariant.gep14, i64 7424
  %107 = load float, ptr %gep15.29, align 4
  %108 = getelementptr inbounds nuw i8, ptr %49, i64 116
  store float %107, ptr %108, align 4
  %gep15.30 = getelementptr i8, ptr %invariant.gep14, i64 7680
  %109 = load float, ptr %gep15.30, align 4
  %110 = getelementptr inbounds nuw i8, ptr %49, i64 120
  store float %109, ptr %110, align 8
  %gep15.31 = getelementptr i8, ptr %invariant.gep14, i64 7936
  %111 = load float, ptr %gep15.31, align 4
  %112 = getelementptr inbounds nuw i8, ptr %49, i64 124
  store float %111, ptr %112, align 4
  %113 = add nuw nsw i64 %48, 1
  %114 = icmp samesign ult i64 %48, 31
  br i1 %114, label %.preheader10, label %115

115:                                              ; preds = %.preheader10
  %116 = shl nuw nsw i64 %42, 5
  %117 = add nuw nsw i64 %116, %40
  %118 = getelementptr float, ptr %8, i64 %117
  %119 = getelementptr float, ptr %15, i64 %117
  br label %.preheader

.preheader:                                       ; preds = %115, %.preheader
  %120 = phi i64 [ 0, %115 ], [ %345, %.preheader ]
  %.idx = shl nuw nsw i64 %120, 7
  %121 = getelementptr inbounds nuw i8, ptr %47, i64 %.idx
  %122 = mul nuw nsw i64 %120, 96
  %123 = load float, ptr %121, align 64
  %124 = getelementptr inbounds nuw float, ptr %118, i64 %122
  %125 = load float, ptr %124, align 4
  %126 = fadd float %123, %125
  %127 = getelementptr inbounds nuw float, ptr %119, i64 %122
  store float %126, ptr %127, align 4
  %128 = getelementptr inbounds nuw i8, ptr %121, i64 4
  %129 = load float, ptr %128, align 4
  %130 = or disjoint i64 %122, 1
  %131 = getelementptr inbounds nuw float, ptr %118, i64 %130
  %132 = load float, ptr %131, align 4
  %133 = fadd float %129, %132
  %134 = getelementptr inbounds nuw float, ptr %119, i64 %130
  store float %133, ptr %134, align 4
  %135 = getelementptr inbounds nuw i8, ptr %121, i64 8
  %136 = load float, ptr %135, align 8
  %137 = or disjoint i64 %122, 2
  %138 = getelementptr inbounds nuw float, ptr %118, i64 %137
  %139 = load float, ptr %138, align 4
  %140 = fadd float %136, %139
  %141 = getelementptr inbounds nuw float, ptr %119, i64 %137
  store float %140, ptr %141, align 4
  %142 = getelementptr inbounds nuw i8, ptr %121, i64 12
  %143 = load float, ptr %142, align 4
  %144 = or disjoint i64 %122, 3
  %145 = getelementptr inbounds nuw float, ptr %118, i64 %144
  %146 = load float, ptr %145, align 4
  %147 = fadd float %143, %146
  %148 = getelementptr inbounds nuw float, ptr %119, i64 %144
  store float %147, ptr %148, align 4
  %149 = getelementptr inbounds nuw i8, ptr %121, i64 16
  %150 = load float, ptr %149, align 16
  %151 = or disjoint i64 %122, 4
  %152 = getelementptr inbounds nuw float, ptr %118, i64 %151
  %153 = load float, ptr %152, align 4
  %154 = fadd float %150, %153
  %155 = getelementptr inbounds nuw float, ptr %119, i64 %151
  store float %154, ptr %155, align 4
  %156 = getelementptr inbounds nuw i8, ptr %121, i64 20
  %157 = load float, ptr %156, align 4
  %158 = or disjoint i64 %122, 5
  %159 = getelementptr inbounds nuw float, ptr %118, i64 %158
  %160 = load float, ptr %159, align 4
  %161 = fadd float %157, %160
  %162 = getelementptr inbounds nuw float, ptr %119, i64 %158
  store float %161, ptr %162, align 4
  %163 = getelementptr inbounds nuw i8, ptr %121, i64 24
  %164 = load float, ptr %163, align 8
  %165 = or disjoint i64 %122, 6
  %166 = getelementptr inbounds nuw float, ptr %118, i64 %165
  %167 = load float, ptr %166, align 4
  %168 = fadd float %164, %167
  %169 = getelementptr inbounds nuw float, ptr %119, i64 %165
  store float %168, ptr %169, align 4
  %170 = getelementptr inbounds nuw i8, ptr %121, i64 28
  %171 = load float, ptr %170, align 4
  %172 = or disjoint i64 %122, 7
  %173 = getelementptr inbounds nuw float, ptr %118, i64 %172
  %174 = load float, ptr %173, align 4
  %175 = fadd float %171, %174
  %176 = getelementptr inbounds nuw float, ptr %119, i64 %172
  store float %175, ptr %176, align 4
  %177 = getelementptr inbounds nuw i8, ptr %121, i64 32
  %178 = load float, ptr %177, align 32
  %179 = or disjoint i64 %122, 8
  %180 = getelementptr inbounds nuw float, ptr %118, i64 %179
  %181 = load float, ptr %180, align 4
  %182 = fadd float %178, %181
  %183 = getelementptr inbounds nuw float, ptr %119, i64 %179
  store float %182, ptr %183, align 4
  %184 = getelementptr inbounds nuw i8, ptr %121, i64 36
  %185 = load float, ptr %184, align 4
  %186 = or disjoint i64 %122, 9
  %187 = getelementptr inbounds nuw float, ptr %118, i64 %186
  %188 = load float, ptr %187, align 4
  %189 = fadd float %185, %188
  %190 = getelementptr inbounds nuw float, ptr %119, i64 %186
  store float %189, ptr %190, align 4
  %191 = getelementptr inbounds nuw i8, ptr %121, i64 40
  %192 = load float, ptr %191, align 8
  %193 = or disjoint i64 %122, 10
  %194 = getelementptr inbounds nuw float, ptr %118, i64 %193
  %195 = load float, ptr %194, align 4
  %196 = fadd float %192, %195
  %197 = getelementptr inbounds nuw float, ptr %119, i64 %193
  store float %196, ptr %197, align 4
  %198 = getelementptr inbounds nuw i8, ptr %121, i64 44
  %199 = load float, ptr %198, align 4
  %200 = or disjoint i64 %122, 11
  %201 = getelementptr inbounds nuw float, ptr %118, i64 %200
  %202 = load float, ptr %201, align 4
  %203 = fadd float %199, %202
  %204 = getelementptr inbounds nuw float, ptr %119, i64 %200
  store float %203, ptr %204, align 4
  %205 = getelementptr inbounds nuw i8, ptr %121, i64 48
  %206 = load float, ptr %205, align 16
  %207 = or disjoint i64 %122, 12
  %208 = getelementptr inbounds nuw float, ptr %118, i64 %207
  %209 = load float, ptr %208, align 4
  %210 = fadd float %206, %209
  %211 = getelementptr inbounds nuw float, ptr %119, i64 %207
  store float %210, ptr %211, align 4
  %212 = getelementptr inbounds nuw i8, ptr %121, i64 52
  %213 = load float, ptr %212, align 4
  %214 = or disjoint i64 %122, 13
  %215 = getelementptr inbounds nuw float, ptr %118, i64 %214
  %216 = load float, ptr %215, align 4
  %217 = fadd float %213, %216
  %218 = getelementptr inbounds nuw float, ptr %119, i64 %214
  store float %217, ptr %218, align 4
  %219 = getelementptr inbounds nuw i8, ptr %121, i64 56
  %220 = load float, ptr %219, align 8
  %221 = or disjoint i64 %122, 14
  %222 = getelementptr inbounds nuw float, ptr %118, i64 %221
  %223 = load float, ptr %222, align 4
  %224 = fadd float %220, %223
  %225 = getelementptr inbounds nuw float, ptr %119, i64 %221
  store float %224, ptr %225, align 4
  %226 = getelementptr inbounds nuw i8, ptr %121, i64 60
  %227 = load float, ptr %226, align 4
  %228 = or disjoint i64 %122, 15
  %229 = getelementptr inbounds nuw float, ptr %118, i64 %228
  %230 = load float, ptr %229, align 4
  %231 = fadd float %227, %230
  %232 = getelementptr inbounds nuw float, ptr %119, i64 %228
  store float %231, ptr %232, align 4
  %233 = getelementptr inbounds nuw i8, ptr %121, i64 64
  %234 = load float, ptr %233, align 64
  %235 = or disjoint i64 %122, 16
  %236 = getelementptr inbounds nuw float, ptr %118, i64 %235
  %237 = load float, ptr %236, align 4
  %238 = fadd float %234, %237
  %239 = getelementptr inbounds nuw float, ptr %119, i64 %235
  store float %238, ptr %239, align 4
  %240 = getelementptr inbounds nuw i8, ptr %121, i64 68
  %241 = load float, ptr %240, align 4
  %242 = or disjoint i64 %122, 17
  %243 = getelementptr inbounds nuw float, ptr %118, i64 %242
  %244 = load float, ptr %243, align 4
  %245 = fadd float %241, %244
  %246 = getelementptr inbounds nuw float, ptr %119, i64 %242
  store float %245, ptr %246, align 4
  %247 = getelementptr inbounds nuw i8, ptr %121, i64 72
  %248 = load float, ptr %247, align 8
  %249 = or disjoint i64 %122, 18
  %250 = getelementptr inbounds nuw float, ptr %118, i64 %249
  %251 = load float, ptr %250, align 4
  %252 = fadd float %248, %251
  %253 = getelementptr inbounds nuw float, ptr %119, i64 %249
  store float %252, ptr %253, align 4
  %254 = getelementptr inbounds nuw i8, ptr %121, i64 76
  %255 = load float, ptr %254, align 4
  %256 = or disjoint i64 %122, 19
  %257 = getelementptr inbounds nuw float, ptr %118, i64 %256
  %258 = load float, ptr %257, align 4
  %259 = fadd float %255, %258
  %260 = getelementptr inbounds nuw float, ptr %119, i64 %256
  store float %259, ptr %260, align 4
  %261 = getelementptr inbounds nuw i8, ptr %121, i64 80
  %262 = load float, ptr %261, align 16
  %263 = or disjoint i64 %122, 20
  %264 = getelementptr inbounds nuw float, ptr %118, i64 %263
  %265 = load float, ptr %264, align 4
  %266 = fadd float %262, %265
  %267 = getelementptr inbounds nuw float, ptr %119, i64 %263
  store float %266, ptr %267, align 4
  %268 = getelementptr inbounds nuw i8, ptr %121, i64 84
  %269 = load float, ptr %268, align 4
  %270 = or disjoint i64 %122, 21
  %271 = getelementptr inbounds nuw float, ptr %118, i64 %270
  %272 = load float, ptr %271, align 4
  %273 = fadd float %269, %272
  %274 = getelementptr inbounds nuw float, ptr %119, i64 %270
  store float %273, ptr %274, align 4
  %275 = getelementptr inbounds nuw i8, ptr %121, i64 88
  %276 = load float, ptr %275, align 8
  %277 = or disjoint i64 %122, 22
  %278 = getelementptr inbounds nuw float, ptr %118, i64 %277
  %279 = load float, ptr %278, align 4
  %280 = fadd float %276, %279
  %281 = getelementptr inbounds nuw float, ptr %119, i64 %277
  store float %280, ptr %281, align 4
  %282 = getelementptr inbounds nuw i8, ptr %121, i64 92
  %283 = load float, ptr %282, align 4
  %284 = or disjoint i64 %122, 23
  %285 = getelementptr inbounds nuw float, ptr %118, i64 %284
  %286 = load float, ptr %285, align 4
  %287 = fadd float %283, %286
  %288 = getelementptr inbounds nuw float, ptr %119, i64 %284
  store float %287, ptr %288, align 4
  %289 = getelementptr inbounds nuw i8, ptr %121, i64 96
  %290 = load float, ptr %289, align 32
  %291 = or disjoint i64 %122, 24
  %292 = getelementptr inbounds nuw float, ptr %118, i64 %291
  %293 = load float, ptr %292, align 4
  %294 = fadd float %290, %293
  %295 = getelementptr inbounds nuw float, ptr %119, i64 %291
  store float %294, ptr %295, align 4
  %296 = getelementptr inbounds nuw i8, ptr %121, i64 100
  %297 = load float, ptr %296, align 4
  %298 = or disjoint i64 %122, 25
  %299 = getelementptr inbounds nuw float, ptr %118, i64 %298
  %300 = load float, ptr %299, align 4
  %301 = fadd float %297, %300
  %302 = getelementptr inbounds nuw float, ptr %119, i64 %298
  store float %301, ptr %302, align 4
  %303 = getelementptr inbounds nuw i8, ptr %121, i64 104
  %304 = load float, ptr %303, align 8
  %305 = or disjoint i64 %122, 26
  %306 = getelementptr inbounds nuw float, ptr %118, i64 %305
  %307 = load float, ptr %306, align 4
  %308 = fadd float %304, %307
  %309 = getelementptr inbounds nuw float, ptr %119, i64 %305
  store float %308, ptr %309, align 4
  %310 = getelementptr inbounds nuw i8, ptr %121, i64 108
  %311 = load float, ptr %310, align 4
  %312 = or disjoint i64 %122, 27
  %313 = getelementptr inbounds nuw float, ptr %118, i64 %312
  %314 = load float, ptr %313, align 4
  %315 = fadd float %311, %314
  %316 = getelementptr inbounds nuw float, ptr %119, i64 %312
  store float %315, ptr %316, align 4
  %317 = getelementptr inbounds nuw i8, ptr %121, i64 112
  %318 = load float, ptr %317, align 16
  %319 = or disjoint i64 %122, 28
  %320 = getelementptr inbounds nuw float, ptr %118, i64 %319
  %321 = load float, ptr %320, align 4
  %322 = fadd float %318, %321
  %323 = getelementptr inbounds nuw float, ptr %119, i64 %319
  store float %322, ptr %323, align 4
  %324 = getelementptr inbounds nuw i8, ptr %121, i64 116
  %325 = load float, ptr %324, align 4
  %326 = or disjoint i64 %122, 29
  %327 = getelementptr inbounds nuw float, ptr %118, i64 %326
  %328 = load float, ptr %327, align 4
  %329 = fadd float %325, %328
  %330 = getelementptr inbounds nuw float, ptr %119, i64 %326
  store float %329, ptr %330, align 4
  %331 = getelementptr inbounds nuw i8, ptr %121, i64 120
  %332 = load float, ptr %331, align 8
  %333 = or disjoint i64 %122, 30
  %334 = getelementptr inbounds nuw float, ptr %118, i64 %333
  %335 = load float, ptr %334, align 4
  %336 = fadd float %332, %335
  %337 = getelementptr inbounds nuw float, ptr %119, i64 %333
  store float %336, ptr %337, align 4
  %338 = getelementptr inbounds nuw i8, ptr %121, i64 124
  %339 = load float, ptr %338, align 4
  %340 = or disjoint i64 %122, 31
  %341 = getelementptr inbounds nuw float, ptr %118, i64 %340
  %342 = load float, ptr %341, align 4
  %343 = fadd float %339, %342
  %344 = getelementptr inbounds nuw float, ptr %119, i64 %340
  store float %343, ptr %344, align 4
  %345 = add nuw nsw i64 %120, 1
  %346 = icmp samesign ult i64 %120, 31
  br i1 %346, label %.preheader, label %347

347:                                              ; preds = %.preheader
  tail call void @free(ptr %43)
  %348 = add nuw nsw i64 %42, 1
  %349 = icmp samesign ult i64 %42, 2
  br i1 %349, label %41, label %350

350:                                              ; preds = %347
  br i1 %38, label %.preheader11, label %351

351:                                              ; preds = %350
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
