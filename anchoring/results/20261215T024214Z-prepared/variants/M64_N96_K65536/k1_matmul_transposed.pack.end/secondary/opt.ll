; ModuleID = 'variants/M64_N96_K65536/k1_matmul_transposed.pack.end/kernel.ll'
source_filename = "LLVMDialectModule"

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #0

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @matmul_transposed(ptr readnone captures(none) %0, ptr readonly captures(none) %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr readnone captures(none) %7, ptr readonly captures(none) %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr readnone captures(none) %14, ptr captures(none) %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) local_unnamed_addr #2 {
  %22 = tail call dereferenceable_or_null(16777280) ptr @malloc(i64 16777280)
  %23 = ptrtoint ptr %22 to i64
  %24 = add i64 %23, 63
  %25 = and i64 %24, -64
  %26 = inttoptr i64 %25 to ptr
  br label %.preheader52

.preheader52:                                     ; preds = %21, %101
  %27 = phi i64 [ 0, %21 ], [ %102, %101 ]
  %.idx30 = shl nuw nsw i64 %27, 6
  %invariant.gep55 = getelementptr inbounds nuw i8, ptr %1, i64 %.idx30
  %.idx31 = shl nuw nsw i64 %27, 22
  %28 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx31
  br label %.preheader51

.preheader51:                                     ; preds = %.preheader52, %98
  %29 = phi i64 [ 0, %.preheader52 ], [ %99, %98 ]
  %.idx28 = shl nuw nsw i64 %29, 13
  %gep = getelementptr inbounds nuw i8, ptr %invariant.gep55, i64 %.idx28
  %.idx32 = shl nuw nsw i64 %29, 11
  %30 = getelementptr inbounds nuw i8, ptr %28, i64 %.idx32
  br label %.preheader50

.preheader50:                                     ; preds = %.preheader51, %.preheader50
  %31 = phi i64 [ 0, %.preheader51 ], [ %96, %.preheader50 ]
  %invariant.gep53 = getelementptr float, ptr %gep, i64 %31
  %.idx33 = shl nuw nsw i64 %31, 7
  %32 = getelementptr inbounds nuw i8, ptr %30, i64 %.idx33
  %33 = load float, ptr %invariant.gep53, align 4
  store float %33, ptr %32, align 64
  %gep54.1 = getelementptr i8, ptr %invariant.gep53, i64 256
  %34 = load float, ptr %gep54.1, align 4
  %35 = getelementptr inbounds nuw i8, ptr %32, i64 4
  store float %34, ptr %35, align 4
  %gep54.2 = getelementptr i8, ptr %invariant.gep53, i64 512
  %36 = load float, ptr %gep54.2, align 4
  %37 = getelementptr inbounds nuw i8, ptr %32, i64 8
  store float %36, ptr %37, align 8
  %gep54.3 = getelementptr i8, ptr %invariant.gep53, i64 768
  %38 = load float, ptr %gep54.3, align 4
  %39 = getelementptr inbounds nuw i8, ptr %32, i64 12
  store float %38, ptr %39, align 4
  %gep54.4 = getelementptr i8, ptr %invariant.gep53, i64 1024
  %40 = load float, ptr %gep54.4, align 4
  %41 = getelementptr inbounds nuw i8, ptr %32, i64 16
  store float %40, ptr %41, align 16
  %gep54.5 = getelementptr i8, ptr %invariant.gep53, i64 1280
  %42 = load float, ptr %gep54.5, align 4
  %43 = getelementptr inbounds nuw i8, ptr %32, i64 20
  store float %42, ptr %43, align 4
  %gep54.6 = getelementptr i8, ptr %invariant.gep53, i64 1536
  %44 = load float, ptr %gep54.6, align 4
  %45 = getelementptr inbounds nuw i8, ptr %32, i64 24
  store float %44, ptr %45, align 8
  %gep54.7 = getelementptr i8, ptr %invariant.gep53, i64 1792
  %46 = load float, ptr %gep54.7, align 4
  %47 = getelementptr inbounds nuw i8, ptr %32, i64 28
  store float %46, ptr %47, align 4
  %gep54.8 = getelementptr i8, ptr %invariant.gep53, i64 2048
  %48 = load float, ptr %gep54.8, align 4
  %49 = getelementptr inbounds nuw i8, ptr %32, i64 32
  store float %48, ptr %49, align 32
  %gep54.9 = getelementptr i8, ptr %invariant.gep53, i64 2304
  %50 = load float, ptr %gep54.9, align 4
  %51 = getelementptr inbounds nuw i8, ptr %32, i64 36
  store float %50, ptr %51, align 4
  %gep54.10 = getelementptr i8, ptr %invariant.gep53, i64 2560
  %52 = load float, ptr %gep54.10, align 4
  %53 = getelementptr inbounds nuw i8, ptr %32, i64 40
  store float %52, ptr %53, align 8
  %gep54.11 = getelementptr i8, ptr %invariant.gep53, i64 2816
  %54 = load float, ptr %gep54.11, align 4
  %55 = getelementptr inbounds nuw i8, ptr %32, i64 44
  store float %54, ptr %55, align 4
  %gep54.12 = getelementptr i8, ptr %invariant.gep53, i64 3072
  %56 = load float, ptr %gep54.12, align 4
  %57 = getelementptr inbounds nuw i8, ptr %32, i64 48
  store float %56, ptr %57, align 16
  %gep54.13 = getelementptr i8, ptr %invariant.gep53, i64 3328
  %58 = load float, ptr %gep54.13, align 4
  %59 = getelementptr inbounds nuw i8, ptr %32, i64 52
  store float %58, ptr %59, align 4
  %gep54.14 = getelementptr i8, ptr %invariant.gep53, i64 3584
  %60 = load float, ptr %gep54.14, align 4
  %61 = getelementptr inbounds nuw i8, ptr %32, i64 56
  store float %60, ptr %61, align 8
  %gep54.15 = getelementptr i8, ptr %invariant.gep53, i64 3840
  %62 = load float, ptr %gep54.15, align 4
  %63 = getelementptr inbounds nuw i8, ptr %32, i64 60
  store float %62, ptr %63, align 4
  %gep54.16 = getelementptr i8, ptr %invariant.gep53, i64 4096
  %64 = load float, ptr %gep54.16, align 4
  %65 = getelementptr inbounds nuw i8, ptr %32, i64 64
  store float %64, ptr %65, align 64
  %gep54.17 = getelementptr i8, ptr %invariant.gep53, i64 4352
  %66 = load float, ptr %gep54.17, align 4
  %67 = getelementptr inbounds nuw i8, ptr %32, i64 68
  store float %66, ptr %67, align 4
  %gep54.18 = getelementptr i8, ptr %invariant.gep53, i64 4608
  %68 = load float, ptr %gep54.18, align 4
  %69 = getelementptr inbounds nuw i8, ptr %32, i64 72
  store float %68, ptr %69, align 8
  %gep54.19 = getelementptr i8, ptr %invariant.gep53, i64 4864
  %70 = load float, ptr %gep54.19, align 4
  %71 = getelementptr inbounds nuw i8, ptr %32, i64 76
  store float %70, ptr %71, align 4
  %gep54.20 = getelementptr i8, ptr %invariant.gep53, i64 5120
  %72 = load float, ptr %gep54.20, align 4
  %73 = getelementptr inbounds nuw i8, ptr %32, i64 80
  store float %72, ptr %73, align 16
  %gep54.21 = getelementptr i8, ptr %invariant.gep53, i64 5376
  %74 = load float, ptr %gep54.21, align 4
  %75 = getelementptr inbounds nuw i8, ptr %32, i64 84
  store float %74, ptr %75, align 4
  %gep54.22 = getelementptr i8, ptr %invariant.gep53, i64 5632
  %76 = load float, ptr %gep54.22, align 4
  %77 = getelementptr inbounds nuw i8, ptr %32, i64 88
  store float %76, ptr %77, align 8
  %gep54.23 = getelementptr i8, ptr %invariant.gep53, i64 5888
  %78 = load float, ptr %gep54.23, align 4
  %79 = getelementptr inbounds nuw i8, ptr %32, i64 92
  store float %78, ptr %79, align 4
  %gep54.24 = getelementptr i8, ptr %invariant.gep53, i64 6144
  %80 = load float, ptr %gep54.24, align 4
  %81 = getelementptr inbounds nuw i8, ptr %32, i64 96
  store float %80, ptr %81, align 32
  %gep54.25 = getelementptr i8, ptr %invariant.gep53, i64 6400
  %82 = load float, ptr %gep54.25, align 4
  %83 = getelementptr inbounds nuw i8, ptr %32, i64 100
  store float %82, ptr %83, align 4
  %gep54.26 = getelementptr i8, ptr %invariant.gep53, i64 6656
  %84 = load float, ptr %gep54.26, align 4
  %85 = getelementptr inbounds nuw i8, ptr %32, i64 104
  store float %84, ptr %85, align 8
  %gep54.27 = getelementptr i8, ptr %invariant.gep53, i64 6912
  %86 = load float, ptr %gep54.27, align 4
  %87 = getelementptr inbounds nuw i8, ptr %32, i64 108
  store float %86, ptr %87, align 4
  %gep54.28 = getelementptr i8, ptr %invariant.gep53, i64 7168
  %88 = load float, ptr %gep54.28, align 4
  %89 = getelementptr inbounds nuw i8, ptr %32, i64 112
  store float %88, ptr %89, align 16
  %gep54.29 = getelementptr i8, ptr %invariant.gep53, i64 7424
  %90 = load float, ptr %gep54.29, align 4
  %91 = getelementptr inbounds nuw i8, ptr %32, i64 116
  store float %90, ptr %91, align 4
  %gep54.30 = getelementptr i8, ptr %invariant.gep53, i64 7680
  %92 = load float, ptr %gep54.30, align 4
  %93 = getelementptr inbounds nuw i8, ptr %32, i64 120
  store float %92, ptr %93, align 8
  %gep54.31 = getelementptr i8, ptr %invariant.gep53, i64 7936
  %94 = load float, ptr %gep54.31, align 4
  %95 = getelementptr inbounds nuw i8, ptr %32, i64 124
  store float %94, ptr %95, align 4
  %96 = add nuw nsw i64 %31, 1
  %97 = icmp samesign ult i64 %31, 15
  br i1 %97, label %.preheader50, label %98

