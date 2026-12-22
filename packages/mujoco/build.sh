#!/usr/bin/env bash
set -euo pipefail
PKG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PKG_DIR"
mkdir -p build

LITORCH_ROOT="${LITORCH_ROOT:-$(cd "$PKG_DIR/../.." && pwd)}"
LITORCH_INCLUDE_DIR="${LITORCH_INCLUDE_DIR:-$LITORCH_ROOT/include}"
LITORCH_SRC_DIR="${LITORCH_SRC_DIR:-$LITORCH_ROOT/src}"
LITORCH_TORCH_PREFIX="${LITORCH_TORCH_PREFIX:-}"
LITORCH_CXX_STD="${LITORCH_CXX_STD:-c++20}"
LITORCH_CXX11_ABI="${LITORCH_CXX11_ABI:-1}"

UNAME_S="$(uname -s)"
CXX="${CXX:-$([ "$UNAME_S" = "Darwin" ] && echo clang++ || echo g++)}"
if [ "$UNAME_S" = "Darwin" ]; then
    SHARED_FLAGS="-dynamiclib -undefined dynamic_lookup"
    TORCH_RPATH="-Wl,-rpath,$LITORCH_TORCH_PREFIX/lib"
else
    SHARED_FLAGS="-shared"
    TORCH_RPATH="-Wl,-rpath,$LITORCH_TORCH_PREFIX/lib"
fi

CXXFLAGS="-std=${LITORCH_CXX_STD} -O3 -fPIC -D_GLIBCXX_USE_CXX11_ABI=${LITORCH_CXX11_ABI}"
CORE_INC="-I${LITORCH_SRC_DIR} -I${LITORCH_INCLUDE_DIR}"
TORCH_INC=""
TORCH_LD=""
TORCH_LIBS=""
if [ -n "$LITORCH_TORCH_PREFIX" ] && [ -d "$LITORCH_TORCH_PREFIX/include" ]; then
    TORCH_INC="-isystem ${LITORCH_TORCH_PREFIX}/include -isystem ${LITORCH_TORCH_PREFIX}/include/torch/csrc/api/include"
    TORCH_LD="-L${LITORCH_TORCH_PREFIX}/lib ${TORCH_RPATH}"
    TORCH_LIBS="-ltorch -ltorch_cpu -lc10"
fi

MUJOCO_VERSION="${MUJOCO_VERSION:-4.1.0}"
DEST="${PKG_DIR}/.opt/mujoco"
if [ ! -f "$DEST/include/mujoco/mujoco.h" ] && [ ! -d "$DEST/mujoco.framework" ] && [ ! -f "/usr/include/mujoco/mujoco.h" ]; then
    echo "[mujoco] Downloading official MuJoCo ${MUJOCO_VERSION} C SDK (${UNAME_S})..."
    mkdir -p "$DEST"
    if [ "$UNAME_S" = "Darwin" ]; then
        URL="https://github.com/google-deepmind/mujoco/releases/download/${MUJOCO_VERSION}/mujoco-${MUJOCO_VERSION}-macos-universal2.dmg"
        TMP_DMG="$(mktemp /tmp/mujoco-XXXXXX.dmg)"
        MNT_DIR="$(mktemp -d /tmp/mujoco-mnt-XXXXXX)"
        trap 'hdiutil detach "$MNT_DIR" -quiet 2>/dev/null || true; rmdir "$MNT_DIR" 2>/dev/null || true; rm -f "$TMP_DMG"' EXIT
        curl -fL "$URL" -o "$TMP_DMG"
        hdiutil attach "$TMP_DMG" -mountpoint "$MNT_DIR" -nobrowse -quiet
        cp -R "$MNT_DIR/mujoco.framework" "$DEST/"
    else
        ARCH="$(uname -m)"
        URL="https://github.com/google-deepmind/mujoco/releases/download/${MUJOCO_VERSION}/mujoco-${MUJOCO_VERSION}-linux-${ARCH}.tar.gz"
        TMP_TGZ="$(mktemp /tmp/mujoco-XXXXXX.tar.gz)"
        trap 'rm -f "$TMP_TGZ"' EXIT
        curl -fL "$URL" -o "$TMP_TGZ"
        tar -xzf "$TMP_TGZ" --strip-components=1 -C "$DEST"
    fi
fi
if [ -d "$DEST/mujoco.framework" ]; then
    MJ_INC="-F${DEST} -isystem ${DEST}/mujoco.framework/Headers"
    MJ_LD="-F${DEST} -Wl,-rpath,${DEST} -framework mujoco"
elif [ -f "$DEST/include/mujoco/mujoco.h" ]; then
    MJ_INC="-isystem ${DEST}/include"
    MJ_LD="-L${DEST}/lib -Wl,-rpath,${DEST}/lib -lmujoco"
else
    MJ_INC=""
    MJ_LD="-lmujoco"
fi
echo "[mujoco] Compiling build/liblitorch_mujoco.so..."
# shellcheck disable=SC2086
"$CXX" $CXXFLAGS $SHARED_FLAGS $CORE_INC $TORCH_INC $MJ_INC native/mujoco_ext.cpp $TORCH_LD $TORCH_LIBS $MJ_LD -o build/liblitorch_mujoco.so
