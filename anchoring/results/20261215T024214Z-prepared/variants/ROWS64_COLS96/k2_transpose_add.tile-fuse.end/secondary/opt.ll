; ModuleID = 'variants/ROWS64_COLS96/k2_transpose_add.tile-fuse.end/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #0

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @transpose_elementwise(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr writeonly captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #2 {
  br label %.preheader8

.preheader8:                                      ; preds = %21, %334
  %22 = phi i1 [ true, %21 ], [ false, %334 ]
  %23 = phi i64 [ 0, %21 ], [ 1, %334 ]
  %.idx4 = shl nuw nsw i64 %23, 7
  %invariant.gep9 = getelementptr i8, ptr %1, i64 %.idx4
  %24 = mul nuw nsw i64 %23, 3072
  br label %25

25:                                               ; preds = %.preheader8, %331
  %26 = phi i64 [ 0, %.preheader8 ], [ %332, %331 ]
  %27 = tail call dereferenceable_or_null(4160) ptr @malloc(i64 4160)
  %28 = ptrtoint ptr %27 to i64
  %29 = add i64 %28, 63
  %30 = and i64 %29, -64
  %31 = inttoptr i64 %30 to ptr
  %.idx3 = shl nuw nsw i64 %26, 13
  %gep10 = getelementptr i8, ptr %invariant.gep9, i64 %.idx3
  br label %.preheader7

.preheader7:                                      ; preds = %25, %.preheader7
  %32 = phi i64 [ 0, %25 ], [ %97, %.preheader7 ]
  %invariant.gep = getelementptr float, ptr %gep10, i64 %32
  %.idx6 = shl nuw nsw i64 %32, 7
  %33 = getelementptr inbounds nuw i8, ptr %31, i64 %.idx6
  %34 = load float, ptr %invariant.gep, align 4
  store float %34, ptr %33, align 64
  %gep.1 = getelementptr i8, ptr %invariant.gep, i64 256
  %35 = load float, ptr %gep.1, align 4
  %36 = getelementptr inbounds nuw i8, ptr %33, i64 4
  store float %35, ptr %36, align 4
  %gep.2 = getelementptr i8, ptr %invariant.gep, i64 512
  %37 = load float, ptr %gep.2, align 4
  %38 = getelementptr inbounds nuw i8, ptr %33, i64 8
  store float %37, ptr %38, align 8
  %gep.3 = getelementptr i8, ptr %invariant.gep, i64 768
  %39 = load float, ptr %gep.3, align 4
  %40 = getelementptr inbounds nuw i8, ptr %33, i64 12
  store float %39, ptr %40, align 4
  %gep.4 = getelementptr i8, ptr %invariant.gep, i64 1024
  %41 = load float, ptr %gep.4, align 4
  %42 = getelementptr inbounds nuw i8, ptr %33, i64 16
  store float %41, ptr %42, align 16
  %gep.5 = getelementptr i8, ptr %invariant.gep, i64 1280
  %43 = load float, ptr %gep.5, align 4
  %44 = getelementptr inbounds nuw i8, ptr %33, i64 20
  store float %43, ptr %44, align 4
  %gep.6 = getelementptr i8, ptr %invariant.gep, i64 1536
  %45 = load float, ptr %gep.6, align 4
  %46 = getelementptr inbounds nuw i8, ptr %33, i64 24
  store float %45, ptr %46, align 8
  %gep.7 = getelementptr i8, ptr %invariant.gep, i64 1792
  %47 = load float, ptr %gep.7, align 4
  %48 = getelementptr inbounds nuw i8, ptr %33, i64 28
  store float %47, ptr %48, align 4
  %gep.8 = getelementptr i8, ptr %invariant.gep, i64 2048
  %49 = load float, ptr %gep.8, align 4
  %50 = getelementptr inbounds nuw i8, ptr %33, i64 32
  store float %49, ptr %50, align 32
  %gep.9 = getelementptr i8, ptr %invariant.gep, i64 2304
  %51 = load float, ptr %gep.9, align 4
  %52 = getelementptr inbounds nuw i8, ptr %33, i64 36
  store float %51, ptr %52, align 4
  %gep.10 = getelementptr i8, ptr %invariant.gep, i64 2560
  %53 = load float, ptr %gep.10, align 4
  %54 = getelementptr inbounds nuw i8, ptr %33, i64 40
  store float %53, ptr %54, align 8
  %gep.11 = getelementptr i8, ptr %invariant.gep, i64 2816
  %55 = load float, ptr %gep.11, align 4
  %56 = getelementptr inbounds nuw i8, ptr %33, i64 44
  store float %55, ptr %56, align 4
  %gep.12 = getelementptr i8, ptr %invariant.gep, i64 3072
  %57 = load float, ptr %gep.12, align 4
  %58 = getelementptr inbounds nuw i8, ptr %33, i64 48
  store float %57, ptr %58, align 16
  %gep.13 = getelementptr i8, ptr %invariant.gep, i64 3328
  %59 = load float, ptr %gep.13, align 4
  %60 = getelementptr inbounds nuw i8, ptr %33, i64 52
  store float %59, ptr %60, align 4
  %gep.14 = getelementptr i8, ptr %invariant.gep, i64 3584
  %61 = load float, ptr %gep.14, align 4
  %62 = getelementptr inbounds nuw i8, ptr %33, i64 56
  store float %61, ptr %62, align 8
  %gep.15 = getelementptr i8, ptr %invariant.gep, i64 3840
  %63 = load float, ptr %gep.15, align 4
  %64 = getelementptr inbounds nuw i8, ptr %33, i64 60
  store float %63, ptr %64, align 4
  %gep.16 = getelementptr i8, ptr %invariant.gep, i64 4096
  %65 = load float, ptr %gep.16, align 4
  %66 = getelementptr inbounds nuw i8, ptr %33, i64 64
  store float %65, ptr %66, align 64
  %gep.17 = getelementptr i8, ptr %invariant.gep, i64 4352
  %67 = load float, ptr %gep.17, align 4
  %68 = getelementptr inbounds nuw i8, ptr %33, i64 68
  store float %67, ptr %68, align 4
  %gep.18 = getelementptr i8, ptr %invariant.gep, i64 4608
  %69 = load float, ptr %gep.18, align 4
  %70 = getelementptr inbounds nuw i8, ptr %33, i64 72
  store float %69, ptr %70, align 8
  %gep.19 = getelementptr i8, ptr %invariant.gep, i64 4864
  %71 = load float, ptr %gep.19, align 4
  %72 = getelementptr inbounds nuw i8, ptr %33, i64 76
  store float %71, ptr %72, align 4
  %gep.20 = getelementptr i8, ptr %invariant.gep, i64 5120
  %73 = load float, ptr %gep.20, align 4
  %74 = getelementptr inbounds nuw i8, ptr %33, i64 80
  store float %73, ptr %74, align 16
  %gep.21 = getelementptr i8, ptr %invariant.gep, i64 5376
  %75 = load float, ptr %gep.21, align 4
  %76 = getelementptr inbounds nuw i8, ptr %33, i64 84
  store float %75, ptr %76, align 4
  %gep.22 = getelementptr i8, ptr %invariant.gep, i64 5632
  %77 = load float, ptr %gep.22, align 4
  %78 = getelementptr inbounds nuw i8, ptr %33, i64 88
  store float %77, ptr %78, align 8
  %gep.23 = getelementptr i8, ptr %invariant.gep, i64 5888
  %79 = load float, ptr %gep.23, align 4
  %80 = getelementptr inbounds nuw i8, ptr %33, i64 92
  store float %79, ptr %80, align 4
  %gep.24 = getelementptr i8, ptr %invariant.gep, i64 6144
  %81 = load float, ptr %gep.24, align 4
  %82 = getelementptr inbounds nuw i8, ptr %33, i64 96
  store float %81, ptr %82, align 32
  %gep.25 = getelementptr i8, ptr %invariant.gep, i64 6400
  %83 = load float, ptr %gep.25, align 4
  %84 = getelementptr inbounds nuw i8, ptr %33, i64 100
  store float %83, ptr %84, align 4
  %gep.26 = getelementptr i8, ptr %invariant.gep, i64 6656
  %85 = load float, ptr %gep.26, align 4
  %86 = getelementptr inbounds nuw i8, ptr %33, i64 104
  store float %85, ptr %86, align 8
  %gep.27 = getelementptr i8, ptr %invariant.gep, i64 6912
  %87 = load float, ptr %gep.27, align 4
  %88 = getelementptr inbounds nuw i8, ptr %33, i64 108
  store float %87, ptr %88, align 4
  %gep.28 = getelementptr i8, ptr %invariant.gep, i64 7168
  %89 = load float, ptr %gep.28, align 4
  %90 = getelementptr inbounds nuw i8, ptr %33, i64 112
  store float %89, ptr %90, align 16
  %gep.29 = getelementptr i8, ptr %invariant.gep, i64 7424
  %91 = load float, ptr %gep.29, align 4
  %92 = getelementptr inbounds nuw i8, ptr %33, i64 116
  store float %91, ptr %92, align 4
  %gep.30 = getelementptr i8, ptr %invariant.gep, i64 7680
  %93 = load float, ptr %gep.30, align 4
  %94 = getelementptr inbounds nuw i8, ptr %33, i64 120
  store float %93, ptr %94, align 8
  %gep.31 = getelementptr i8, ptr %invariant.gep, i64 7936
  %95 = load float, ptr %gep.31, align 4
  %96 = getelementptr inbounds nuw i8, ptr %33, i64 124
  store float %95, ptr %96, align 4
  %97 = add nuw nsw i64 %32, 1
  %98 = icmp samesign ult i64 %32, 31
  br i1 %98, label %.preheader7, label %99

99:                                               ; preds = %.preheader7
  %100 = shl nuw nsw i64 %26, 5
  %101 = add nuw nsw i64 %100, %24
  %102 = getelementptr float, ptr %8, i64 %101
  %103 = getelementptr float, ptr %15, i64 %101
  br label %.preheader

.preheader:                                       ; preds = %99, %.preheader
  %104 = phi i64 [ 0, %99 ], [ %329, %.preheader ]
  %.idx = shl nuw nsw i64 %104, 7
  %105 = getelementptr inbounds nuw i8, ptr %31, i64 %.idx
  %106 = mul nuw nsw i64 %104, 96
  %107 = load float, ptr %105, align 64
  %108 = getelementptr inbounds nuw float, ptr %102, i64 %106
  %109 = load float, ptr %108, align 4
  %110 = fadd float %107, %109
  %111 = getelementptr inbounds nuw float, ptr %103, i64 %106
  store float %110, ptr %111, align 4
  %112 = getelementptr inbounds nuw i8, ptr %105, i64 4
  %113 = load float, ptr %112, align 4
  %114 = or disjoint i64 %106, 1
  %115 = getelementptr inbounds nuw float, ptr %102, i64 %114
  %116 = load float, ptr %115, align 4
  %117 = fadd float %113, %116
  %118 = getelementptr inbounds nuw float, ptr %103, i64 %114
  store float %117, ptr %118, align 4
  %119 = getelementptr inbounds nuw i8, ptr %105, i64 8
  %120 = load float, ptr %119, align 8
  %121 = or disjoint i64 %106, 2
  %122 = getelementptr inbounds nuw float, ptr %102, i64 %121
  %123 = load float, ptr %122, align 4
  %124 = fadd float %120, %123
  %125 = getelementptr inbounds nuw float, ptr %103, i64 %121
  store float %124, ptr %125, align 4
  %126 = getelementptr inbounds nuw i8, ptr %105, i64 12
  %127 = load float, ptr %126, align 4
  %128 = or disjoint i64 %106, 3
  %129 = getelementptr inbounds nuw float, ptr %102, i64 %128
  %130 = load float, ptr %129, align 4
  %131 = fadd float %127, %130
  %132 = getelementptr inbounds nuw float, ptr %103, i64 %128
  store float %131, ptr %132, align 4
  %133 = getelementptr inbounds nuw i8, ptr %105, i64 16
  %134 = load float, ptr %133, align 16
  %135 = or disjoint i64 %106, 4
  %136 = getelementptr inbounds nuw float, ptr %102, i64 %135
  %137 = load float, ptr %136, align 4
  %138 = fadd float %134, %137
  %139 = getelementptr inbounds nuw float, ptr %103, i64 %135
  store float %138, ptr %139, align 4
  %140 = getelementptr inbounds nuw i8, ptr %105, i64 20
  %141 = load float, ptr %140, align 4
  %142 = or disjoint i64 %106, 5
  %143 = getelementptr inbounds nuw float, ptr %102, i64 %142
  %144 = load float, ptr %143, align 4
  %145 = fadd float %141, %144
  %146 = getelementptr inbounds nuw float, ptr %103, i64 %142
  store float %145, ptr %146, align 4
  %147 = getelementptr inbounds nuw i8, ptr %105, i64 24
  %148 = load float, ptr %147, align 8
  %149 = or disjoint i64 %106, 6
  %150 = getelementptr inbounds nuw float, ptr %102, i64 %149
  %151 = load float, ptr %150, align 4
  %152 = fadd float %148, %151
  %153 = getelementptr inbounds nuw float, ptr %103, i64 %149
  store float %152, ptr %153, align 4
  %154 = getelementptr inbounds nuw i8, ptr %105, i64 28
  %155 = load float, ptr %154, align 4
  %156 = or disjoint i64 %106, 7
  %157 = getelementptr inbounds nuw float, ptr %102, i64 %156
  %158 = load float, ptr %157, align 4
  %159 = fadd float %155, %158
  %160 = getelementptr inbounds nuw float, ptr %103, i64 %156
  store float %159, ptr %160, align 4
  %161 = getelementptr inbounds nuw i8, ptr %105, i64 32
  %162 = load float, ptr %161, align 32
  %163 = or disjoint i64 %106, 8
  %164 = getelementptr inbounds nuw float, ptr %102, i64 %163
  %165 = load float, ptr %164, align 4
  %166 = fadd float %162, %165
  %167 = getelementptr inbounds nuw float, ptr %103, i64 %163
  store float %166, ptr %167, align 4
  %168 = getelementptr inbounds nuw i8, ptr %105, i64 36
  %169 = load float, ptr %168, align 4
  %170 = or disjoint i64 %106, 9
  %171 = getelementptr inbounds nuw float, ptr %102, i64 %170
  %172 = load float, ptr %171, align 4
  %173 = fadd float %169, %172
  %174 = getelementptr inbounds nuw float, ptr %103, i64 %170
  store float %173, ptr %174, align 4
  %175 = getelementptr inbounds nuw i8, ptr %105, i64 40
  %176 = load float, ptr %175, align 8
  %177 = or disjoint i64 %106, 10
  %178 = getelementptr inbounds nuw float, ptr %102, i64 %177
  %179 = load float, ptr %178, align 4
  %180 = fadd float %176, %179
  %181 = getelementptr inbounds nuw float, ptr %103, i64 %177
  store float %180, ptr %181, align 4
  %182 = getelementptr inbounds nuw i8, ptr %105, i64 44
  %183 = load float, ptr %182, align 4
  %184 = or disjoint i64 %106, 11
  %185 = getelementptr inbounds nuw float, ptr %102, i64 %184
  %186 = load float, ptr %185, align 4
  %187 = fadd float %183, %186
  %188 = getelementptr inbounds nuw float, ptr %103, i64 %184
  store float %187, ptr %188, align 4
  %189 = getelementptr inbounds nuw i8, ptr %105, i64 48
  %190 = load float, ptr %189, align 16
  %191 = or disjoint i64 %106, 12
  %192 = getelementptr inbounds nuw float, ptr %102, i64 %191
  %193 = load float, ptr %192, align 4
  %194 = fadd float %190, %193
  %195 = getelementptr inbounds nuw float, ptr %103, i64 %191
  store float %194, ptr %195, align 4
  %196 = getelementptr inbounds nuw i8, ptr %105, i64 52
  %197 = load float, ptr %196, align 4
  %198 = or disjoint i64 %106, 13
  %199 = getelementptr inbounds nuw float, ptr %102, i64 %198
  %200 = load float, ptr %199, align 4
  %201 = fadd float %197, %200
  %202 = getelementptr inbounds nuw float, ptr %103, i64 %198
  store float %201, ptr %202, align 4
  %203 = getelementptr inbounds nuw i8, ptr %105, i64 56
  %204 = load float, ptr %203, align 8
  %205 = or disjoint i64 %106, 14
  %206 = getelementptr inbounds nuw float, ptr %102, i64 %205
  %207 = load float, ptr %206, align 4
  %208 = fadd float %204, %207
  %209 = getelementptr inbounds nuw float, ptr %103, i64 %205
  store float %208, ptr %209, align 4
  %210 = getelementptr inbounds nuw i8, ptr %105, i64 60
  %211 = load float, ptr %210, align 4
  %212 = or disjoint i64 %106, 15
  %213 = getelementptr inbounds nuw float, ptr %102, i64 %212
  %214 = load float, ptr %213, align 4
  %215 = fadd float %211, %214
  %216 = getelementptr inbounds nuw float, ptr %103, i64 %212
  store float %215, ptr %216, align 4
  %217 = getelementptr inbounds nuw i8, ptr %105, i64 64
  %218 = load float, ptr %217, align 64
  %219 = or disjoint i64 %106, 16
  %220 = getelementptr inbounds nuw float, ptr %102, i64 %219
  %221 = load float, ptr %220, align 4
  %222 = fadd float %218, %221
  %223 = getelementptr inbounds nuw float, ptr %103, i64 %219
  store float %222, ptr %223, align 4
  %224 = getelementptr inbounds nuw i8, ptr %105, i64 68
  %225 = load float, ptr %224, align 4
  %226 = or disjoint i64 %106, 17
  %227 = getelementptr inbounds nuw float, ptr %102, i64 %226
  %228 = load float, ptr %227, align 4
  %229 = fadd float %225, %228
  %230 = getelementptr inbounds nuw float, ptr %103, i64 %226
  store float %229, ptr %230, align 4
  %231 = getelementptr inbounds nuw i8, ptr %105, i64 72
  %232 = load float, ptr %231, align 8
  %233 = or disjoint i64 %106, 18
  %234 = getelementptr inbounds nuw float, ptr %102, i64 %233
  %235 = load float, ptr %234, align 4
  %236 = fadd float %232, %235
  %237 = getelementptr inbounds nuw float, ptr %103, i64 %233
  store float %236, ptr %237, align 4
  %238 = getelementptr inbounds nuw i8, ptr %105, i64 76
  %239 = load float, ptr %238, align 4
  %240 = or disjoint i64 %106, 19
  %241 = getelementptr inbounds nuw float, ptr %102, i64 %240
  %242 = load float, ptr %241, align 4
  %243 = fadd float %239, %242
  %244 = getelementptr inbounds nuw float, ptr %103, i64 %240
  store float %243, ptr %244, align 4
  %245 = getelementptr inbounds nuw i8, ptr %105, i64 80
  %246 = load float, ptr %245, align 16
  %247 = or disjoint i64 %106, 20
  %248 = getelementptr inbounds nuw float, ptr %102, i64 %247
  %249 = load float, ptr %248, align 4
  %250 = fadd float %246, %249
  %251 = getelementptr inbounds nuw float, ptr %103, i64 %247
  store float %250, ptr %251, align 4
  %252 = getelementptr inbounds nuw i8, ptr %105, i64 84
  %253 = load float, ptr %252, align 4
  %254 = or disjoint i64 %106, 21
  %255 = getelementptr inbounds nuw float, ptr %102, i64 %254
  %256 = load float, ptr %255, align 4
  %257 = fadd float %253, %256
  %258 = getelementptr inbounds nuw float, ptr %103, i64 %254
  store float %257, ptr %258, align 4
  %259 = getelementptr inbounds nuw i8, ptr %105, i64 88
  %260 = load float, ptr %259, align 8
  %261 = or disjoint i64 %106, 22
  %262 = getelementptr inbounds nuw float, ptr %102, i64 %261
  %263 = load float, ptr %262, align 4
  %264 = fadd float %260, %263
  %265 = getelementptr inbounds nuw float, ptr %103, i64 %261
  store float %264, ptr %265, align 4
  %266 = getelementptr inbounds nuw i8, ptr %105, i64 92
  %267 = load float, ptr %266, align 4
  %268 = or disjoint i64 %106, 23
  %269 = getelementptr inbounds nuw float, ptr %102, i64 %268
  %270 = load float, ptr %269, align 4
  %271 = fadd float %267, %270
  %272 = getelementptr inbounds nuw float, ptr %103, i64 %268
  store float %271, ptr %272, align 4
  %273 = getelementptr inbounds nuw i8, ptr %105, i64 96
  %274 = load float, ptr %273, align 32
  %275 = or disjoint i64 %106, 24
  %276 = getelementptr inbounds nuw float, ptr %102, i64 %275
  %277 = load float, ptr %276, align 4
  %278 = fadd float %274, %277
  %279 = getelementptr inbounds nuw float, ptr %103, i64 %275
  store float %278, ptr %279, align 4
  %280 = getelementptr inbounds nuw i8, ptr %105, i64 100
  %281 = load float, ptr %280, align 4
  %282 = or disjoint i64 %106, 25
  %283 = getelementptr inbounds nuw float, ptr %102, i64 %282
  %284 = load float, ptr %283, align 4
  %285 = fadd float %281, %284
  %286 = getelementptr inbounds nuw float, ptr %103, i64 %282
  store float %285, ptr %286, align 4
  %287 = getelementptr inbounds nuw i8, ptr %105, i64 104
  %288 = load float, ptr %287, align 8
  %289 = or disjoint i64 %106, 26
  %290 = getelementptr inbounds nuw float, ptr %102, i64 %289
  %291 = load float, ptr %290, align 4
  %292 = fadd float %288, %291
  %293 = getelementptr inbounds nuw float, ptr %103, i64 %289
  store float %292, ptr %293, align 4
  %294 = getelementptr inbounds nuw i8, ptr %105, i64 108
  %295 = load float, ptr %294, align 4
  %296 = or disjoint i64 %106, 27
  %297 = getelementptr inbounds nuw float, ptr %102, i64 %296
  %298 = load float, ptr %297, align 4
  %299 = fadd float %295, %298
  %300 = getelementptr inbounds nuw float, ptr %103, i64 %296
  store float %299, ptr %300, align 4
  %301 = getelementptr inbounds nuw i8, ptr %105, i64 112
  %302 = load float, ptr %301, align 16
  %303 = or disjoint i64 %106, 28
  %304 = getelementptr inbounds nuw float, ptr %102, i64 %303
  %305 = load float, ptr %304, align 4
  %306 = fadd float %302, %305
  %307 = getelementptr inbounds nuw float, ptr %103, i64 %303
  store float %306, ptr %307, align 4
  %308 = getelementptr inbounds nuw i8, ptr %105, i64 116
  %309 = load float, ptr %308, align 4
  %310 = or disjoint i64 %106, 29
  %311 = getelementptr inbounds nuw float, ptr %102, i64 %310
  %312 = load float, ptr %311, align 4
  %313 = fadd float %309, %312
  %314 = getelementptr inbounds nuw float, ptr %103, i64 %310
  store float %313, ptr %314, align 4
  %315 = getelementptr inbounds nuw i8, ptr %105, i64 120
  %316 = load float, ptr %315, align 8
  %317 = or disjoint i64 %106, 30
  %318 = getelementptr inbounds nuw float, ptr %102, i64 %317
  %319 = load float, ptr %318, align 4
  %320 = fadd float %316, %319
  %321 = getelementptr inbounds nuw float, ptr %103, i64 %317
  store float %320, ptr %321, align 4
  %322 = getelementptr inbounds nuw i8, ptr %105, i64 124
  %323 = load float, ptr %322, align 4
  %324 = or disjoint i64 %106, 31
  %325 = getelementptr inbounds nuw float, ptr %102, i64 %324
  %326 = load float, ptr %325, align 4
  %327 = fadd float %323, %326
  %328 = getelementptr inbounds nuw float, ptr %103, i64 %324
  store float %327, ptr %328, align 4
  %329 = add nuw nsw i64 %104, 1
  %330 = icmp samesign ult i64 %104, 31
  br i1 %330, label %.preheader, label %331

331:                                              ; preds = %.preheader
  tail call void @free(ptr %27)
  %332 = add nuw nsw i64 %26, 1
  %333 = icmp samesign ult i64 %26, 2
  br i1 %333, label %25, label %334

334:                                              ; preds = %331
  br i1 %22, label %.preheader8, label %335

335:                                              ; preds = %334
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