98:                                               ; preds = %.preheader50
  %99 = add nuw nsw i64 %29, 1
  %100 = icmp samesign ult i64 %29, 2047
  br i1 %100, label %.preheader51, label %101

101:                                              ; preds = %98
  %102 = add nuw nsw i64 %27, 1
  %103 = icmp samesign ult i64 %27, 3
  br i1 %103, label %.preheader52, label %104

104:                                              ; preds = %101
  %105 = tail call dereferenceable_or_null(25165888) ptr @malloc(i64 25165888)
  %106 = ptrtoint ptr %105 to i64
  %107 = add i64 %106, 63
  %108 = and i64 %107, -64
  %109 = inttoptr i64 %108 to ptr
  br label %.preheader49

.preheader49:                                     ; preds = %104, %184
  %110 = phi i64 [ 0, %104 ], [ %185, %184 ]
  %.idx24 = mul nuw nsw i64 %110, 96
  %invariant.gep59 = getelementptr inbounds nuw i8, ptr %8, i64 %.idx24
  %.idx25 = mul nuw nsw i64 %110, 6291456
  %111 = getelementptr inbounds nuw i8, ptr %109, i64 %.idx25
  br label %.preheader48

.preheader48:                                     ; preds = %.preheader49, %181
  %112 = phi i64 [ 0, %.preheader49 ], [ %182, %181 ]
  %.idx22 = mul nuw nsw i64 %112, 12288
  %gep60 = getelementptr inbounds nuw i8, ptr %invariant.gep59, i64 %.idx22
  %.idx26 = mul nuw nsw i64 %112, 3072
  %113 = getelementptr inbounds nuw i8, ptr %111, i64 %.idx26
  br label %.preheader47

