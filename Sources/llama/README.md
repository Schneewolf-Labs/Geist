# llama.cpp Source Files

This directory should contain the llama.cpp source files for iOS compilation with Metal support.

## Required Files

To complete the integration, you need to add the following files from the [llama.cpp repository](https://github.com/ggerganov/llama.cpp):

### Core Files (from llama.cpp root):
- `ggml.h`
- `ggml.c`
- `ggml-impl.h`
- `ggml-alloc.h`
- `ggml-alloc.c`
- `ggml-backend.h`
- `ggml-backend.c`
- `ggml-backend-impl.h`
- `ggml-quants.h`
- `ggml-quants.c`
- `llama.h`
- `llama.cpp`
- `unicode.h`
- `unicode.cpp`
- `unicode-data.h`
- `unicode-data.cpp`

### Metal Support (for iOS GPU acceleration):
- `ggml-metal.h`
- `ggml-metal.m`
- `ggml-metal.metal`

## Setup Instructions

1. Clone the llama.cpp repository:
   ```bash
   git clone https://github.com/ggerganov/llama.cpp.git
   cd llama.cpp
   ```

2. Copy the required files to this directory:
   ```bash
   # From the llama.cpp repository root
   cp ggml*.h ggml*.c ggml*.m llama.h llama.cpp unicode* ../Geist/Sources/llama/
   cp ggml-metal.metal ../Geist/Sources/llama/
   ```

3. The files should be placed directly in `Sources/llama/`

4. Build the project in Xcode

## Important Notes

- The Metal shader file (`ggml-metal.metal`) is required for GPU acceleration on iOS
- Make sure to use a recent version of llama.cpp that supports Metal
- The Package.swift file is already configured to build these files with Metal support enabled
