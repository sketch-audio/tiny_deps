#!/usr/bin/env bash

# Adapted from iPlug 2 (https://github.com/iPlug2/iPlug2).
# Modified by Ryan Robinson for tiny_deps. This is not the original software.
# Original license: iPlug 2 (zlib-style), see THIRD_PARTY_LICENSES.md.

set -e

SKIA_REPO="https://github.com/google/skia.git"
SKIA_MILESTONE=chrome/m139 # See: https://github.com/google/skia/branches

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" # GPT
BUILD_DIR="$HERE/build"
SRC_DIR="$BUILD_DIR/src"
mkdir -p "$BUILD_DIR"
mkdir -p "$SRC_DIR"

SKIA_DIR="$SRC_DIR/skia"
if [ -d "$SKIA_DIR" ]; then
  echo "-- Directory '$SKIA_DIR' already exists. Remove it to re-download."
  exit 1
fi

git clone --depth 1 --branch "$SKIA_MILESTONE" "$SKIA_REPO" "$SKIA_DIR"
echo "-- Skia source downloaded to '$SKIA_DIR' (milestone: $SKIA_MILESTONE)."