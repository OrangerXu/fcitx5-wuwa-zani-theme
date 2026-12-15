#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_ROOT="${BUILD_ROOT:-$ROOT/build}"
BUILT="$BUILD_ROOT/cmake-build/src/ui/classic/libclassicui.so"
TARGET_DIR="${FCITX5_ADDON_DIR:-/usr/lib/x86_64-linux-gnu/fcitx5}"
TARGET="$TARGET_DIR/libclassicui.so"
BACKUP="$TARGET.upstream-5.1.7"

if [ "${EUID:-$(id -u)}" -ne 0 ]; then
    echo "请使用 sudo 运行：sudo $0" >&2
    exit 1
fi
if ! fcitx5 --version 2>/dev/null | head -n 1 | grep -q '^5\.1\.7$'; then
    echo "错误：此预编译补丁仅验证过 Fcitx5 5.1.7，当前版本为：$(fcitx5 --version 2>/dev/null || echo unknown)" >&2
    exit 1
fi
if [ ! -f "$BUILT" ]; then
    echo "错误：未找到编译产物 $BUILT。请先运行 scripts/build-position-patch.sh。" >&2
    exit 1
fi
if [ ! -f "$TARGET" ]; then
    echo "错误：未找到 $TARGET。可通过 FCITX5_ADDON_DIR 指定正确目录。" >&2
    exit 1
fi
if [ ! -f "$BACKUP" ]; then
    cp -a "$TARGET" "$BACKUP"
fi
install -m 0755 "$BUILT" "$TARGET"

cat <<EOF
已安装定位修正版 classicui，原始库备份在：
  $BACKUP

请用当前桌面用户重新启动 Fcitx5：
  fcitx5-remote -e 2>/dev/null || true
  fcitx5 -d --replace
EOF
