# Quick Start Guide

Get Geist running on your iPhone in 5 minutes!

## Prerequisites

- Mac with Xcode 15+ installed
- iPhone running iOS 16+ (connected via USB)
- Apple Developer account (free tier is fine)

## Step-by-Step Setup

### 1. Get the Code (1 minute)

```bash
git clone https://github.com/Schneewolf-Labs/Geist.git
cd Geist
```

### 2. Setup llama.cpp (2 minutes)

```bash
./setup_llama.sh
```

Wait for the script to complete. It will download and configure llama.cpp.

### 3. Open and Build (1 minute)

```bash
open GeistApp/GeistApp.xcodeproj
```

In Xcode:
1. Connect your iPhone
2. Select your iPhone from the device dropdown
3. Click the Play button (▶️) or press ⌘R

**First time only**: Set your development team in Signing & Capabilities

### 4. Get a Model (1 minute)

On your Mac, download a small model to test:

```bash
# Download TinyLlama (1.1GB) - good for testing
curl -L -o tinyllama.gguf "https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf"
```

Transfer to iPhone:
- AirDrop the file to your iPhone
- Or save to iCloud Drive and access via Files app

### 5. Run! (30 seconds)

On your iPhone:
1. Open Geist
2. Tap the document icon (top right)
3. Tap "Choose Model File"
4. Select the .gguf file you downloaded
5. Start chatting!

## First Message

Try: "Write a haiku about AI on phones"

## Troubleshooting

**Build fails?**
- Make sure you ran `./setup_llama.sh`
- Check that `Sources/llama/` has files in it

**Can't find model file?**
- Make sure the file extension is `.gguf`
- Check the Files app > On My iPhone > GeistApp

**App crashes?**
- Model might be too large - try TinyLlama first
- Check iPhone has at least 3GB free RAM

## Next Steps

- Check [README.md](README.md) for detailed documentation
- Try different models from [HuggingFace](https://huggingface.co/models?library=gguf)
- Adjust parameters in `LlamaState.swift` for different behaviors

## Recommended Models for iPhone

| Model | Size | Quality | iPhone Compatibility |
|-------|------|---------|---------------------|
| TinyLlama 1.1B | ~1GB | Basic | All iPhones (iOS 16+) |
| Phi-2 2.7B | ~2GB | Good | iPhone 12+ |
| Mistral 7B | ~4GB | High | iPhone 14 Pro+ |

*Use Q4_K_M quantization for best balance*

Happy chatting! 🚀