.preheader47:                                     ; preds = %.preheader48, %.preheader47
  %114 = phi i64 [ 0, %.preheader48 ], [ %179, %.preheader47 ]
  %invariant.gep57 = getelementptr float, ptr %gep60, i64 %114
  %.idx27 = shl nuw nsw i64 %114, 7
  %115 = getelementptr inbounds nuw i8, ptr %113, i64 %.idx27
  %116 = load float, ptr %invariant.gep57, align 4
  store float %116, ptr %115, align 64
  %gep58.1 = getelementptr i8, ptr %invariant.gep57, i64 384
  %117 = load float, ptr %gep58.1, align 4
  %118 = getelementptr inbounds nuw i8, ptr %115, i64 4
  store float %117, ptr %118, align 4
  %gep58.2 = getelementptr i8, ptr %invariant.gep57, i64 768
  %119 = load float, ptr %gep58.2, align 4
  %120 = getelementptr inbounds nuw i8, ptr %115, i64 8
  store float %119, ptr %120, align 8
  %gep58.3 = getelementptr i8, ptr %invariant.gep57, i64 1152
  %121 = load float, ptr %gep58.3, align 4
  %122 = getelementptr inbounds nuw i8, ptr %115, i64 12
  store float %121, ptr %122, align 4
  %gep58.4 = getelementptr i8, ptr %invariant.gep57, i64 1536
  %123 = load float, ptr %gep58.4, align 4
  %124 = getelementptr inbounds nuw i8, ptr %115, i64 16
  store float %123, ptr %124, align 16
  %gep58.5 = getelementptr i8, ptr %invariant.gep57, i64 1920
  %125 = load float, ptr %gep58.5, align 4
  %126 = getelementptr inbounds nuw i8, ptr %115, i64 20
  store float %125, ptr %126, align 4
  %gep58.6 = getelementptr i8, ptr %invariant.gep57, i64 2304
  %127 = load float, ptr %gep58.6, align 4
  %128 = getelementptr inbounds nuw i8, ptr %115, i64 24
  store float %127, ptr %128, align 8
  %gep58.7 = getelementptr i8, ptr %invariant.gep57, i64 2688
  %129 = load float, ptr %gep58.7, align 4
  %130 = getelementptr inbounds nuw i8, ptr %115, i64 28
  store float %129, ptr %130, align 4
  %gep58.8 = getelementptr i8, ptr %invariant.gep57, i64 3072
  %131 = load float, ptr %gep58.8, align 4
  %132 = getelementptr inbounds nuw i8, ptr %115, i64 32
  store float %131, ptr %132, align 32
  %gep58.9 = getelementptr i8, ptr %invariant.gep57, i64 3456
  %133 = load float, ptr %gep58.9, align 4
  %134 = getelementptr inbounds nuw i8, ptr %115, i64 36
  store float %133, ptr %134, align 4
  %gep58.10 = getelementptr i8, ptr %invariant.gep57, i64 3840
  %135 = load float, ptr %gep58.10, align 4
  %136 = getelementptr inbounds nuw i8, ptr %115, i64 40
  store float %135, ptr %136, align 8
  %gep58.11 = getelementptr i8, ptr %invariant.gep57, i64 4224
  %137 = load float, ptr %gep58.11, align 4
  %138 = getelementptr inbounds nuw i8, ptr %115, i64 44
  store float %137, ptr %138, align 4
  %gep58.12 = getelementptr i8, ptr %invariant.gep57, i64 4608
  %139 = load float, ptr %gep58.12, align 4
  %140 = getelementptr inbounds nuw i8, ptr %115, i64 48
  store float %139, ptr %140, align 16
  %gep58.13 = getelementptr i8, ptr %invariant.gep57, i64 4992
  %141 = load float, ptr %gep58.13, align 4
  %142 = getelementptr inbounds nuw i8, ptr %115, i64 52
  store float %141, ptr %142, align 4
  %gep58.14 = getelementptr i8, ptr %invariant.gep57, i64 5376
  %143 = load float, ptr %gep58.14, align 4
  %144 = getelementptr inbounds nuw i8, ptr %115, i64 56
  store float %143, ptr %144, align 8
  %gep58.15 = getelementptr i8, ptr %invariant.gep57, i64 5760
  %145 = load float, ptr %gep58.15, align 4
  %146 = getelementptr inbounds nuw i8, ptr %115, i64 60
  store float %145, ptr %146, align 4
  %gep58.16 = getelementptr i8, ptr %invariant.gep57, i64 6144
  %147 = load float, ptr %gep58.16, align 4
  %148 = getelementptr inbounds nuw i8, ptr %115, i64 64
  store float %147, ptr %148, align 64
  %gep58.17 = getelementptr i8, ptr %invariant.gep57, i64 6528
  %149 = load float, ptr %gep58.17, align 4
  %150 = getelementptr inbounds nuw i8, ptr %115, i64 68
  store float %149, ptr %150, align 4
  %gep58.18 = getelementptr i8, ptr %invariant.gep57, i64 6912
  %151 = load float, ptr %gep58.18, align 4
  %152 = getelementptr inbounds nuw i8, ptr %115, i64 72
  store float %151, ptr %152, align 8
  %gep58.19 = getelementptr i8, ptr %invariant.gep57, i64 7296
  %153 = load float, ptr %gep58.19, align 4
  %154 = getelementptr inbounds nuw i8, ptr %115, i64 76
  store float %153, ptr %154, align 4
  %gep58.20 = getelementptr i8, ptr %invariant.gep57, i64 7680
  %155 = load float, ptr %gep58.20, align 4
  %156 = getelementptr inbounds nuw i8, ptr %115, i64 80
  store float %155, ptr %156, align 16
  %gep58.21 = getelementptr i8, ptr %invariant.gep57, i64 8064
  %157 = load float, ptr %gep58.21, align 4
  %158 = getelementptr inbounds nuw i8, ptr %115, i64 84
  store float %157, ptr %158, align 4
  %gep58.22 = getelementptr i8, ptr %invariant.gep57, i64 8448
  %159 = load float, ptr %gep58.22, align 4
  %160 = getelementptr inbounds nuw i8, ptr %115, i64 88
  store float %159, ptr %160, align 8
  %gep58.23 = getelementptr i8, ptr %invariant.gep57, i64 8832
  %161 = load float, ptr %gep58.23, align 4
  %162 = getelementptr inbounds nuw i8, ptr %115, i64 92
  store float %161, ptr %162, align 4
  %gep58.24 = getelementptr i8, ptr %invariant.gep57, i64 9216
  %163 = load float, ptr %gep58.24, align 4
  %164 = getelementptr inbounds nuw i8, ptr %115, i64 96
  store float %163, ptr %164, align 32
  %gep58.25 = getelementptr i8, ptr %invariant.gep57, i64 9600
  %165 = load float, ptr %gep58.25, align 4
  %166 = getelementptr inbounds nuw i8, ptr %115, i64 100
  store float %165, ptr %166, align 4
  %gep58.26 = getelementptr i8, ptr %invariant.gep57, i64 9984
  %167 = load float, ptr %gep58.26, align 4
  %168 = getelementptr inbounds nuw i8, ptr %115, i64 104
  store float %167, ptr %168, align 8
  %gep58.27 = getelementptr i8, ptr %invariant.gep57, i64 10368
  %169 = load float, ptr %gep58.27, align 4
  %170 = getelementptr inbounds nuw i8, ptr %115, i64 108
  store float %169, ptr %170, align 4
  %gep58.28 = getelementptr i8, ptr %invariant.gep57, i64 10752
  %171 = load float, ptr %gep58.28, align 4
  %172 = getelementptr inbounds nuw i8, ptr %115, i64 112
  store float %171, ptr %172, align 16
  %gep58.29 = getelementptr i8, ptr %invariant.gep57, i64 11136
  %173 = load float, ptr %gep58.29, align 4
  %174 = getelementptr inbounds nuw i8, ptr %115, i64 116
  store float %173, ptr %174, align 4
  %gep58.30 = getelementptr i8, ptr %invariant.gep57, i64 11520
  %175 = load float, ptr %gep58.30, align 4
  %176 = getelementptr inbounds nuw i8, ptr %115, i64 120
  store float %175, ptr %176, align 8
  %gep58.31 = getelementptr i8, ptr %invariant.gep57, i64 11904
  %177 = load float, ptr %gep58.31, align 4
  %178 = getelementptr inbounds nuw i8, ptr %115, i64 124
  store float %177, ptr %178, align 4
  %179 = add nuw nsw i64 %114, 1
  %180 = icmp samesign ult i64 %114, 23
  br i1 %180, label %.preheader47, label %181

