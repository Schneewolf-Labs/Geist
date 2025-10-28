# Geist

An iOS app for running Large Language Models (LLMs) directly on your iPhone using llama.cpp with native Metal GPU acceleration.

## Features

- **On-Device Inference**: Run LLMs completely offline on your iPhone
- **Metal Acceleration**: Leverages Apple's Metal framework for GPU-accelerated inference
- **Native Performance**: Optimized C++ core with Swift UI for maximum efficiency
- **Simple Interface**: Clean SwiftUI chat interface
- **Model Flexibility**: Load any GGUF format model
- **File Integration**: Import models via iOS Files app or iTunes

## Requirements

- iOS 16.0+
- Xcode 15.0+
- iPhone with Metal support (iPhone 6s or later)
- macOS for development
- At least 4GB of free storage (for models)

## Architecture

### Components

1. **SwiftUI Frontend** (`GeistApp/`)
   - `ContentView.swift`: Main chat interface
   - `LlamaState.swift`: State management and model interaction
   - `GeistApp.swift`: App entry point

2. **C++ Bridge Layer** (`Sources/LlamaCpp/`)
   - `LlamaBridge.h`: C API header for Swift interop
   - `LlamaBridge.cpp`: C++ implementation wrapping llama.cpp

3. **llama.cpp Core** (`Sources/llama/`)
   - GGML: Low-level tensor operations
   - Metal backend: GPU acceleration
   - llama: High-level LLM inference

### Data Flow

```
User Input → SwiftUI → LlamaState → LlamaBridge (C++) → llama.cpp → Metal GPU → Response
```

## Setup Instructions

### Step 1: Clone the Repository

```bash
git clone https://github.com/Schneewolf-Labs/Geist.git
cd Geist
```

### Step 2: Integrate llama.cpp

Run the setup script to download and integrate llama.cpp:

```bash
./setup_llama.sh
```

This script will:
1. Clone the llama.cpp repository
2. Copy required source files to `Sources/llama/`
3. Set up Metal shader files

**Manual Setup (Alternative)**:

If you prefer to set up manually:

```bash
# Clone llama.cpp
git clone https://github.com/ggerganov/llama.cpp.git

# Copy required files
cd llama.cpp
cp ggml*.{h,c,m} ../Sources/llama/
cp llama.{h,cpp} ../Sources/llama/
cp unicode*.{h,cpp} ../Sources/llama/
cp ggml-metal.metal ../Sources/llama/
cd ..
```

### Step 3: Open in Xcode

```bash
open GeistApp/GeistApp.xcodeproj
```

### Step 4: Configure Signing

1. Select the GeistApp project in the navigator
2. Select the GeistApp target
3. Go to "Signing & Capabilities"
4. Select your development team
5. Xcode will automatically manage provisioning

### Step 5: Build and Run

1. Connect your iPhone via USB
2. Select your device in the Xcode toolbar
3. Click Run (⌘R)

**Note**: The app must run on a physical device for optimal performance. The simulator will be significantly slower and may not support Metal features.

## Usage

### Getting a Model

