; ModuleID = 'variants/M64_N96_K65536/k1_matmul_transposed.pack.end/kernel.ll'
source_filename = "LLVMDialectModule"

declare void @free(ptr)

declare ptr @malloc(i64)

define void @matmul_transposed(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20) {
  %22 = call ptr @malloc(i64 16777280)
  %23 = ptrtoint ptr %22 to i64
  %24 = add i64 %23, 63
  %25 = and i64 %24, -64
  %26 = inttoptr i64 %25 to ptr
  br label %.preheader47

.preheader47:                                     ; preds = %21, %45
  %27 = phi i64 [ 0, %21 ], [ %46, %45 ]
  %.idx25 = shl nuw nsw i64 %27, 6
  %invariant.gep50 = getelementptr inbounds i8, ptr %1, i64 %.idx25
  %.idx26 = shl nuw nsw i64 %27, 22
  %28 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx26
  br label %.preheader46

.preheader46:                                     ; preds = %.preheader47, %42
  %29 = phi i64 [ 0, %.preheader47 ], [ %43, %42 ]
  %.idx23 = shl nuw nsw i64 %29, 13
  %gep = getelementptr inbounds i8, ptr %invariant.gep50, i64 %.idx23
  %.idx27 = shl nuw nsw i64 %29, 11
  %30 = getelementptr inbounds nuw i8, ptr %28, i64 %.idx27
  br label %.preheader45

.preheader45:                                     ; preds = %.preheader46, %39
  %31 = phi i64 [ 0, %.preheader46 ], [ %40, %39 ]
  %invariant.gep48 = getelementptr float, ptr %gep, i64 %31
  %.idx28 = shl nuw nsw i64 %31, 7
  %32 = getelementptr inbounds nuw i8, ptr %30, i64 %.idx28
  br label %33

33:                                               ; preds = %.preheader45, %33
  %34 = phi i64 [ 0, %.preheader45 ], [ %37, %33 ]
  %.idx24 = shl nuw nsw i64 %34, 8
  %gep49 = getelementptr i8, ptr %invariant.gep48, i64 %.idx24
  %35 = load float, ptr %gep49, align 4
  %36 = getelementptr inbounds nuw float, ptr %32, i64 %34
  store float %35, ptr %36, align 4
  %37 = add nuw nsw i64 %34, 1
  %38 = icmp samesign ult i64 %37, 32
  br i1 %38, label %33, label %39

39:                                               ; preds = %33
  %40 = add nuw nsw i64 %31, 1
  %41 = icmp samesign ult i64 %40, 16
  br i1 %41, label %.preheader45, label %42

42:                                               ; preds = %39
  %43 = add nuw nsw i64 %29, 1
  %44 = icmp samesign ult i64 %43, 2048
  br i1 %44, label %.preheader46, label %45

45:                                               ; preds = %42
  %46 = add nuw nsw i64 %27, 1
  %47 = icmp samesign ult i64 %46, 4
  br i1 %47, label %.preheader47, label %48

48:                                               ; preds = %45
  %49 = call ptr @malloc(i64 25165888)
  %50 = ptrtoint ptr %49 to i64
  %51 = add i64 %50, 63
  %52 = and i64 %51, -64
  %53 = inttoptr i64 %52 to ptr
  br label %.preheader44

.preheader44:                                     ; preds = %48, %72
  %54 = phi i64 [ 0, %48 ], [ %73, %72 ]
  %.idx19 = mul nuw nsw i64 %54, 96
  %invariant.gep54 = getelementptr inbounds i8, ptr %8, i64 %.idx19
  %.idx20 = mul nuw nsw i64 %54, 6291456
  %55 = getelementptr inbounds nuw i8, ptr %53, i64 %.idx20
  br label %.preheader43

.preheader43:                                     ; preds = %.preheader44, %69
  %56 = phi i64 [ 0, %.preheader44 ], [ %70, %69 ]
  %.idx17 = mul nuw nsw i64 %56, 12288
  %gep55 = getelementptr inbounds i8, ptr %invariant.gep54, i64 %.idx17
  %.idx21 = mul nuw nsw i64 %56, 3072
  %57 = getelementptr inbounds nuw i8, ptr %55, i64 %.idx21
  br label %.preheader42

.preheader42:                                     ; preds = %.preheader43, %66
  %58 = phi i64 [ 0, %.preheader43 ], [ %67, %66 ]
  %invariant.gep52 = getelementptr float, ptr %gep55, i64 %58
  %.idx22 = shl nuw nsw i64 %58, 7
  %59 = getelementptr inbounds nuw i8, ptr %57, i64 %.idx22
  br label %60

60:                                               ; preds = %.preheader42, %60
  %61 = phi i64 [ 0, %.preheader42 ], [ %64, %60 ]
  %.idx18 = mul nuw nsw i64 %61, 384
  %gep53 = getelementptr i8, ptr %invariant.gep52, i64 %.idx18
  %62 = load float, ptr %gep53, align 4
  %63 = getelementptr inbounds nuw float, ptr %59, i64 %61
  store float %62, ptr %63, align 4
  %64 = add nuw nsw i64 %61, 1
  %65 = icmp samesign ult i64 %64, 32
  br i1 %65, label %60, label %66

66:                                               ; preds = %60
  %67 = add nuw nsw i64 %58, 1
  %68 = icmp samesign ult i64 %67, 24
  br i1 %68, label %.preheader42, label %69

69:                                               ; preds = %66
  %70 = add nuw nsw i64 %56, 1
  %71 = icmp samesign ult i64 %70, 2048
  br i1 %71, label %.preheader43, label %72

72:                                               ; preds = %69
  %73 = add nuw nsw i64 %54, 1
  %74 = icmp samesign ult i64 %73, 4
  br i1 %74, label %.preheader44, label %75

75:                                               ; preds = %72
  %76 = call ptr @malloc(i64 24640)
  %77 = ptrtoint ptr %76 to i64
  %78 = add i64 %77, 63
  %79 = and i64 %78, -64
  %80 = inttoptr i64 %79 to ptr
  br label %.preheader41

.preheader41:                                     ; preds = %75, %102
  %81 = phi i64 [ 0, %75 ], [ %103, %102 ]
  %82 = mul nuw nsw i64 %81, 1536
  %83 = getelementptr inbounds nuw float, ptr %15, i64 %82
  %84 = getelementptr inbounds nuw float, ptr %80, i64 %82
  br label %.preheader40

.preheader38:                                     ; preds = %102
  br label %.preheader37

.preheader40:                                     ; preds = %.preheader41, %99
  %85 = phi i64 [ 0, %.preheader41 ], [ %100, %99 ]
  %.idx14 = mul nuw nsw i64 %85, 96
  %invariant.gep = getelementptr inbounds i8, ptr %83, i64 %.idx14
  %.idx15 = mul nuw nsw i64 %85, 1536
  %86 = getelementptr inbounds nuw i8, ptr %84, i64 %.idx15
  br label %.preheader39

.preheader39:                                     ; preds = %.preheader40, %96
  %87 = phi i64 [ 0, %.preheader40 ], [ %97, %96 ]
  %.idx13 = mul nuw nsw i64 %87, 384
  %gep56 = getelementptr inbounds i8, ptr %invariant.gep, i64 %.idx13
  %.idx16 = mul nuw nsw i64 %87, 96
  %88 = getelementptr inbounds nuw i8, ptr %86, i64 %.idx16
  br label %89

89:                                               ; preds = %.preheader39, %89
  %90 = phi i64 [ 0, %.preheader39 ], [ %94, %89 ]
  %91 = getelementptr inbounds nuw float, ptr %gep56, i64 %90
  %92 = load float, ptr %91, align 4
  %93 = getelementptr inbounds nuw float, ptr %88, i64 %90
  store float %92, ptr %93, align 4
  %94 = add nuw nsw i64 %90, 1
  %95 = icmp samesign ult i64 %94, 24
  br i1 %95, label %89, label %96

96:                                               ; preds = %89
  %97 = add nuw nsw i64 %87, 1
  %98 = icmp samesign ult i64 %97, 16
  br i1 %98, label %.preheader39, label %99

99:                                               ; preds = %96
  %100 = add nuw nsw i64 %85, 1
  %101 = icmp samesign ult i64 %100, 4
  br i1 %101, label %.preheader40, label %102

102:                                              ; preds = %99
  %103 = add nuw nsw i64 %81, 1
  %104 = icmp samesign ult i64 %103, 4
  br i1 %104, label %.preheader41, label %.preheader38

.preheader37:                                     ; preds = %.preheader38, %143
  %105 = phi i64 [ 0, %.preheader38 ], [ %144, %143 ]
  %.idx4 = shl nuw nsw i64 %105, 22
  %106 = getelementptr inbounds nuw i8, ptr %26, i64 %.idx4
  %.idx10 = mul nuw nsw i64 %105, 6144
  %107 = getelementptr inbounds nuw i8, ptr %80, i64 %.idx10
  br label %.preheader36

.preheader36:                                     ; preds = %.preheader37, %140
  %108 = phi i64 [ 0, %.preheader37 ], [ %141, %140 ]
  %.idx7 = mul nuw nsw i64 %108, 6291456
  %109 = getelementptr inbounds nuw i8, ptr %53, i64 %.idx7
  %.idx11 = mul nuw nsw i64 %108, 1536
  %110 = getelementptr inbounds nuw i8, ptr %107, i64 %.idx11
  br label %.preheader35

.preheader35:                                     ; preds = %.preheader36, %137
  %111 = phi i64 [ 0, %.preheader36 ], [ %138, %137 ]
  %.idx5 = shl nuw nsw i64 %111, 11
  %112 = getelementptr inbounds nuw i8, ptr %106, i64 %.idx5
  %.idx8 = mul nuw nsw i64 %111, 3072
  %113 = getelementptr inbounds nuw i8, ptr %109, i64 %.idx8
  br label %.preheader34

.preheader34:                                     ; preds = %.preheader35, %134
  %114 = phi i64 [ 0, %.preheader35 ], [ %135, %134 ]
  %.idx6 = shl nuw nsw i64 %114, 7
  %115 = getelementptr inbounds nuw i8, ptr %112, i64 %.idx6
  %.idx12 = mul nuw nsw i64 %114, 96
  %116 = getelementptr inbounds nuw i8, ptr %110, i64 %.idx12
  br label %.preheader33

.preheader33:                                     ; preds = %.preheader34, %131
  %117 = phi i64 [ 0, %.preheader34 ], [ %132, %131 ]
  %.idx9 = shl nuw nsw i64 %117, 7
  %118 = getelementptr inbounds nuw i8, ptr %113, i64 %.idx9
  %119 = getelementptr inbounds nuw float, ptr %116, i64 %117
  %.promoted = load float, ptr %119, align 4
  br label %120

120:                                              ; preds = %.preheader33, %120
  %121 = phi float [ %.promoted, %.preheader33 ], [ %128, %120 ]
  %122 = phi i64 [ 0, %.preheader33 ], [ %129, %120 ]
  %123 = getelementptr inbounds nuw float, ptr %115, i64 %122
  %124 = load float, ptr %123, align 4
  %125 = getelementptr inbounds nuw float, ptr %118, i64 %122
  %126 = load float, ptr %125, align 4
  %127 = fmul float %124, %126
  %128 = fadd float %121, %127
  store float %128, ptr %119, align 4
  %129 = add nuw nsw i64 %122, 1
  %130 = icmp samesign ult i64 %129, 32
  br i1 %130, label %120, label %131

131:                                              ; preds = %120
  %132 = add nuw nsw i64 %117, 1
  %133 = icmp samesign ult i64 %132, 24
  br i1 %133, label %.preheader33, label %134

134:                                              ; preds = %131
  %135 = add nuw nsw i64 %114, 1
  %136 = icmp samesign ult i64 %135, 16
  br i1 %136, label %.preheader34, label %137

137:                                              ; preds = %134
  %138 = add nuw nsw i64 %111, 1
  %139 = icmp samesign ult i64 %138, 2048
  br i1 %139, label %.preheader35, label %140

140:                                              ; preds = %137
  %141 = add nuw nsw i64 %108, 1
  %142 = icmp samesign ult i64 %141, 4
  br i1 %142, label %.preheader36, label %143

143:                                              ; preds = %140
  %144 = add nuw nsw i64 %105, 1
  %145 = icmp samesign ult i64 %144, 4
  br i1 %145, label %.preheader37, label %146

146:                                              ; preds = %143
  %147 = call ptr @malloc(i64 24640)
  %148 = ptrtoint ptr %147 to i64
  %149 = add i64 %148, 63
  %150 = and i64 %149, -64
  %151 = inttoptr i64 %150 to ptr
  br label %.preheader32

.preheader32:                                     ; preds = %146, %173
  %152 = phi i64 [ 0, %146 ], [ %174, %173 ]
  %153 = mul nuw nsw i64 %152, 1536
  %154 = getelementptr inbounds nuw float, ptr %80, i64 %153
  %155 = getelementptr inbounds nuw float, ptr %151, i64 %153
  br label %.preheader31

.preheader29:                                     ; preds = %173
  br label %.preheader

.preheader31:                                     ; preds = %.preheader32, %170
  %156 = phi i64 [ 0, %.preheader32 ], [ %171, %170 ]
  %.idx1 = mul nuw nsw i64 %156, 96
  %invariant.gep57 = getelementptr inbounds i8, ptr %154, i64 %.idx1
  %.idx2 = mul nuw nsw i64 %156, 384
  %157 = getelementptr inbounds nuw i8, ptr %155, i64 %.idx2
  br label %.preheader30

.preheader30:                                     ; preds = %.preheader31, %167
  %158 = phi i64 [ 0, %.preheader31 ], [ %168, %167 ]
  %.idx = mul nuw nsw i64 %158, 1536
  %gep58 = getelementptr inbounds i8, ptr %invariant.gep57, i64 %.idx
  %.idx3 = mul nuw nsw i64 %158, 96
  %159 = getelementptr inbounds nuw i8, ptr %157, i64 %.idx3
  br label %160

160:                                              ; preds = %.preheader30, %160
  %161 = phi i64 [ 0, %.preheader30 ], [ %165, %160 ]
  %162 = getelementptr inbounds nuw float, ptr %gep58, i64 %161
  %163 = load float, ptr %162, align 4
  %164 = getelementptr inbounds nuw float, ptr %159, i64 %161
  store float %163, ptr %164, align 4
  %165 = add nuw nsw i64 %161, 1
  %166 = icmp samesign ult i64 %165, 24
  br i1 %166, label %160, label %167

167:                                              ; preds = %160
  %168 = add nuw nsw i64 %158, 1
  %169 = icmp samesign ult i64 %168, 4
  br i1 %169, label %.preheader30, label %170

170:                                              ; preds = %167
  %171 = add nuw nsw i64 %156, 1
  %172 = icmp samesign ult i64 %171, 16
  br i1 %172, label %.preheader31, label %173

173:                                              ; preds = %170
  %174 = add nuw nsw i64 %152, 1
  %175 = icmp samesign ult i64 %174, 4
  br i1 %175, label %.preheader32, label %.preheader29

.preheader:                                       ; preds = %.preheader29, %186
  %176 = phi i64 [ 0, %.preheader29 ], [ %187, %186 ]
  %177 = mul nuw nsw i64 %176, 96
  br label %178

178:                                              ; preds = %.preheader, %178
  %179 = phi i64 [ 0, %.preheader ], [ %184, %178 ]
  %180 = add nuw nsw i64 %177, %179
  %181 = getelementptr inbounds nuw float, ptr %151, i64 %180
  %182 = load float, ptr %181, align 4
  %183 = getelementptr inbounds nuw float, ptr %15, i64 %180
  store float %182, ptr %183, align 4
  %184 = add nuw nsw i64 %179, 1
  %185 = icmp samesign ult i64 %184, 96
  br i1 %185, label %178, label %186

186:                                              ; preds = %178
  %187 = add nuw nsw i64 %176, 1
  %188 = icmp samesign ult i64 %187, 64
  br i1 %188, label %.preheader, label %189

189:                                              ; preds = %186
  call void @free(ptr %22)
  call void @free(ptr %49)
  call void @free(ptr %76)
  call void @free(ptr %147)
  ret void
}