181:                                              ; preds = %.preheader47
  %182 = add nuw nsw i64 %112, 1
  %183 = icmp samesign ult i64 %112, 2047
  br i1 %183, label %.preheader48, label %184

184:                                              ; preds = %181
  %185 = add nuw nsw i64 %110, 1
  %186 = icmp samesign ult i64 %110, 3
  br i1 %186, label %.preheader49, label %187

187:                                              ; preds = %184
  %188 = tail call dereferenceable_or_null(24640) ptr @malloc(i64 24640)
  %189 = ptrtoint ptr %188 to i64
  %190 = add i64 %189, 63
  %191 = and i64 %190, -64
  %192 = inttoptr i64 %191 to ptr
  br label %.preheader46

.preheader46:                                     ; preds = %187, %276
  %193 = phi i64 [ 0, %187 ], [ %277, %276 ]
  %194 = mul nuw nsw i64 %193, 1536
  %195 = getelementptr inbounds nuw float, ptr %15, i64 %194
  %196 = getelementptr inbounds nuw float, ptr %192, i64 %194
  br label %.preheader45

.preheader45:                                     ; preds = %.preheader46, %273
  %197 = phi i64 [ 0, %.preheader46 ], [ %274, %273 ]
  %.idx19 = mul nuw nsw i64 %197, 96
  %invariant.gep = getelementptr inbounds nuw i8, ptr %195, i64 %.idx19
  %.idx20 = mul nuw nsw i64 %197, 1536
  %198 = getelementptr inbounds nuw i8, ptr %196, i64 %.idx20
  br label %.preheader44

.preheader44:                                     ; preds = %.preheader45, %.preheader44
  %199 = phi i64 [ 0, %.preheader45 ], [ %271, %.preheader44 ]
  %.idx18 = mul nuw nsw i64 %199, 384
  %gep61 = getelementptr inbounds nuw i8, ptr %invariant.gep, i64 %.idx18
  %.idx21 = mul nuw nsw i64 %199, 96
  %200 = getelementptr inbounds nuw i8, ptr %198, i64 %.idx21
  %201 = load float, ptr %gep61, align 4
  store float %201, ptr %200, align 32
  %202 = getelementptr inbounds nuw i8, ptr %gep61, i64 4
  %203 = load float, ptr %202, align 4
  %204 = getelementptr inbounds nuw i8, ptr %200, i64 4
  store float %203, ptr %204, align 4
  %205 = getelementptr inbounds nuw i8, ptr %gep61, i64 8
  %206 = load float, ptr %205, align 4
  %207 = getelementptr inbounds nuw i8, ptr %200, i64 8
  store float %206, ptr %207, align 8
  %208 = getelementptr inbounds nuw i8, ptr %gep61, i64 12
  %209 = load float, ptr %208, align 4
  %210 = getelementptr inbounds nuw i8, ptr %200, i64 12
  store float %209, ptr %210, align 4
  %211 = getelementptr inbounds nuw i8, ptr %gep61, i64 16
  %212 = load float, ptr %211, align 4
  %213 = getelementptr inbounds nuw i8, ptr %200, i64 16
  store float %212, ptr %213, align 16
  %214 = getelementptr inbounds nuw i8, ptr %gep61, i64 20
  %215 = load float, ptr %214, align 4
  %216 = getelementptr inbounds nuw i8, ptr %200, i64 20
  store float %215, ptr %216, align 4
  %217 = getelementptr inbounds nuw i8, ptr %gep61, i64 24
  %218 = load float, ptr %217, align 4
  %219 = getelementptr inbounds nuw i8, ptr %200, i64 24
  store float %218, ptr %219, align 8
  %220 = getelementptr inbounds nuw i8, ptr %gep61, i64 28
  %221 = load float, ptr %220, align 4
  %222 = getelementptr inbounds nuw i8, ptr %200, i64 28
  store float %221, ptr %222, align 4
  %223 = getelementptr inbounds nuw i8, ptr %gep61, i64 32
  %224 = load float, ptr %223, align 4
  %225 = getelementptr inbounds nuw i8, ptr %200, i64 32
  store float %224, ptr %225, align 32
  %226 = getelementptr inbounds nuw i8, ptr %gep61, i64 36
  %227 = load float, ptr %226, align 4
  %228 = getelementptr inbounds nuw i8, ptr %200, i64 36
  store float %227, ptr %228, align 4
  %229 = getelementptr inbounds nuw i8, ptr %gep61, i64 40
  %230 = load float, ptr %229, align 4
  %231 = getelementptr inbounds nuw i8, ptr %200, i64 40
  store float %230, ptr %231, align 8
  %232 = getelementptr inbounds nuw i8, ptr %gep61, i64 44
  %233 = load float, ptr %232, align 4
  %234 = getelementptr inbounds nuw i8, ptr %200, i64 44
  store float %233, ptr %234, align 4
  %235 = getelementptr inbounds nuw i8, ptr %gep61, i64 48
  %236 = load float, ptr %235, align 4
  %237 = getelementptr inbounds nuw i8, ptr %200, i64 48
  store float %236, ptr %237, align 16
  %238 = getelementptr inbounds nuw i8, ptr %gep61, i64 52
  %239 = load float, ptr %238, align 4
  %240 = getelementptr inbounds nuw i8, ptr %200, i64 52
  store float %239, ptr %240, align 4
  %241 = getelementptr inbounds nuw i8, ptr %gep61, i64 56
  %242 = load float, ptr %241, align 4
  %243 = getelementptr inbounds nuw i8, ptr %200, i64 56
  store float %242, ptr %243, align 8
  %244 = getelementptr inbounds nuw i8, ptr %gep61, i64 60
  %245 = load float, ptr %244, align 4
  %246 = getelementptr inbounds nuw i8, ptr %200, i64 60
  store float %245, ptr %246, align 4
  %247 = getelementptr inbounds nuw i8, ptr %gep61, i64 64
  %248 = load float, ptr %247, align 4
  %249 = getelementptr inbounds nuw i8, ptr %200, i64 64
  store float %248, ptr %249, align 32
  %250 = getelementptr inbounds nuw i8, ptr %gep61, i64 68
  %251 = load float, ptr %250, align 4
  %252 = getelementptr inbounds nuw i8, ptr %200, i64 68
  store float %251, ptr %252, align 4
  %253 = getelementptr inbounds nuw i8, ptr %gep61, i64 72
  %254 = load float, ptr %253, align 4
  %255 = getelementptr inbounds nuw i8, ptr %200, i64 72
  store float %254, ptr %255, align 8
  %256 = getelementptr inbounds nuw i8, ptr %gep61, i64 76
  %257 = load float, ptr %256, align 4
  %258 = getelementptr inbounds nuw i8, ptr %200, i64 76
  store float %257, ptr %258, align 4
  %259 = getelementptr inbounds nuw i8, ptr %gep61, i64 80
  %260 = load float, ptr %259, align 4
  %261 = getelementptr inbounds nuw i8, ptr %200, i64 80
  store float %260, ptr %261, align 16
  %262 = getelementptr inbounds nuw i8, ptr %gep61, i64 84
  %263 = load float, ptr %262, align 4
  %264 = getelementptr inbounds nuw i8, ptr %200, i64 84
  store float %263, ptr %264, align 4
  %265 = getelementptr inbounds nuw i8, ptr %gep61, i64 88
  %266 = load float, ptr %265, align 4
  %267 = getelementptr inbounds nuw i8, ptr %200, i64 88
  store float %266, ptr %267, align 8
  %268 = getelementptr inbounds nuw i8, ptr %gep61, i64 92
  %269 = load float, ptr %268, align 4
  %270 = getelementptr inbounds nuw i8, ptr %200, i64 92
  store float %269, ptr %270, align 4
  %271 = add nuw nsw i64 %199, 1
  %272 = icmp samesign ult i64 %199, 15
  br i1 %272, label %.preheader44, label %273

