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

RAYLIB_VERSION="${RAYLIB_VERSION:-5.5}"
DEST="${PKG_DIR}/.opt/raylib"
if [ ! -f "$DEST/include/raylib.h" ] && [ ! -f "/usr/include/raylib.h" ] && [ ! -f "/opt/homebrew/include/raylib.h" ]; then
    if [ "$UNAME_S" = "Darwin" ]; then
        URL="https://github.com/raysan5/raylib/releases/download/${RAYLIB_VERSION}/raylib-${RAYLIB_VERSION}_macos.tar.gz"
    else
        URL="https://github.com/raysan5/raylib/releases/download/${RAYLIB_VERSION}/raylib-${RAYLIB_VERSION}_linux_amd64.tar.gz"
    fi
    echo "[raylib] Downloading raylib ${RAYLIB_VERSION}..."
    TMP_TGZ="$(mktemp /tmp/raylib-XXXXXX.tar.gz)"
    trap 'rm -f "$TMP_TGZ"' EXIT
    curl -fL "$URL" -o "$TMP_TGZ"
    mkdir -p "$DEST"
    tar -xzf "$TMP_TGZ" --strip-components=1 -C "$DEST"
fi
if [ -f "$DEST/include/raylib.h" ]; then
    RL_INC="-isystem ${DEST}/include"
    RL_LD="-L${DEST}/lib -Wl,-rpath,${DEST}/lib -lraylib"
elif [ -f "/opt/homebrew/include/raylib.h" ]; then
    RL_INC="-isystem /opt/homebrew/include"
    RL_LD="-L/opt/homebrew/lib -Wl,-rpath,/opt/homebrew/lib -lraylib"
else
    RL_INC=""
    RL_LD="-lraylib"
fi
EXTRA=$([ "$UNAME_S" = "Darwin" ] && echo "-framework OpenGL -framework Cocoa -framework IOKit -framework CoreVideo" || echo "-lm -ldl -lpthread")
echo "[raylib] Compiling build/liblitorch_raylib.so..."
# shellcheck disable=SC2086
"$CXX" $CXXFLAGS $SHARED_FLAGS $CORE_INC $TORCH_INC $RL_INC native/raylib_ext.cpp $TORCH_LD $TORCH_LIBS $RL_LD $EXTRA -o build/liblitorch_raylib.so
