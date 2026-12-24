#!/bin/bash
set -euxo pipefail
cd "$(dirname "$0")"
export ROCM_PATH=$(dirname "$(dirname "$(which hipcc)")")
export HIP_PATH=$ROCM_PATH/hip
export CMAKE_PREFIX_PATH=$ROCM_PATH
export GPU_TARGETS=gfx906
export HCC_AMDGPU_TARGET=gfx906
hipconfig -v
cmake --version
if [ ! -d llama.cpp ]; then
 wget -nv -t 2 -T 30 https://codeload.github.com/ggml-org/llama.cpp/tar.gz/refs/tags/b6148 -O source.tar.gz
 tar xzf source.tar.gz
 mv llama.cpp-b6148 llama.cpp
fi
# DTK 23.10 advertises HIP 5.4. Test compilation without VMM or FlashAttention.
if hipconfig -v | grep -q '^5[.]4'; then
 sed -i -E '/dst_row\[/s/= float\((.*)\);/= dst_t(float(\1));/' llama.cpp/ggml/src/ggml-cuda/getrows.cu
 sed -i 's/= float(\*src);/= dst_t(float(*src));/' llama.cpp/ggml/src/ggml-cuda/cpy-utils.cuh
 sed -i -E 's/= float\((.*)\);/= dst_t(float(\1));/' llama.cpp/ggml/src/ggml-cuda/convert.cu
 sed -i 's/return __hmax(a, b);/return __float2half(fmaxf(__half2float(a), __half2float(b)));/' llama.cpp/ggml/src/ggml-cuda/common.cuh
 sed -i 's/message(FATAL_ERROR "At least ROCM\/HIP V5.5 is required")/message(WARNING "Experimental DTK HIP 5.4 build")/' llama.cpp/ggml/src/ggml-hip/CMakeLists.txt
fi
CXX=hipcc cmake -S llama.cpp -B build -DGGML_HIP=ON -DAMDGPU_TARGETS=gfx906 -DGGML_NATIVE=OFF -DLLAMA_CURL=OFF -DCMAKE_BUILD_TYPE=Release -DGGML_HIP_GRAPHS=OFF -DGGML_HIP_NO_VMM=ON -DGGML_CUDA_FA=OFF -DGGML_ALL_WARNINGS=OFF -DLLAMA_ALL_WARNINGS=OFF
cmake --build build -j 5 --target llama-cli llama-server llama-bench





