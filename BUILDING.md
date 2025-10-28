# Building Geist

Detailed build instructions and configuration guide.

## Build System

Geist uses:
- **Xcode Build System** for the iOS app
- **Swift Package Manager** for dependency management
- **C++17** for llama.cpp integration
- **Metal Shading Language** for GPU acceleration

## Build Configurations

### Debug

Optimizations disabled, debug symbols included.

```bash
# Build from command line
xcodebuild -project GeistApp/GeistApp.xcodeproj \
           -scheme GeistApp \
           -configuration Debug \
           -destination 'platform=iOS,name=Your iPhone'
```

### Release

Full optimizations enabled, debug symbols stripped.

```bash
# Build from command line
xcodebuild -project GeistApp/GeistApp.xcodeproj \
           -scheme GeistApp \
           -configuration Release \
           -destination 'platform=iOS,name=Your iPhone'
```

## Build Flags

### Metal Acceleration

```
GGML_USE_METAL=1
GGML_METAL_NDEBUG=1
```

These flags are set in:
- `Package.swift` for SPM targets
- `project.pbxproj` in `GCC_PREPROCESSOR_DEFINITIONS`

### Optimization Levels

**Debug**: `-O0` (no optimization)
**Release**: `-O3` (maximum optimization)

Swift optimization levels are configured automatically per build configuration.

## Compiler Settings

### C/C++ Standard

- **C**: GNU C17 (`gnu17`)
- **C++**: GNU C++20 (`gnu++20`)
- **Objective-C**: ARC enabled

Set in `project.pbxproj`:
```
CLANG_CXX_LANGUAGE_STANDARD = "gnu++20"
GCC_C_LANGUAGE_STANDARD = gnu17
```

### Frameworks

Required frameworks (auto-linked):
- Foundation
- Metal
- MetalKit
- Accelerate
- SwiftUI
- UniformTypeIdentifiers

## Code Signing

### Development

For testing on your own device:

1. Select your Apple ID in Xcode preferences
2. In project settings, choose "Automatically manage signing"
3. Select your Personal Team
4. Xcode generates a development certificate

### Distribution

For TestFlight or App Store:

1. Enroll in Apple Developer Program ($99/year)
2. Create an App Store distribution certificate
3. Create an App ID: `com.schneewolflabs.GeistApp`
4. Create a provisioning profile
5. In Xcode, select "Manual Signing"
6. Choose your distribution certificate and profile

## Build Targets

### GeistApp (iOS App)

- **Product**: GeistApp.app
- **Type**: Application
- **Platform**: iOS 16.0+
- **Devices**: iPhone, iPad

### LlamaCpp (Framework - Optional)

Can be built as a standalone framework for use in other projects:

```bash
swift build -c release
```

## Build Process

### 1. Preprocessing

- Process Info.plist
- Generate app icons (if provided)
- Copy resources (Metal shaders)

### 2. Compilation

**Swift Files**:
```
GeistApp.swift → .o
ContentView.swift → .o
LlamaState.swift → .o
```

**C++ Bridge**:
```
LlamaBridge.cpp → .o
```

**llama.cpp Core** (if source files present):
```
ggml.c → .o
ggml-metal.m → .o
llama.cpp → .o
(etc.)
```

### 3. Linking

Links all object files with frameworks:
```
*.o + Frameworks → GeistApp.app
```

### 4. Code Signing

Signs the app bundle with your certificate.

### 5. Packaging

Creates the final .app bundle with:
- Executable
- Resources
- Metal shaders
- Info.plist
- Entitlements

## Build Times

Approximate build times (M1 MacBook Pro):

| Configuration | Clean Build | Incremental |
|---------------|-------------|-------------|
| Debug         | 45-60s      | 5-10s       |
| Release       | 60-90s      | 10-15s      |

*First build includes llama.cpp compilation (~30s extra)*

## Optimization Tips

### Faster Builds

1. **Use Debug configuration** during development
2. **Enable Parallel Build** in Xcode settings
3. **Disable Indexing** if needed (may slow code completion)
4. **Use Incremental Builds** - don't clean unless necessary

### Smaller Binary

1. **Strip Debug Symbols** (Release mode does this)
2. **Enable Dead Code Stripping**
3. **Use Link-Time Optimization** (LTO)
4. **Aggressive Size Optimization** (-Os instead of -O3)

Add to Release configuration:
```
DEAD_CODE_STRIPPING = YES
LLVM_LTO = YES
GCC_OPTIMIZATION_LEVEL = s
```

## Troubleshooting

### Build Fails: "Cannot find llama.h"

**Cause**: llama.cpp source files not present

**Solution**:
```bash
./setup_llama.sh
```

### Build Fails: "Metal shader compilation error"

**Cause**: `ggml-metal.metal` missing or corrupted

**Solution**:
```bash
cd llama.cpp
cp ggml-metal.metal ../Sources/llama/
```

### Build Succeeds but App Crashes

**Cause**: Model file too large, Metal not working, or simulator issues

**Solution**:
- Build and run on a physical device (not simulator)
- Use a smaller model for testing
- Check Xcode console for specific error messages

### Linker Error: "Undefined symbols for Metal framework"

**Cause**: Metal framework not linked

**Solution**:
1. Select project in Xcode
2. Select GeistApp target
3. Go to "Build Phases" > "Link Binary With Libraries"
4. Add Metal.framework and MetalKit.framework

### Code Signing Error

**Cause**: No valid signing identity

**Solution**:
1. Xcode > Preferences > Accounts
2. Add your Apple ID
3. Download Manual Profiles
4. Select your team in project settings

## CI/CD

### GitHub Actions Example

```yaml
name: Build iOS App

on: [push, pull_request]

jobs:
  build:
    runs-on: macos-13
    steps:
      - uses: actions/checkout@v3

      - name: Setup llama.cpp
        run: ./setup_llama.sh

      - name: Build
        run: |
          xcodebuild -project GeistApp/GeistApp.xcodeproj \
                     -scheme GeistApp \
                     -configuration Release \
                     -sdk iphoneos \
                     CODE_SIGNING_ALLOWED=NO
```

## Advanced Configuration

### Custom Build Locations

```bash
# Set custom derived data location
xcodebuild -derivedDataPath ./build ...
```

### Build for Testing

```bash
xcodebuild build-for-testing \
           -project GeistApp/GeistApp.xcodeproj \
           -scheme GeistApp \
           -destination 'platform=iOS Simulator,name=iPhone 15'
```

### Archive for Distribution

```bash
xcodebuild archive \
           -project GeistApp/GeistApp.xcodeproj \
           -scheme GeistApp \
           -archivePath ./build/GeistApp.xcarchive
```

### Export IPA

```bash
xcodebuild -exportArchive \
           -archivePath ./build/GeistApp.xcarchive \
           -exportPath ./build \
           -exportOptionsPlist ExportOptions.plist
```

## Performance Profiling

### Build with Instruments

1. Product > Profile (⌘I)
2. Choose template (Time Profiler, Allocations, etc.)
3. Profile on physical device for accurate results

### Metal Debugging

1. Edit scheme > Run > Options
2. Enable "Metal API Validation"
3. Enable "GPU Frame Capture"
4. Run and capture frame in Xcode debugger

## Resources

- [Xcode Build Settings Reference](https://developer.apple.com/documentation/xcode/build-settings-reference)
- [Metal Programming Guide](https://developer.apple.com/metal/)
- [Swift Package Manager](https://swift.org/package-manager/)
- [llama.cpp Documentation](https://github.com/ggerganov/llama.cpp)