273:                                              ; preds = %.preheader44
  %274 = add nuw nsw i64 %197, 1
  %275 = icmp samesign ult i64 %197, 3
  br i1 %275, label %.preheader45, label %276

276:                                              ; preds = %273
  %277 = add nuw nsw i64 %193, 1
  %278 = icmp samesign ult i64 %193, 3
  br i1 %278, label %.preheader46, label %.preheader42

.preheader42:                                     ; preds = %276, %495
  %279 = phi i64 [ %496, %495 ], [ 0, %276 ]
  %.idx9 = shl nuw nsw i64 %279, 22
  %280 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx9
  %.idx15 = mul nuw nsw i64 %279, 6144
  %281 = getelementptr inbounds nuw i8, ptr %192, i64 %.idx15
  br label %.preheader41

.preheader41:                                     ; preds = %.preheader42, %492
  %282 = phi i64 [ 0, %.preheader42 ], [ %493, %492 ]
  %.idx12 = mul nuw nsw i64 %282, 6291456
  %283 = getelementptr inbounds nuw i8, ptr %109, i64 %.idx12
  %.idx16 = mul nuw nsw i64 %282, 1536
  %284 = getelementptr inbounds nuw i8, ptr %281, i64 %.idx16
  br label %.preheader40

.preheader40:                                     ; preds = %.preheader41, %489
  %285 = phi i64 [ 0, %.preheader41 ], [ %490, %489 ]
  %.idx10 = shl nuw nsw i64 %285, 11
  %286 = getelementptr inbounds nuw i8, ptr %280, i64 %.idx10
  %.idx13 = mul nuw nsw i64 %285, 3072
  %287 = getelementptr inbounds nuw i8, ptr %283, i64 %.idx13
  br label %.preheader39

.preheader39:                                     ; preds = %.preheader40, %486
  %288 = phi i64 [ 0, %.preheader40 ], [ %487, %486 ]
  %.idx11 = shl nuw nsw i64 %288, 7
  %289 = getelementptr inbounds nuw i8, ptr %286, i64 %.idx11
  %.idx17 = mul nuw nsw i64 %288, 96
  %290 = getelementptr inbounds nuw i8, ptr %284, i64 %.idx17
  %291 = getelementptr inbounds nuw i8, ptr %289, i64 4
  %292 = getelementptr inbounds nuw i8, ptr %289, i64 8
  %293 = getelementptr inbounds nuw i8, ptr %289, i64 12
  %294 = getelementptr inbounds nuw i8, ptr %289, i64 16
  %295 = getelementptr inbounds nuw i8, ptr %289, i64 20
  %296 = getelementptr inbounds nuw i8, ptr %289, i64 24
  %297 = getelementptr inbounds nuw i8, ptr %289, i64 28
  %298 = getelementptr inbounds nuw i8, ptr %289, i64 32
  %299 = getelementptr inbounds nuw i8, ptr %289, i64 36
  %300 = getelementptr inbounds nuw i8, ptr %289, i64 40
  %301 = getelementptr inbounds nuw i8, ptr %289, i64 44
  %302 = getelementptr inbounds nuw i8, ptr %289, i64 48
  %303 = getelementptr inbounds nuw i8, ptr %289, i64 52
  %304 = getelementptr inbounds nuw i8, ptr %289, i64 56
  %305 = getelementptr inbounds nuw i8, ptr %289, i64 60
  %306 = getelementptr inbounds nuw i8, ptr %289, i64 64
  %307 = getelementptr inbounds nuw i8, ptr %289, i64 68
  %308 = getelementptr inbounds nuw i8, ptr %289, i64 72
  %309 = getelementptr inbounds nuw i8, ptr %289, i64 76
  %310 = getelementptr inbounds nuw i8, ptr %289, i64 80
  %311 = getelementptr inbounds nuw i8, ptr %289, i64 84
  %312 = getelementptr inbounds nuw i8, ptr %289, i64 88
  %313 = getelementptr inbounds nuw i8, ptr %289, i64 92
  %314 = getelementptr inbounds nuw i8, ptr %289, i64 96
  %315 = getelementptr inbounds nuw i8, ptr %289, i64 100
  %316 = getelementptr inbounds nuw i8, ptr %289, i64 104
  %317 = getelementptr inbounds nuw i8, ptr %289, i64 108
  %318 = getelementptr inbounds nuw i8, ptr %289, i64 112
  %319 = getelementptr inbounds nuw i8, ptr %289, i64 116
  %320 = getelementptr inbounds nuw i8, ptr %289, i64 120
  %321 = getelementptr inbounds nuw i8, ptr %289, i64 124
  br label %.preheader38

