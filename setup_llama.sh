#!/bin/bash

# Setup script for integrating llama.cpp into the Geist iOS app

set -e

echo "Geist - llama.cpp iOS Integration Setup"
echo "========================================"
echo ""

# Check if llama.cpp directory exists
if [ ! -d "llama.cpp" ]; then
    echo "Cloning llama.cpp repository..."
    git clone https://github.com/ggerganov/llama.cpp.git
    echo "✓ llama.cpp cloned successfully"
else
    echo "✓ llama.cpp directory already exists"
fi

cd llama.cpp

# Get the latest changes
echo "Updating llama.cpp to latest version..."
git pull origin master

# Copy required files
echo "Copying llama.cpp source files..."

GEIST_LLAMA_DIR="../Sources/llama"
mkdir -p "$GEIST_LLAMA_DIR"

# Core GGML files
cp ggml.h "$GEIST_LLAMA_DIR/"
cp ggml.c "$GEIST_LLAMA_DIR/"
cp ggml-impl.h "$GEIST_LLAMA_DIR/"
cp ggml-alloc.h "$GEIST_LLAMA_DIR/"
cp ggml-alloc.c "$GEIST_LLAMA_DIR/"
cp ggml-backend.h "$GEIST_LLAMA_DIR/"
cp ggml-backend.c "$GEIST_LLAMA_DIR/"
cp ggml-backend-impl.h "$GEIST_LLAMA_DIR/"
cp ggml-quants.h "$GEIST_LLAMA_DIR/"
cp ggml-quants.c "$GEIST_LLAMA_DIR/"

# Metal support files
cp ggml-metal.h "$GEIST_LLAMA_DIR/"
cp ggml-metal.m "$GEIST_LLAMA_DIR/"
cp ggml-metal.metal "$GEIST_LLAMA_DIR/"

# llama files
cp llama.h "$GEIST_LLAMA_DIR/"
cp llama.cpp "$GEIST_LLAMA_DIR/"

# Unicode support
cp unicode.h "$GEIST_LLAMA_DIR/"
cp unicode.cpp "$GEIST_LLAMA_DIR/"
cp unicode-data.h "$GEIST_LLAMA_DIR/"
cp unicode-data.cpp "$GEIST_LLAMA_DIR/"

cd ..

echo "✓ Source files copied successfully"
echo ""
echo "Setup complete!"
echo ""
echo "Next steps:"
echo "1. Open the project in Xcode"
echo "2. Select your development team in the project settings"
echo "3. Build and run on your iOS device"
echo "4. Download a GGUF model file (e.g., TinyLlama, Phi-2)"
echo "5. Transfer the model to your iPhone using Files app"
echo "6. Load the model in the app and start chatting!"
echo ""
echo "For model downloads, visit: https://huggingface.co/models?library=gguf"
