# tiny_deps
Contains scripts (adapted from iPlug2) for building Skia.

Requirements:
- Python 3
- Ninja
- LLVM in `C:\Program Files\` (Windows)

## macOS
1. `./download-skia.sh`
2. `./build-skia-macos.sh`
3. Check everything with `cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug` and `cmake --build build`
4. From tinyplug, set `-DTINY_DEPS_PATH=path/to/here` when setting up the build.

## Windows
From Git Bash
1. `./download-skia.sh`
2. `./build-skia-win.sh Debug|Release x64|Win32`
3. Check everything with `cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug` and `cmake --build build`
4. From tinyplug, set `-DTINY_DEPS_PATH=path/to/here` when setting up the build.