1. **Download a GGUF Model**

   Popular options:
   - [TinyLlama 1.1B](https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF) - Small, fast (recommended for testing)
   - [Phi-2 2.7B](https://huggingface.co/TheBloke/phi-2-GGUF) - Good balance of size and quality
   - [Mistral 7B](https://huggingface.co/TheBloke/Mistral-7B-Instruct-v0.2-GGUF) - High quality (requires more RAM)

   Choose a quantized version (Q4_K_M is recommended for mobile):
   ```bash
   # Example: Download TinyLlama Q4_K_M
   wget https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf
   ```

2. **Transfer to iPhone**

   **Option A: Files App**
   - Save the GGUF file to iCloud Drive on your Mac
   - Access it via Files app on iPhone

   **Option B: Finder (macOS Catalina+)**
   - Connect iPhone to Mac
   - Open Finder, select your iPhone
   - Go to Files tab
   - Drag the GGUF file to GeistApp

   **Option C: AirDrop**
   - AirDrop the GGUF file from Mac to iPhone
   - Save to Files app

### Running the App

1. **Launch Geist** on your iPhone

2. **Load a Model**
   - Tap the document icon (top right)
   - Tap "Choose Model File"
   - Navigate to your GGUF file
   - Select it to load

3. **Start Chatting**
   - Type your message in the input field
   - Tap the send button
   - Wait for the model to generate a response

4. **Tips for Best Performance**
   - Use smaller quantized models (Q4_K_M or Q4_0)
   - Keep conversations relatively short
   - Close other apps to free up memory
   - Plug in your device for sustained performance

## Performance Considerations

### Model Size vs Performance

| Model Size | RAM Required | Speed (tokens/sec) | Quality |
|------------|--------------|-------------------|---------|
| 1B params  | ~1.5 GB      | 15-25            | Basic   |
| 3B params  | ~3 GB        | 8-15             | Good    |
| 7B params  | ~6 GB        | 3-8              | High    |

*Performance estimates for iPhone 14 Pro with Q4_K_M quantization*

### Optimization Tips

1. **Model Selection**: Start with smaller models (1-3B parameters)
2. **Quantization**: Use Q4_K_M or Q4_0 for best size/quality balance
3. **Context Length**: Shorter conversations use less memory
4. **Temperature**: Lower temperature (0.7) is faster than higher (1.0+)

## Technical Details

### Metal Acceleration

The app uses Metal for GPU acceleration through GGML's Metal backend:

- **Matrix Operations**: Accelerated on Neural Engine when available
- **Quantized Inference**: Q4/Q8 operations optimized for mobile GPUs
- **Memory Management**: Efficient buffer pooling and reuse

Build flags:
```swift
GGML_USE_METAL=1
GGML_METAL_NDEBUG=1
```

### Memory Management

- Models are loaded via `mmap()` for efficient memory usage
- Only active context is kept in RAM
- Automatic resource cleanup on model switch

### Thread Configuration

The app automatically configures thread count based on available CPU cores:
```swift
Int32(ProcessInfo.processInfo.activeProcessorCount)
```

## Troubleshooting

### App Crashes on Model Load

- **Cause**: Model too large for available RAM
- **Solution**: Use a smaller model or more aggressive quantization

### Slow Generation

- **Cause**: CPU fallback (Metal not working)
- **Solution**: Ensure Metal is enabled in build settings and running on physical device

### File Import Fails

- **Cause**: File permissions or iCloud sync issues
- **Solution**:
  - Check entitlements include file access
  - Ensure file is fully downloaded from iCloud
  - Try copying file to "On My iPhone" in Files app

### Build Errors

- **Missing llama.cpp files**: Run `./setup_llama.sh`
- **Metal shader errors**: Ensure `ggml-metal.metal` is in `Sources/llama/`
- **Linker errors**: Check that Metal framework is linked in build settings

## Development

### Project Structure

```
Geist/
├── GeistApp/                  # Xcode project
│   ├── GeistApp/              # App source files
│   │   ├── GeistApp.swift     # App entry point
│   │   ├── ContentView.swift  # Main UI
│   │   ├── LlamaState.swift   # Model state management
│   │   ├── Info.plist         # App configuration
│   │   └── GeistApp.entitlements
│   └── GeistApp.xcodeproj/    # Xcode project file
├── Sources/
│   ├── LlamaCpp/              # Swift-C++ bridge
│   │   ├── LlamaBridge.h      # C API header
│   │   └── LlamaBridge.cpp    # Bridge implementation
│   └── llama/                 # llama.cpp source (populated by setup)
├── Package.swift              # Swift Package Manager config
├── setup_llama.sh             # Setup script
└── README.md
```

### Adding Features

1. **New UI Elements**: Modify `ContentView.swift`
2. **Model Parameters**: Update `LlamaState.swift`
3. **Core Functionality**: Extend `LlamaBridge.cpp`

### Building for Release

1. Set build configuration to Release
2. Enable optimizations in build settings
3. Archive and distribute via App Store Connect or Ad Hoc

## License

Apache 2.0 - See [LICENSE](LICENSE) file

## Acknowledgments

- [llama.cpp](https://github.com/ggerganov/llama.cpp) - Core inference engine
- Apple Metal - GPU acceleration framework
- GGML - Efficient tensor operations library

## Contributing

Contributions are welcome! Please feel free to submit issues and pull requests.

### Areas for Contribution

- UI/UX improvements
- Additional model format support
- Performance optimizations
- Enhanced chat features (history, export, etc.)
- Model download/management within app

## Roadmap

- [ ] In-app model download
- [ ] Chat history persistence
- [ ] Multiple conversation threads
- [ ] Model performance benchmarking
- [ ] Voice input/output
- [ ] Share/export conversations
- [ ] System prompt customization
- [ ] Temperature/sampling parameter controls

## Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Check existing issues for solutions
- Review the llama.cpp documentation for model-specific questions

---

**Note**: This app is for educational and experimental purposes. LLM outputs can be unreliable or biased. Always verify important information from authoritative sources.
