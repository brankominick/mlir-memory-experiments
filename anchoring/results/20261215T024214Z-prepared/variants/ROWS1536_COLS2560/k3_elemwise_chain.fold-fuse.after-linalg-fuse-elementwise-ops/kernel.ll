; ModuleID = 'LLVMDialectModule'
source_filename = "LLVMDialectModule"

declare ptr @malloc(i64)

define { ptr, ptr, i64, [2 x i64], [2 x i64] } @elementwise_chain(ptr %0, ptr %1, i64 %2, i64 %3, i64 %4, i64 %5, i64 %6, ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %14, ptr %15, i64 %16, i64 %17, i64 %18, i64 %19, i64 %20, ptr %21, ptr %22, i64 %23, i64 %24, i64 %25, i64 %26, i64 %27) {
  %29 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %14, 0
  %30 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %29, ptr %15, 1
  %31 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %30, i64 %16, 2
  %32 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %31, i64 %17, 3, 0
  %33 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %32, i64 %19, 4, 0
  %34 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %33, i64 %18, 3, 1
  %35 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %34, i64 %20, 4, 1
  %36 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %7, 0
  %37 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %36, ptr %8, 1
  %38 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %37, i64 %9, 2
  %39 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %38, i64 %10, 3, 0
  %40 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %39, i64 %12, 4, 0
  %41 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %40, i64 %11, 3, 1
  %42 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %41, i64 %13, 4, 1
  %43 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %0, 0
  %44 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %43, ptr %1, 1
  %45 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %44, i64 %2, 2
  %46 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %45, i64 %3, 3, 0
  %47 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %46, i64 %5, 4, 0
  %48 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %47, i64 %4, 3, 1
  %49 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %48, i64 %6, 4, 1
  %50 = call ptr @malloc(i64 15728704)
  %51 = ptrtoint ptr %50 to i64
  %52 = add i64 %51, 63
  %53 = urem i64 %52, 64
  %54 = sub i64 %52, %53
  %55 = inttoptr i64 %54 to ptr
  %56 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } poison, ptr %50, 0
  %57 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %56, ptr %55, 1
  %58 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %57, i64 0, 2
  %59 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %58, i64 1536, 3, 0
  %60 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %59, i64 2560, 3, 1
  %61 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %60, i64 2560, 4, 0
  %62 = insertvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %61, i64 1, 4, 1
  br label %63

63:                                               ; preds = %93, %28
  %64 = phi i64 [ %94, %93 ], [ 0, %28 ]
  %65 = icmp slt i64 %64, 1536
  br i1 %65, label %66, label %95

66:                                               ; preds = %63
  br label %67

67:                                               ; preds = %70, %66
  %68 = phi i64 [ %92, %70 ], [ 0, %66 ]
  %69 = icmp slt i64 %68, 2560
  br i1 %69, label %70, label %93

70:                                               ; preds = %67
  %71 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %49, 1
  %72 = mul nuw nsw i64 %68, 1536
  %73 = add nuw nsw i64 %72, %64
  %74 = getelementptr inbounds nuw float, ptr %71, i64 %73
  %75 = load float, ptr %74, align 4
  %76 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %42, 1
  %77 = mul nuw nsw i64 %64, 2560
  %78 = add nuw nsw i64 %77, %68
  %79 = getelementptr inbounds nuw float, ptr %76, i64 %78
  %80 = load float, ptr %79, align 4
  %81 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %35, 1
  %82 = mul nuw nsw i64 %64, 2560
  %83 = add nuw nsw i64 %82, %68
  %84 = getelementptr inbounds nuw float, ptr %81, i64 %83
  %85 = load float, ptr %84, align 4
  %86 = fadd float %75, %80
  %87 = fmul float %86, %85
  %88 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %62, 1
  %89 = mul nuw nsw i64 %64, 2560
  %90 = add nuw nsw i64 %89, %68
  %91 = getelementptr inbounds nuw float, ptr %88, i64 %90
  store float %87, ptr %91, align 4
  %92 = add i64 %68, 1
  br label %67

93:                                               ; preds = %67
  %94 = add i64 %64, 1
  br label %63

95:                                               ; preds = %63
  ret { ptr, ptr, i64, [2 x i64], [2 x i64] } %62
}

define void @_mlir_ciface_elementwise_chain(ptr %0, ptr %1, ptr %2, ptr %3, ptr %4) {
  %6 = load { ptr, ptr, i64, [2 x i64], [2 x i64] }, ptr %1, align 8
  %7 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 0
  %8 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 1
  %9 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 2
  %10 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 3, 0
  %11 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 3, 1
  %12 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 4, 0
  %13 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %6, 4, 1
  %14 = load { ptr, ptr, i64, [2 x i64], [2 x i64] }, ptr %2, align 8
  %15 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %14, 0
  %16 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %14, 1
  %17 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %14, 2
  %18 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %14, 3, 0
  %19 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %14, 3, 1
  %20 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %14, 4, 0
  %21 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %14, 4, 1
  %22 = load { ptr, ptr, i64, [2 x i64], [2 x i64] }, ptr %3, align 8
  %23 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %22, 0
  %24 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %22, 1
  %25 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %22, 2
  %26 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %22, 3, 0
  %27 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %22, 3, 1
  %28 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %22, 4, 0
  %29 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %22, 4, 1
  %30 = load { ptr, ptr, i64, [2 x i64], [2 x i64] }, ptr %4, align 8
  %31 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %30, 0
  %32 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %30, 1
  %33 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %30, 2
  %34 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %30, 3, 0
  %35 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %30, 3, 1
  %36 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %30, 4, 0
  %37 = extractvalue { ptr, ptr, i64, [2 x i64], [2 x i64] } %30, 4, 1
  %38 = call { ptr, ptr, i64, [2 x i64], [2 x i64] } @elementwise_chain(ptr %7, ptr %8, i64 %9, i64 %10, i64 %11, i64 %12, i64 %13, ptr %15, ptr %16, i64 %17, i64 %18, i64 %19, i64 %20, i64 %21, ptr %23, ptr %24, i64 %25, i64 %26, i64 %27, i64 %28, i64 %29, ptr %31, ptr %32, i64 %33, i64 %34, i64 %35, i64 %36, i64 %37)
  store { ptr, ptr, i64, [2 x i64], [2 x i64] } %38, ptr %0, align 8
  ret void
}

!llvm.module.flags = !{!0}

!0 = !{i32 2, !"Debug Info Version", i32 3}
