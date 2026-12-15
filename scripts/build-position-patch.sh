#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="5.1.7"
BUILD_ROOT="${BUILD_ROOT:-$ROOT/build}"
ARCHIVE="$BUILD_ROOT/fcitx5-$VERSION.tar.gz"
SOURCE="$BUILD_ROOT/fcitx5-$VERSION"
CMAKE_BUILD="$BUILD_ROOT/cmake-build"
URL="https://codeload.github.com/fcitx/fcitx5/tar.gz/refs/tags/$VERSION"
SHA256="01f76b523401e877da21766eb2c72605bc098e5f738474dd66beb6e4f8678a5a"

for command_name in cmake ninja curl tar patch sha256sum; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "错误：缺少命令 $command_name。请先安装 README.md 中的编译依赖。" >&2
        exit 1
    fi
done

mkdir -p "$BUILD_ROOT"
if [ ! -f "$ARCHIVE" ] || ! printf '%s  %s\n' "$SHA256" "$ARCHIVE" | sha256sum -c - >/dev/null 2>&1; then
    curl -fL --retry 3 -o "$ARCHIVE.part" "$URL"
    mv "$ARCHIVE.part" "$ARCHIVE"
fi
printf '%s  %s\n' "$SHA256" "$ARCHIVE" | sha256sum -c -

if [ ! -d "$SOURCE" ]; then
    tar -xzf "$ARCHIVE" -C "$BUILD_ROOT"
fi
if ! grep -q 'positionOffsetY' "$SOURCE/src/ui/classic/theme.h"; then
    patch -d "$SOURCE" -p1 --forward < "$ROOT/patches/fcitx5-5.1.7-position-offset.patch"
fi

cmake -S "$SOURCE" -B "$CMAKE_BUILD" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_SKIP_RPATH=ON \
    -DENABLE_TEST=Off \
    -DENABLE_WAYLAND=Off \
    -DENABLE_ENCHANT=Off \
    -DENABLE_DOC=Off
cmake --build "$CMAKE_BUILD" --target classicui

printf '\n编译完成：%s\n' "$CMAKE_BUILD/src/ui/classic/libclassicui.so"
printf '下一步：sudo %s/scripts/install-position-patch.sh\n' "$ROOT"
