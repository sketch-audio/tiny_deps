# tiny_deps
Contains scripts for setting up your development environment for tinyplug.

- Downloads and sets up the various plug-in format SDKs.
    - AAX SDK (opt-in)
    - AudioUnitSDK (v2)
    - CLAP SDK (clap and clap-helpers)
    - VST3 SDK
- Downloads and builds Skia (build scripts adapted from iPlug2).

Requirements:
- Git Bash (Windows)
- Python 3
- Ninja
- LLVM in `C:\Program Files\` (Windows)

## All platforms
- Download and set up the plug-in SDKs with `./setup.sh`. (Use Git Bash on Windows.)
    - To include the AAX SDK, pass `--include-aax`.
- Download and build Skia (see platform instructions).
- From tinyplug, set `-DTINY_DEPS_PATH=path/to/here` when setting up the build.

## Building Skia

### macOS
1. `./download-skia.sh`
2. `./build-skia-mac.sh` (builds universal binaries)

### iOS
1. `./download-skia.sh`
2. `./build-skia-ios.sh arm64`

### Windows
1. From Git Bash `./download-skia.sh`
2. From Git Bash `./build-skia-win.sh Debug|Release x64|Win32`

## Licensing
You are responsible for complying with the licenses of the respective SDKs.
- AAX SDK: https://developer.avid.com/aax/
- AudioUnitSDK: https://github.com/apple/AudioUnitSDK
- CLAP: https://github.com/free-audio/clap
- Skia: https://github.com/google/skia
- VST3 SDK: https://github.com/steinbergmedia/vst3sdk

Skia build scripts adapted from iPlug 2 (https://github.com/iPlug2/iPlug2). See [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md) for the full iPlug 2 license notice.