define void @_mlir_ciface_matmul_transposed(ptr %0, ptr %1, ptr %2) {
  %.unpack = load ptr, ptr %0, align 8
  %.elt1 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %.unpack2 = load ptr, ptr %.elt1, align 8
  %.elt3 = getelementptr inbounds nuw i8, ptr %0, i64 16
  %.unpack4 = load i64, ptr %.elt3, align 8
  %.elt5 = getelementptr inbounds nuw i8, ptr %0, i64 24
  %.unpack6.unpack = load i64, ptr %.elt5, align 8
  %.unpack6.elt9 = getelementptr inbounds nuw i8, ptr %0, i64 32
  %.unpack6.unpack10 = load i64, ptr %.unpack6.elt9, align 8
  %.elt7 = getelementptr inbounds nuw i8, ptr %0, i64 40
  %.unpack8.unpack = load i64, ptr %.elt7, align 8
  %.unpack8.elt12 = getelementptr inbounds nuw i8, ptr %0, i64 48
  %.unpack8.unpack13 = load i64, ptr %.unpack8.elt12, align 8
  %.unpack15 = load ptr, ptr %1, align 8
  %.elt16 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %.unpack17 = load ptr, ptr %.elt16, align 8
  %.elt18 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %.unpack19 = load i64, ptr %.elt18, align 8
  %.elt20 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %.unpack21.unpack = load i64, ptr %.elt20, align 8
  %.unpack21.elt24 = getelementptr inbounds nuw i8, ptr %1, i64 32
  %.unpack21.unpack25 = load i64, ptr %.unpack21.elt24, align 8
  %.elt22 = getelementptr inbounds nuw i8, ptr %1, i64 40
  %.unpack23.unpack = load i64, ptr %.elt22, align 8
  %.unpack23.elt27 = getelementptr inbounds nuw i8, ptr %1, i64 48
  %.unpack23.unpack28 = load i64, ptr %.unpack23.elt27, align 8
  %.unpack30 = load ptr, ptr %2, align 8
  %.elt31 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %.unpack32 = load ptr, ptr %.elt31, align 8
  %.elt33 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %.unpack34 = load i64, ptr %.elt33, align 8
  %.elt35 = getelementptr inbounds nuw i8, ptr %2, i64 24
  %.unpack36.unpack = load i64, ptr %.elt35, align 8
  %.unpack36.elt39 = getelementptr inbounds nuw i8, ptr %2, i64 32
  %.unpack36.unpack40 = load i64, ptr %.unpack36.elt39, align 8
  %.elt37 = getelementptr inbounds nuw i8, ptr %2, i64 40
  %.unpack38.unpack = load i64, ptr %.elt37, align 8
  %.unpack38.elt42 = getelementptr inbounds nuw i8, ptr %2, i64 48
  %.unpack38.unpack43 = load i64, ptr %.unpack38.elt42, align 8
  call void @matmul_transposed(ptr %.unpack, ptr %.unpack2, i64 %.unpack4, i64 %.unpack6.unpack, i64 %.unpack6.unpack10, i64 %.unpack8.unpack, i64 %.unpack8.unpack13, ptr %.unpack15, ptr %.unpack17, i64 %.unpack19, i64 %.unpack21.unpack, i64 %.unpack21.unpack25, i64 %.unpack23.unpack, i64 %.unpack23.unpack28, ptr %.unpack30, ptr %.unpack32, i64 %.unpack34, i64 %.unpack36.unpack, i64 %.unpack36.unpack40, i64 %.unpack38.unpack, i64 %.unpack38.unpack43)
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
