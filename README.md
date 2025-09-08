# tiny_deps
Contains scripts (adapted from iPlug2) for building Skia.

Requirements:
- Python 3
- Ninja
- LLVM in `C:\Program Files\` (Windows)

## macOS
1. `./download-skia.sh`
2. `./build-skia-macos.sh` (builds universal binaries)
3. Check everything with `cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug` and `cmake --build build`
4. From tinyplug, set `-DTINY_DEPS_PATH=path/to/here` when setting up the build.

### For iOS
1. `./build-skia-ios.sh arm64` (TODO: - check simulator?)

## Windows
1. From Git Bash `./download-skia.sh`
2. From Git Bash `./build-skia-win.sh Debug|Release x64|Win32`
3. Check everything with `cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug` and `cmake --build build`
4. From tinyplug, set `-DTINY_DEPS_PATH=path/to/here` when setting up the build.