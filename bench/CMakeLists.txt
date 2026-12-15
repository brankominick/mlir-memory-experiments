cmake_minimum_required(VERSION 3.21.0)

# anchor-bench: loads compiled kernel variants, checks them against reference.h, and times them
# with hardware counters (driver.cpp). It uses one MLIR header, CRunnerUtils.h, for the memref
# descriptor ABI, links hw_counters::hw_counters from deps/hw-counters, and links nothing from
# MLIR or mlir-memattr.
project(anchor-bench LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# The calibration loops in calibration.cpp are timed, so default to Release.
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

# CRunnerUtils.h from the pinned llvm-project checkout: the memref descriptor layout must match
# the one the pinned mlir-translate lowers kernels to.
if(DEFINED ENV{LLVM_SRC_DIR})
    set(_DEFAULT_MLIR_INCLUDE "$ENV{LLVM_SRC_DIR}/mlir/include")
else()
    set(_DEFAULT_MLIR_INCLUDE "$ENV{HOME}/dev/llvm-project/mlir/include")
endif()
set(MLIR_INCLUDE_DIR "${_DEFAULT_MLIR_INCLUDE}" CACHE PATH
    "MLIR source include directory of the pinned llvm-project checkout")
if(NOT EXISTS "${MLIR_INCLUDE_DIR}/mlir/ExecutionEngine/CRunnerUtils.h")
    message(FATAL_ERROR
        "mlir/ExecutionEngine/CRunnerUtils.h not found under MLIR_INCLUDE_DIR=${MLIR_INCLUDE_DIR} "
        "(pass -DMLIR_INCLUDE_DIR=... or set LLVM_SRC_DIR)")
endif()
message(STATUS "anchor-bench: CRunnerUtils.h from ${MLIR_INCLUDE_DIR}")

# Hardware counter library pinned via git submodule (deps/hw-counters).
set(HW_COUNTERS_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../deps/hw-counters" CACHE PATH
    "Path to hw-counters repository")
if(NOT EXISTS "${HW_COUNTERS_DIR}/CMakeLists.txt")
    message(FATAL_ERROR
        "hw-counters not found at ${HW_COUNTERS_DIR}; run `git submodule update --init`")
endif()
set(HW_COUNTERS_BUILD_TESTS OFF CACHE BOOL "" FORCE)
add_subdirectory("${HW_COUNTERS_DIR}" "${CMAKE_CURRENT_BINARY_DIR}/hw-counters" EXCLUDE_FROM_ALL)

add_executable(anchor-bench driver.cpp calibration.cpp)
target_include_directories(anchor-bench PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_include_directories(anchor-bench SYSTEM PRIVATE ${MLIR_INCLUDE_DIR})
target_link_libraries(anchor-bench PRIVATE hw_counters::hw_counters)
target_compile_options(anchor-bench PRIVATE -Wall -Wextra)
