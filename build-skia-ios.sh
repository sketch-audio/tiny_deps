#!/bin/bash

# Adapted from iPlug 2 (https://github.com/iPlug2/iPlug2).
# Modified by Ryan Robinson for tiny_deps. This is not the original software.
# Original license: iPlug 2 (zlib-style), see THIRD_PARTY_LICENSES.md.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" # GPT
BUILD_DIR="$HERE/build"
SRC_DIR="$BUILD_DIR/src"

DEPOT_TOOLS_PATH="$BUILD_DIR/tmp/depot_tools"
SKIA_SRC_DIR="$SRC_DIR/skia"
TMP_DIR="$BUILD_DIR/tmp/skia"
IOS_LIB_DIR="$BUILD_DIR/ios/lib"
IOS_SIM_LIB_DIR="$BUILD_DIR/ios_sim/lib"
MIN_IOS_VERSION="14"

ERROR_MSG="Usage: $0 [-simulator] <arm64|x86_64>
Options:
  -simulator    Build for iOS simulator
Arguments:
  Architecture: arm64 or x86_64"

LIBS=(
  "libskia.a"
  "libskottie.a"
  "libsksg.a"
  "libskshaper.a"
  "libskparagraph.a"
  "libskunicode_core.a"
  "libskunicode_libgrapheme.a"
  "libsvg.a"
  "libpathops.a"
)

setup_depot_tools() {
  if [ ! -d "$DEPOT_TOOLS_PATH" ]; then
    git clone 'https://chromium.googlesource.com/chromium/tools/depot_tools.git' "$DEPOT_TOOLS_PATH"
  fi
  export PATH="${PWD}/$DEPOT_TOOLS_PATH:${PATH}"
}

sync_deps() {
  cd "$SKIA_SRC_DIR"
  echo "Syncing Deps..."
  python3 tools/git-sync-deps
}

generate_build_files() {
  local arch=$1
  local cpu_type=$2
  local is_simulator=$3
  local output_dir="$TMP_DIR/$arch"

  local simulator_arg=""
  local min_version_flag="-miphoneos-version-min=$MIN_IOS_VERSION"
  
  if [ "$is_simulator" = true ]; then
    simulator_arg="ios_use_simulator = true"
    min_version_flag="-mios-simulator-version-min=$MIN_IOS_VERSION"
  fi

  ./bin/gn gen "$output_dir" --args="
    is_official_build = true
    skia_use_system_libjpeg_turbo = false
    skia_use_system_libpng = false
    skia_use_system_zlib = false
    skia_use_system_expat = false
    skia_use_system_icu = false
    skia_use_system_harfbuzz = false
    skia_use_libwebp_decode = false
    skia_use_libwebp_encode = false
    skia_use_xps = false
    skia_use_dng_sdk = false
    skia_use_expat = true
    skia_use_metal = true
    skia_use_icu = false
    skia_use_libgrapheme = true
    skia_enable_svg = true
    skia_enable_skottie = true
    skia_enable_pdf = false
    skia_enable_gpu = true
    skia_enable_skparagraph = true
    skia_ios_use_signing = false
    cc = \"clang\"
    cxx = \"clang++\"
    target_os = \"ios\"
    target_cpu = \"$cpu_type\"
    extra_cflags = [\"$min_version_flag\", \"-I../../../src/skia/third_party/externals/expat/lib\"]
    extra_cflags_c = [\"-Wno-error\"]
    $simulator_arg
  "
}

build_skia() {
  local arch=$1
  local output_dir="$TMP_DIR/$arch"
  
  ninja -C "$output_dir"
  
  if [ $? -ne 0 ]; then
    echo "Error: Build failed for $arch"
    exit 1
  fi
}

move_libs() {
  local arch=$1
  local is_simulator=$2
  local src_dir="$TMP_DIR/$arch"
  local dest_dir
  
  if [ "$is_simulator" = true ]; then
    dest_dir="$IOS_SIM_LIB_DIR/$arch"
  else
    dest_dir="$IOS_LIB_DIR/$arch"
  fi
  
  mkdir -p "$dest_dir"
  
  for lib in "${LIBS[@]}"; do
    if [ -f "$src_dir/$lib" ]; then
      mv "$src_dir/$lib" "$dest_dir"
      echo "Moved $lib to $dest_dir"
    else
      echo "Warning: $lib not found in $src_dir"
    fi
  done
}

main() {
  local is_simulator=false
  
  # Parse command line options
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -simulator)
        is_simulator=true
        shift
        ;;
      arm64|x86_64)
        ARCH="$1"
        case "$1" in
          "x86_64") CPU_TYPE="x64" ;;
          "arm64") CPU_TYPE="arm64" ;;
        esac
        shift
        ;;
      *)
        echo "$ERROR_MSG"
        exit 1
        ;;
    esac
  done

  # Verify we got an architecture
  if [ -z "$ARCH" ]; then
    echo "$ERROR_MSG"
    exit 1
  fi

  setup_depot_tools
  sync_deps
  generate_build_files "$ARCH" "$CPU_TYPE" "$is_simulator"
  build_skia "$ARCH"
  move_libs "$ARCH" "$is_simulator"

  if [ "$is_simulator" = true ]; then
    echo "Build completed successfully for $ARCH (iOS Simulator)"
  else
    echo "Build completed successfully for $ARCH (iOS Device)"
  fi
}

main "$@"