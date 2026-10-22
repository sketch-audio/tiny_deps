#!/bin/bash

# Skia for wasm32 (tinyplug's web format): CPU raster only. Uses the pinned emsdk below for Skia and, through
# tinyplug's `web` presets, for everything it links. One argument, tinyplug's TINY_WEB_VARIANT:
#   isolated     (default) shared memory (-pthread), into build/web/lib
#   nonisolated  no atomics, for a page without COOP / COEP, into build/web-nonisolated/lib
VARIANT="${1:-isolated}"
case "$VARIANT" in
  isolated) LIB_SUBDIR="web"; THREAD_CFLAGS='"-pthread", ' ;;
  nonisolated) LIB_SUBDIR="web-nonisolated"; THREAD_CFLAGS="" ;;
  *) echo "Usage: $0 [isolated|nonisolated]"; exit 1 ;;
esac
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$HERE/build"
SRC_DIR="$BUILD_DIR/src"

DEPOT_TOOLS_PATH="$BUILD_DIR/tmp/depot_tools"
EMSDK_DIR="$BUILD_DIR/tmp/emsdk"
EMSDK_VERSION="6.0.12" # One toolchain for Skia and tinyplug: every object in a module must agree.
SKIA_SRC_DIR="$SRC_DIR/skia"
TMP_DIR="$BUILD_DIR/tmp/skia"
WEB_LIB_DIR="$BUILD_DIR/$LIB_SUBDIR/lib"
OUT_NAME="${LIB_SUBDIR}_wasm32"

LIBS=(
  "libskia.a"
  "libskottie.a"
  "libskshaper.a"
  "libsksg.a"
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
  export PATH="$DEPOT_TOOLS_PATH:${PATH}"
}

# Our own emsdk, not Skia's third_party/externals/emsdk: `bin/activate-emsdk` pins that one to 3.1.44.
setup_emsdk() {
  if [ ! -d "$EMSDK_DIR" ]; then
    git clone 'https://github.com/emscripten-core/emsdk.git' "$EMSDK_DIR"
  fi
  "$EMSDK_DIR/emsdk" install "$EMSDK_VERSION" || exit 1
  "$EMSDK_DIR/emsdk" activate "$EMSDK_VERSION" || exit 1
}

sync_deps() {
  cd "$SKIA_SRC_DIR"
  echo "Syncing Deps..."
  python3 tools/git-sync-deps
}

generate_build_files() {
  local output_dir="$TMP_DIR/$OUT_NAME"

  ./bin/gn gen "$output_dir" --args="
    is_official_build = true
    is_component_build = false
    werror = false
    target_cpu = \"wasm\"
    skia_emsdk_dir = \"$EMSDK_DIR\"
    skia_use_system_libjpeg_turbo = false
    skia_use_system_libpng = false
    skia_use_system_zlib = false
    skia_use_system_expat = false
    skia_use_system_icu = false
    skia_use_system_harfbuzz = false
    skia_use_system_freetype2 = false
    skia_use_libwebp_decode = false
    skia_use_libwebp_encode = false
    skia_use_xps = false
    skia_use_dng_sdk = false
    skia_use_piex = false
    skia_use_lua = false
    skia_use_fontconfig = false
    skia_use_freetype = true
    skia_enable_fontmgr_custom_empty = true
    skia_use_expat = true
    skia_use_icu = false
    skia_use_libgrapheme = true
    skia_enable_skottie = true
    skia_enable_svg = true
    skia_enable_pdf = false
    skia_enable_skparagraph = true
    skia_enable_skunicode = true
    skia_enable_ganesh = false
    skia_enable_graphite = false
    skia_use_gl = false
    skia_use_webgl = false
    skia_use_dawn = false
    skia_use_webgpu = false
    skia_use_angle = false
    skia_use_vulkan = false
    skia_use_metal = false
    extra_cflags = [${THREAD_CFLAGS}\"-msimd128\", \"-sSUPPORT_LONGJMP=wasm\"] # longjmp as wasm EH, as tinyplug links -fwasm-exceptions.
    extra_cflags_c = [\"-Wno-error\"]
    extra_ldflags = [\"-sNODERAWFS=1\", \"-sEXIT_RUNTIME=1\", \"-sALLOW_MEMORY_GROWTH=1\"] # Build-time generators (libgrapheme) run under Node and read real files.
  "
}

build_skia() {
  local output_dir="$TMP_DIR/$OUT_NAME"

  local targets=()
  for lib in "${LIBS[@]}"; do
    local name="${lib#lib}"
    targets+=("${name%.a}")
  done

  ./bin/fetch-ninja # Skia's pinned ninja, as CanvasKit's compile.sh does.
  third_party/ninja/ninja -C "$output_dir" "${targets[@]}"
  if [ $? -ne 0 ]; then
    echo "Error: Build failed for wasm32"
    exit 1
  fi
}

move_libs() {
  local src_dir="$TMP_DIR/$OUT_NAME"

  mkdir -p "$WEB_LIB_DIR"
  for lib in "${LIBS[@]}"; do
    if [ -f "$src_dir/$lib" ]; then
      mv "$src_dir/$lib" "$WEB_LIB_DIR"
      echo "Moved $lib to $WEB_LIB_DIR"
    else
      echo "Warning: $lib not found in $src_dir"
    fi
  done
}

main() {
  setup_depot_tools
  setup_emsdk
  sync_deps

  generate_build_files
  build_skia
  move_libs

  echo "Build completed successfully"
}

main