.preheader38:                                     ; preds = %.preheader39, %.preheader38
  %322 = phi i64 [ 0, %.preheader39 ], [ %484, %.preheader38 ]
  %.idx14 = shl nuw nsw i64 %322, 7
  %323 = getelementptr inbounds nuw i8, ptr %287, i64 %.idx14
  %324 = getelementptr inbounds nuw float, ptr %290, i64 %322
  %.promoted = load float, ptr %324, align 4
  %325 = load float, ptr %289, align 64
  %326 = load float, ptr %323, align 64
  %327 = fmul float %325, %326
  %328 = fadd float %.promoted, %327
  store float %328, ptr %324, align 4
  %329 = load float, ptr %291, align 4
  %330 = getelementptr inbounds nuw i8, ptr %323, i64 4
  %331 = load float, ptr %330, align 4
  %332 = fmul float %329, %331
  %333 = fadd float %328, %332
  store float %333, ptr %324, align 4
  %334 = load float, ptr %292, align 8
  %335 = getelementptr inbounds nuw i8, ptr %323, i64 8
  %336 = load float, ptr %335, align 8
  %337 = fmul float %334, %336
  %338 = fadd float %333, %337
  store float %338, ptr %324, align 4
  %339 = load float, ptr %293, align 4
  %340 = getelementptr inbounds nuw i8, ptr %323, i64 12
  %341 = load float, ptr %340, align 4
  %342 = fmul float %339, %341
  %343 = fadd float %338, %342
  store float %343, ptr %324, align 4
  %344 = load float, ptr %294, align 16
  %345 = getelementptr inbounds nuw i8, ptr %323, i64 16
  %346 = load float, ptr %345, align 16
  %347 = fmul float %344, %346
  %348 = fadd float %343, %347
  store float %348, ptr %324, align 4
  %349 = load float, ptr %295, align 4
  %350 = getelementptr inbounds nuw i8, ptr %323, i64 20
  %351 = load float, ptr %350, align 4
  %352 = fmul float %349, %351
  %353 = fadd float %348, %352
  store float %353, ptr %324, align 4
  %354 = load float, ptr %296, align 8
  %355 = getelementptr inbounds nuw i8, ptr %323, i64 24
  %356 = load float, ptr %355, align 8
  %357 = fmul float %354, %356
  %358 = fadd float %353, %357
  store float %358, ptr %324, align 4
  %359 = load float, ptr %297, align 4
  %360 = getelementptr inbounds nuw i8, ptr %323, i64 28
  %361 = load float, ptr %360, align 4
  %362 = fmul float %359, %361
  %363 = fadd float %358, %362
  store float %363, ptr %324, align 4
  %364 = load float, ptr %298, align 32
  %365 = getelementptr inbounds nuw i8, ptr %323, i64 32
  %366 = load float, ptr %365, align 32
  %367 = fmul float %364, %366
  %368 = fadd float %363, %367
  store float %368, ptr %324, align 4
  %369 = load float, ptr %299, align 4
  %370 = getelementptr inbounds nuw i8, ptr %323, i64 36
  %371 = load float, ptr %370, align 4
  %372 = fmul float %369, %371
  %373 = fadd float %368, %372
  store float %373, ptr %324, align 4
  %374 = load float, ptr %300, align 8
  %375 = getelementptr inbounds nuw i8, ptr %323, i64 40
  %376 = load float, ptr %375, align 8
  %377 = fmul float %374, %376
  %378 = fadd float %373, %377
  store float %378, ptr %324, align 4
  %379 = load float, ptr %301, align 4
  %380 = getelementptr inbounds nuw i8, ptr %323, i64 44
  %381 = load float, ptr %380, align 4
  %382 = fmul float %379, %381
  %383 = fadd float %378, %382
  store float %383, ptr %324, align 4
  %384 = load float, ptr %302, align 16
  %385 = getelementptr inbounds nuw i8, ptr %323, i64 48
  %386 = load float, ptr %385, align 16
  %387 = fmul float %384, %386
  %388 = fadd float %383, %387
  store float %388, ptr %324, align 4
  %389 = load float, ptr %303, align 4
  %390 = getelementptr inbounds nuw i8, ptr %323, i64 52
  %391 = load float, ptr %390, align 4
  %392 = fmul float %389, %391
  %393 = fadd float %388, %392
  store float %393, ptr %324, align 4
  %394 = load float, ptr %304, align 8
  %395 = getelementptr inbounds nuw i8, ptr %323, i64 56
  %396 = load float, ptr %395, align 8
  %397 = fmul float %394, %396
  %398 = fadd float %393, %397
  store float %398, ptr %324, align 4
  %399 = load float, ptr %305, align 4
  %400 = getelementptr inbounds nuw i8, ptr %323, i64 60
  %401 = load float, ptr %400, align 4
  %402 = fmul float %399, %401
  %403 = fadd float %398, %402
  store float %403, ptr %324, align 4
  %404 = load float, ptr %306, align 64
  %405 = getelementptr inbounds nuw i8, ptr %323, i64 64
  %406 = load float, ptr %405, align 64
  %407 = fmul float %404, %406
  %408 = fadd float %403, %407
  store float %408, ptr %324, align 4
  %409 = load float, ptr %307, align 4
  %410 = getelementptr inbounds nuw i8, ptr %323, i64 68
  %411 = load float, ptr %410, align 4
  %412 = fmul float %409, %411
  %413 = fadd float %408, %412
  store float %413, ptr %324, align 4
  %414 = load float, ptr %308, align 8
  %415 = getelementptr inbounds nuw i8, ptr %323, i64 72
  %416 = load float, ptr %415, align 8
  %417 = fmul float %414, %416
  %418 = fadd float %413, %417
  store float %418, ptr %324, align 4
  %419 = load float, ptr %309, align 4
  %420 = getelementptr inbounds nuw i8, ptr %323, i64 76
  %421 = load float, ptr %420, align 4
  %422 = fmul float %419, %421
  %423 = fadd float %418, %422
  store float %423, ptr %324, align 4
  %424 = load float, ptr %310, align 16
  %425 = getelementptr inbounds nuw i8, ptr %323, i64 80
  %426 = load float, ptr %425, align 16
  %427 = fmul float %424, %426
  %428 = fadd float %423, %427
  store float %428, ptr %324, align 4
  %429 = load float, ptr %311, align 4
  %430 = getelementptr inbounds nuw i8, ptr %323, i64 84
  %431 = load float, ptr %430, align 4
  %432 = fmul float %429, %431
  %433 = fadd float %428, %432
  store float %433, ptr %324, align 4
  %434 = load float, ptr %312, align 8
  %435 = getelementptr inbounds nuw i8, ptr %323, i64 88
  %436 = load float, ptr %435, align 8
  %437 = fmul float %434, %436
  %438 = fadd float %433, %437
  store float %438, ptr %324, align 4
  %439 = load float, ptr %313, align 4
  %440 = getelementptr inbounds nuw i8, ptr %323, i64 92
  %441 = load float, ptr %440, align 4
  %442 = fmul float %439, %441
  %443 = fadd float %438, %442
  store float %443, ptr %324, align 4
  %444 = load float, ptr %314, align 32
  %445 = getelementptr inbounds nuw i8, ptr %323, i64 96
  %446 = load float, ptr %445, align 32
  %447 = fmul float %444, %446
  %448 = fadd float %443, %447
  store float %448, ptr %324, align 4
  %449 = load float, ptr %315, align 4
  %450 = getelementptr inbounds nuw i8, ptr %323, i64 100
  %451 = load float, ptr %450, align 4
  %452 = fmul float %449, %451
  %453 = fadd float %448, %452
  store float %453, ptr %324, align 4
  %454 = load float, ptr %316, align 8
  %455 = getelementptr inbounds nuw i8, ptr %323, i64 104
  %456 = load float, ptr %455, align 8
  %457 = fmul float %454, %456
  %458 = fadd float %453, %457
  store float %458, ptr %324, align 4
  %459 = load float, ptr %317, align 4
  %460 = getelementptr inbounds nuw i8, ptr %323, i64 108
  %461 = load float, ptr %460, align 4
  %462 = fmul float %459, %461
  %463 = fadd float %458, %462
  store float %463, ptr %324, align 4
  %464 = load float, ptr %318, align 16
  %465 = getelementptr inbounds nuw i8, ptr %323, i64 112
  %466 = load float, ptr %465, align 16
  %467 = fmul float %464, %466
  %468 = fadd float %463, %467
  store float %468, ptr %324, align 4
  %469 = load float, ptr %319, align 4
  %470 = getelementptr inbounds nuw i8, ptr %323, i64 116
  %471 = load float, ptr %470, align 4
  %472 = fmul float %469, %471
  %473 = fadd float %468, %472
  store float %473, ptr %324, align 4
  %474 = load float, ptr %320, align 8
  %475 = getelementptr inbounds nuw i8, ptr %323, i64 120
  %476 = load float, ptr %475, align 8
  %477 = fmul float %474, %476
  %478 = fadd float %473, %477
  store float %478, ptr %324, align 4
  %479 = load float, ptr %321, align 4
  %480 = getelementptr inbounds nuw i8, ptr %323, i64 124
  %481 = load float, ptr %480, align 4
  %482 = fmul float %479, %481
  %483 = fadd float %478, %482
  store float %483, ptr %324, align 4
  %484 = add nuw nsw i64 %322, 1
  %485 = icmp samesign ult i64 %322, 23
  br i1 %485, label %.preheader38, label %486

