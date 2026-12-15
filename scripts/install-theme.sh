#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
FCITX_CONFIG="$CONFIG_HOME/fcitx5"
THEME_ROOT="$DATA_HOME/fcitx5/themes"

if ! command -v fcitx5 >/dev/null 2>&1; then
    echo "错误：未找到 fcitx5。请先安装 fcitx5 和 fcitx5-chinese-addons。" >&2
    exit 1
fi

install -d "$FCITX_CONFIG/conf" "$THEME_ROOT"
cp -a "$ROOT/themes/WuWaPaper" "$THEME_ROOT/"

was_running=0
if fcitx5-remote --check >/dev/null 2>&1; then
    was_running=1
    fcitx5-remote -e >/dev/null 2>&1 || true
    for _ in $(seq 1 20); do
        pgrep -x fcitx5 >/dev/null || break
        sleep 0.25
    done
fi

backup_once() {
    local file="$1"
    if [ -f "$file" ] && [ ! -f "$file.wuwa-zani-backup" ]; then
        cp "$file" "$file.wuwa-zani-backup"
    fi
}

set_key() {
    local file="$1" key="$2" value="$3"
    touch "$file"
    if grep -q "^${key}=" "$file"; then
        sed -i "s|^${key}=.*|${key}=${value}|" "$file"
    else
        printf '%s=%s\n' "$key" "$value" >> "$file"
    fi
}

CLASSICUI="$FCITX_CONFIG/conf/classicui.conf"
PINYIN="$FCITX_CONFIG/conf/pinyin.conf"
backup_once "$CLASSICUI"
backup_once "$PINYIN"
set_key "$CLASSICUI" Theme WuWaPaper
set_key "$CLASSICUI" Font '"Sans 12"'
set_key "$CLASSICUI" 'Vertical Candidate List' False
set_key "$PINYIN" PageSize 7
set_key "$PINYIN" QuickPhraseKey ''
set_key "$PINYIN" PreeditCursorPositionAtBeginning False

if ! fcitx5 -d --replace >/dev/null 2>&1; then
    echo "主题已安装，但 fcitx5 启动失败，请检查日志。" >&2
    exit 1
fi

cat <<'EOF'
已安装并启用：鸣潮·赞妮手账（WuWaPaper）。

同时应用了以下拼音优化：
  - 每页 7 个候选词
  - 分号直接输入中文分号，不进入快速输入
  - 预编辑光标跟随输入

仅安装主题时，候选框可能因人物悬浮留白而离光标较远。
要消除该距离且避免闪烁，请继续编译并安装 patches/ 中的定位补丁。
EOF
