#!/bin/bash
set -euxo pipefail
cd "$(dirname "$0")"
export ROCM_PATH=$(dirname "$(dirname "$(readlink -f "$(which hipcc)")")")
export HIP_PATH=$ROCM_PATH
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
CXX=hipcc cmake -S llama.cpp -B build -DGGML_HIP=ON -DAMDGPU_TARGETS=gfx906 -DGGML_NATIVE=OFF -DLLAMA_CURL=OFF -DCMAKE_BUILD_TYPE=Release -DGGML_HIP_GRAPHS=OFF
cmake --build build -j 5 --target llama-cli llama-server llama-bench