486:                                              ; preds = %.preheader38
  %487 = add nuw nsw i64 %288, 1
  %488 = icmp samesign ult i64 %288, 15
  br i1 %488, label %.preheader39, label %489

489:                                              ; preds = %486
  %490 = add nuw nsw i64 %285, 1
  %491 = icmp samesign ult i64 %285, 2047
  br i1 %491, label %.preheader40, label %492

492:                                              ; preds = %489
  %493 = add nuw nsw i64 %282, 1
  %494 = icmp samesign ult i64 %282, 3
  br i1 %494, label %.preheader41, label %495

495:                                              ; preds = %492
  %496 = add nuw nsw i64 %279, 1
  %497 = icmp samesign ult i64 %279, 3
  br i1 %497, label %.preheader42, label %498

498:                                              ; preds = %495
  %499 = tail call dereferenceable_or_null(24640) ptr @malloc(i64 24640)
  %500 = ptrtoint ptr %499 to i64
  %501 = add i64 %500, 63
  %502 = and i64 %501, -64
  %503 = inttoptr i64 %502 to ptr
  br label %.preheader37

.preheader37:                                     ; preds = %498, %587
  %504 = phi i64 [ 0, %498 ], [ %588, %587 ]
  %505 = mul nuw nsw i64 %504, 1536
  %506 = getelementptr inbounds nuw float, ptr %192, i64 %505
  %507 = getelementptr inbounds nuw float, ptr %503, i64 %505
  br label %.preheader36

.preheader36:                                     ; preds = %.preheader37, %584
  %508 = phi i64 [ 0, %.preheader37 ], [ %585, %584 ]
  %.idx6 = mul nuw nsw i64 %508, 96
  %invariant.gep62 = getelementptr inbounds nuw i8, ptr %506, i64 %.idx6
  %.idx7 = mul nuw nsw i64 %508, 384
  %509 = getelementptr inbounds nuw i8, ptr %507, i64 %.idx7
  br label %.preheader35

