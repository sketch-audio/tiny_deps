#!/usr/bin/env bash
set -e

INCLUDE_AAX=false
for arg in "$@"; do
    case "$arg" in
        --include-aax)
            INCLUDE_AAX=true
            ;;
        *)
            echo "Unknown argument: $arg" >&2
            exit 1
            ;;
    esac
done

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THIRD_PARTY_DIR="$HERE/third_party"
PREBUILT_DIR="$HERE/prebuilt"
mkdir -p "$THIRD_PARTY_DIR"
mkdir -p "$PREBUILT_DIR"

AAX_SDK_VERSION="2.9.0"
AU_SDK_VERSION="1.3.0"
CLAP_SDK_VERSION="1.2.7"
VST3_SDK_TAG="v3.8.0_build_66"

# --- Download AAX SDK ---
if [ "$INCLUDE_AAX" = true ]; then
    AAX_SDK_VERSION_SUFFIX=$(echo "$AAX_SDK_VERSION" | tr '.' '-')
    AAX_ZIP_NAME="aax-sdk-$AAX_SDK_VERSION_SUFFIX"
    AAX_SDK_URL="https://cdn.avid.com/aax-toolkit/$AAX_ZIP_NAME.zip"
    AAX_SDK_DIR="$THIRD_PARTY_DIR/aax-sdk"

    if [ -d "$AAX_SDK_DIR" ]; then
        echo "-- Directory '$AAX_SDK_DIR' already exists. Skipping."
    else
        echo "-- Downloading AAX SDK version $AAX_SDK_VERSION..."
        TMP_ZIP="$THIRD_PARTY_DIR/$AAX_ZIP_NAME.zip"
        curl -L -o "$TMP_ZIP" "$AAX_SDK_URL"
        unzip -q "$TMP_ZIP" -d "$THIRD_PARTY_DIR"
        rm "$TMP_ZIP"
        rm -rf "$AAX_SDK_DIR"
        mv "$THIRD_PARTY_DIR/$AAX_ZIP_NAME" "$AAX_SDK_DIR"
    fi

    # --- Build the AAX SDK ---
    if [[ "$OSTYPE" == "darwin"* ]]; then
        GENERATOR="Xcode"
        CMAKE_ARGS="-DCMAKE_OSX_ARCHITECTURES=arm64;x86_64 -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0"
        LIB_PREFIX="lib"
        LIB_SUFFIX=".a"
        MOVE_PDB=false
    elif [[ "$OSTYPE" == "msys"* || "$OSTYPE" == "cygwin"* ]]; then
        GENERATOR="Visual Studio 17 2022"
        MSVC_RUNTIME="MultiThreaded\$<\$<CONFIG:Debug>:Debug>" # Make sure we force the appropriate static CRT.
        CMAKE_ARGS="-DCMAKE_POLICY_DEFAULT_CMP0091=NEW -DCMAKE_MSVC_RUNTIME_LIBRARY=$MSVC_RUNTIME"
        LIB_PREFIX=""
        LIB_SUFFIX=".lib"
        MOVE_PDB=true
    else
        echo "Unsupported OS: $OSTYPE"
        exit 1
    fi
    echo "-- Building AAX SDK..."
    cd "$AAX_SDK_DIR"
    rm -rf build
    cmake -S . -B build -G "$GENERATOR" --preset=aaxlibrary $CMAKE_ARGS
    cmake --build build --config Debug
    cmake --build build --config Release
    PREBUILT_AAX_DIR="$PREBUILT_DIR/aax-sdk/Libs/AAXLibrary"
    mkdir -p "$PREBUILT_AAX_DIR/Debug"
    mkdir -p "$PREBUILT_AAX_DIR/Release"
    cp build/Libs/AAXLibrary/Debug/"$LIB_PREFIX"AAXLibrary"$LIB_SUFFIX" "$PREBUILT_AAX_DIR/Debug/"
    if [ "$MOVE_PDB" = true ]; then
        cp build/Libs/AAXLibrary/Debug/*.pdb "$PREBUILT_AAX_DIR/Debug/"
    fi
    cp build/Libs/AAXLibrary/Release/"$LIB_PREFIX"AAXLibrary"$LIB_SUFFIX" "$PREBUILT_AAX_DIR/Release/"
    cd "$HERE"
else
    echo "-- Skipping AAX SDK (pass --include-aax to include it)."
fi

# --- Download AU SDK (Mac Only) ---
AU_SDK_DIR="$THIRD_PARTY_DIR/AudioUnitSDK"
if [[ "$OSTYPE" == "darwin"* ]]; then
    if [ -d "$AU_SDK_DIR" ]; then
        echo "-- Directory '$AU_SDK_DIR' already exists. Skipping."
    else
        AU_SDK_TAG="AudioUnitSDK-$AU_SDK_VERSION"
        echo "-- Cloning AU SDK version $AU_SDK_VERSION..."
        git clone --depth 1 --branch "$AU_SDK_TAG" "https://github.com/apple/AudioUnitSDK.git" "$AU_SDK_DIR"
    fi
else
    echo "-- Skipping AU SDK (Not on macOS)"
fi

# -- Build the AU SDK (Mac Only) ---
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "-- Building Audio Unit SDK..."
    cd "$AU_SDK_DIR"
    # Build Debug
    xcodebuild -project AudioUnitSDK.xcodeproj \
            -target AudioUnitSDK \
            -configuration Debug \
            -sdk macosx \
            ENABLE_USER_SCRIPT_SANDBOXING=NO \
            CONFIGURATION_BUILD_DIR="$PREBUILT_DIR/AudioUnitSDK/Debug" \
            clean \
            build

    # Build Release
    xcodebuild -project AudioUnitSDK.xcodeproj \
            -target AudioUnitSDK \
            -configuration Release \
            -sdk macosx \
            ENABLE_USER_SCRIPT_SANDBOXING=NO \
            CONFIGURATION_BUILD_DIR="$PREBUILT_DIR/AudioUnitSDK/Release" \
            clean \
            build
    cd "$HERE"
else
    echo "-- Skipping AU SDK build (Not on macOS)"
fi

# --- Download CLAP SDK ---
CLAP_SDK_DIR="$THIRD_PARTY_DIR/clap"
CLAP_HELPERS_DIR="$THIRD_PARTY_DIR/clap-helpers"

if [ -d "$CLAP_SDK_DIR" ]; then
    echo "-- CLAP SDK already exists. Skipping."
else
    echo "-- Cloning CLAP SDK..."
    git clone --depth 1 --branch "$CLAP_SDK_VERSION" "https://github.com/free-audio/clap.git" "$CLAP_SDK_DIR"
    git clone --depth 1 "https://github.com/free-audio/clap-helpers.git" "$CLAP_HELPERS_DIR"
fi

# --- Download VST3 SDK ---
VST3_SDK_DIR="$THIRD_PARTY_DIR/vst3sdk"

if [ -d "$VST3_SDK_DIR" ]; then
    echo "-- VST3 SDK already exists. Skipping."
else
    echo "-- Cloning VST3 SDK..."
    git clone --recursive --depth 1 --branch "$VST3_SDK_TAG" "https://github.com/steinbergmedia/vst3sdk.git" "$VST3_SDK_DIR"
fi

echo "-- All dependencies handled!"