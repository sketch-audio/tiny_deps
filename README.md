# tiny_deps
Contains scripts (adapted from iPlug2) for building Skia.

Requirements:
- Python 3
- Ninja (macOS: brew install ninja)

## macOS
1. `./download-skia.sh`
2. `./build-skia-macos.sh`
3. From tinyplug, set `-DTINY_DEPS_PATH=path/to/here` when setting up the build.

## Windows
1. `./download-skia.sh` (from Git Bash)
2. ...