.preheader35:                                     ; preds = %.preheader36, %.preheader35
  %510 = phi i64 [ 0, %.preheader36 ], [ %582, %.preheader35 ]
  %.idx = mul nuw nsw i64 %510, 1536
  %gep63 = getelementptr inbounds nuw i8, ptr %invariant.gep62, i64 %.idx
  %.idx8 = mul nuw nsw i64 %510, 96
  %511 = getelementptr inbounds nuw i8, ptr %509, i64 %.idx8
  %512 = load float, ptr %gep63, align 32
  store float %512, ptr %511, align 32
  %513 = getelementptr inbounds nuw i8, ptr %gep63, i64 4
  %514 = load float, ptr %513, align 4
  %515 = getelementptr inbounds nuw i8, ptr %511, i64 4
  store float %514, ptr %515, align 4
  %516 = getelementptr inbounds nuw i8, ptr %gep63, i64 8
  %517 = load float, ptr %516, align 8
  %518 = getelementptr inbounds nuw i8, ptr %511, i64 8
  store float %517, ptr %518, align 8
  %519 = getelementptr inbounds nuw i8, ptr %gep63, i64 12
  %520 = load float, ptr %519, align 4
  %521 = getelementptr inbounds nuw i8, ptr %511, i64 12
  store float %520, ptr %521, align 4
  %522 = getelementptr inbounds nuw i8, ptr %gep63, i64 16
  %523 = load float, ptr %522, align 16
  %524 = getelementptr inbounds nuw i8, ptr %511, i64 16
  store float %523, ptr %524, align 16
  %525 = getelementptr inbounds nuw i8, ptr %gep63, i64 20
  %526 = load float, ptr %525, align 4
  %527 = getelementptr inbounds nuw i8, ptr %511, i64 20
  store float %526, ptr %527, align 4
  %528 = getelementptr inbounds nuw i8, ptr %gep63, i64 24
  %529 = load float, ptr %528, align 8
  %530 = getelementptr inbounds nuw i8, ptr %511, i64 24
  store float %529, ptr %530, align 8
  %531 = getelementptr inbounds nuw i8, ptr %gep63, i64 28
  %532 = load float, ptr %531, align 4
  %533 = getelementptr inbounds nuw i8, ptr %511, i64 28
  store float %532, ptr %533, align 4
  %534 = getelementptr inbounds nuw i8, ptr %gep63, i64 32
  %535 = load float, ptr %534, align 32
  %536 = getelementptr inbounds nuw i8, ptr %511, i64 32
  store float %535, ptr %536, align 32
  %537 = getelementptr inbounds nuw i8, ptr %gep63, i64 36
  %538 = load float, ptr %537, align 4
  %539 = getelementptr inbounds nuw i8, ptr %511, i64 36
  store float %538, ptr %539, align 4
  %540 = getelementptr inbounds nuw i8, ptr %gep63, i64 40
  %541 = load float, ptr %540, align 8
  %542 = getelementptr inbounds nuw i8, ptr %511, i64 40
  store float %541, ptr %542, align 8
  %543 = getelementptr inbounds nuw i8, ptr %gep63, i64 44
  %544 = load float, ptr %543, align 4
  %545 = getelementptr inbounds nuw i8, ptr %511, i64 44
  store float %544, ptr %545, align 4
  %546 = getelementptr inbounds nuw i8, ptr %gep63, i64 48
  %547 = load float, ptr %546, align 16
  %548 = getelementptr inbounds nuw i8, ptr %511, i64 48
  store float %547, ptr %548, align 16
  %549 = getelementptr inbounds nuw i8, ptr %gep63, i64 52
  %550 = load float, ptr %549, align 4
  %551 = getelementptr inbounds nuw i8, ptr %511, i64 52
  store float %550, ptr %551, align 4
  %552 = getelementptr inbounds nuw i8, ptr %gep63, i64 56
  %553 = load float, ptr %552, align 8
  %554 = getelementptr inbounds nuw i8, ptr %511, i64 56
  store float %553, ptr %554, align 8
  %555 = getelementptr inbounds nuw i8, ptr %gep63, i64 60
  %556 = load float, ptr %555, align 4
  %557 = getelementptr inbounds nuw i8, ptr %511, i64 60
  store float %556, ptr %557, align 4
  %558 = getelementptr inbounds nuw i8, ptr %gep63, i64 64
  %559 = load float, ptr %558, align 32
  %560 = getelementptr inbounds nuw i8, ptr %511, i64 64
  store float %559, ptr %560, align 32
  %561 = getelementptr inbounds nuw i8, ptr %gep63, i64 68
  %562 = load float, ptr %561, align 4
  %563 = getelementptr inbounds nuw i8, ptr %511, i64 68
  store float %562, ptr %563, align 4
  %564 = getelementptr inbounds nuw i8, ptr %gep63, i64 72
  %565 = load float, ptr %564, align 8
  %566 = getelementptr inbounds nuw i8, ptr %511, i64 72
  store float %565, ptr %566, align 8
  %567 = getelementptr inbounds nuw i8, ptr %gep63, i64 76
  %568 = load float, ptr %567, align 4
  %569 = getelementptr inbounds nuw i8, ptr %511, i64 76
  store float %568, ptr %569, align 4
  %570 = getelementptr inbounds nuw i8, ptr %gep63, i64 80
  %571 = load float, ptr %570, align 16
  %572 = getelementptr inbounds nuw i8, ptr %511, i64 80
  store float %571, ptr %572, align 16
  %573 = getelementptr inbounds nuw i8, ptr %gep63, i64 84
  %574 = load float, ptr %573, align 4
  %575 = getelementptr inbounds nuw i8, ptr %511, i64 84
  store float %574, ptr %575, align 4
  %576 = getelementptr inbounds nuw i8, ptr %gep63, i64 88
  %577 = load float, ptr %576, align 8
  %578 = getelementptr inbounds nuw i8, ptr %511, i64 88
  store float %577, ptr %578, align 8
  %579 = getelementptr inbounds nuw i8, ptr %gep63, i64 92
  %580 = load float, ptr %579, align 4
  %581 = getelementptr inbounds nuw i8, ptr %511, i64 92
  store float %580, ptr %581, align 4
  %582 = add nuw nsw i64 %510, 1
  %583 = icmp samesign ult i64 %510, 3
  br i1 %583, label %.preheader35, label %584

584:                                              ; preds = %.preheader35
  %585 = add nuw nsw i64 %508, 1
  %586 = icmp samesign ult i64 %508, 15
  br i1 %586, label %.preheader36, label %587

587:                                              ; preds = %584
  %588 = add nuw nsw i64 %504, 1
  %589 = icmp samesign ult i64 %504, 3
  br i1 %589, label %.preheader37, label %.preheader

.preheader:                                       ; preds = %587, %600
  %590 = phi i64 [ %601, %600 ], [ 0, %587 ]
  %591 = mul nuw nsw i64 %590, 96
  br label %592

592:                                              ; preds = %.preheader, %592
  %593 = phi i64 [ 0, %.preheader ], [ %598, %592 ]
  %594 = add nuw nsw i64 %593, %591
  %595 = getelementptr inbounds nuw float, ptr %503, i64 %594
  %596 = load float, ptr %595, align 4
  %597 = getelementptr inbounds nuw float, ptr %15, i64 %594
  store float %596, ptr %597, align 4
  %598 = add nuw nsw i64 %593, 1
  %599 = icmp samesign ult i64 %593, 95
  br i1 %599, label %592, label %600

600:                                              ; preds = %592
  %601 = add nuw nsw i64 %590, 1
  %602 = icmp samesign ult i64 %590, 63
  br i1 %602, label %.preheader, label %603

603:                                              ; preds = %600
  tail call void @free(ptr %22)
  tail call void @free(ptr %105)
  tail call void @free(ptr %188)
  tail call void @free(ptr %499)
  ret void
}

; Function Attrs: nounwind memory(readwrite, target_mem0: none, target_mem1: none)
define void @_mlir_ciface_matmul_transposed(ptr readonly captures(none) %0, ptr readonly captures(none) %1, ptr readonly captures(none) %2) local_unnamed_addr #2 {
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  tail call void @matmul_transposed(ptr poison, ptr %.unpack2, i64 poison, i64 poison, i64 poison, i64 poison, i64 poison, ptr poison, ptr %.unpack17, i64 poison, i64 poison, i64 poison, i64 poison, i64 poison, ptr poison, ptr %.unpack32, i64 poison, i64 poison, i64 poison, i64 poison, i64 poison)
  ret void
}

attributes #0 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #2 = { nounwind memory(readwrite, target_mem0: none, target_mem1: none) }

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
