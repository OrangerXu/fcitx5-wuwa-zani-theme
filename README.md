# 鸣潮·赞妮手账

> 《鸣潮》角色 **赞妮（Zani）相关的非官方二创输入法皮肤**，运行在 **Linux / Fcitx5** 上。

这是一个 Fcitx5 主题与配套优化项目，不是独立输入法引擎。默认搭配 Fcitx5 拼音使用，包含完整的候选框皮肤、拼音体验优化，以及用于消除悬浮角色留白所造成定位偏移的补丁。

**本项目与库洛游戏没有隶属、合作或官方授权关系。赞妮及《鸣潮》相关素材权利归原权利人所有。** 详细说明见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 效果预览

以下图片由仓库内的主题资源生成，不包含用户桌面或私人信息。

![普通位置效果](docs/images/normal.png)

靠近屏幕底部时，候选框会向上弹出：

![底部向上弹出效果](docs/images/bottom.png)

## 特性

- Q 版赞妮悬浮在候选框右上方，保持透明背景，不遮挡候选文字。
- 白纸卡片、细黑圆角边框、轻阴影与淡红选中效果。
- 每页 7 个候选词，横向排列。
- 分号直接输入中文分号 `；`，不再误入快速输入模式。
- 预编辑光标随输入移动。
- 候选框位置在 Fcitx5 内部一次计算完成，避免外部移动窗口造成的闪烁。
- 靠近屏幕底边时正确向上弹出。
- 其他主题的默认偏移为 0，不受定位补丁影响。

## 环境要求

- Linux 桌面环境
- Fcitx5 与 `fcitx5-chinese-addons`（拼音）
- 主题本身可用于 X11 / Wayland
- **定位补丁当前仅支持 X11，且仅验证过 Ubuntu 24.04 上的 Fcitx5 5.1.7**

## 快速安装主题

```bash
git clone https://github.com/OrangerXu/fcitx5-wuwa-zani-theme.git
cd fcitx5-wuwa-zani-theme
./scripts/install-theme.sh
```

安装脚本会：

1. 将主题复制到 `~/.local/share/fcitx5/themes/WuWaPaper`。
2. 启用主题并设置 12 号字体、横向候选框。
3. 应用 7 个候选词、分号直接输入、预编辑光标跟随等拼音优化。
4. 在修改配置前保留备份，并重新启动 Fcitx5。

只安装主题即可使用皮肤；如果不安装下面的定位补丁，候选框可能因人物上方的透明留白而离光标较远。

## 安装无闪烁定位补丁

### 1. 安装编译依赖

Ubuntu / Debian 可执行：

```bash
sudo apt install \
  git curl patch build-essential cmake ninja-build extra-cmake-modules \
  gettext pkg-config libfmt-dev libfcitx5core-dev libfcitx5utils-dev \
  libpango1.0-dev libcairo2-dev libgdk-pixbuf-2.0-dev libglib2.0-dev \
  libdbus-1-dev libuv1-dev libexpat1-dev libjson-c-dev \
  libxcb1-dev libxcb-util-dev libxcb-ewmh-dev libxcb-icccm4-dev \
  libxcb-keysyms1-dev libxcb-xkb-dev libxcb-xfixes0-dev \
  libxcb-shape0-dev libxcb-xinerama0-dev libxcb-randr0-dev \
  libxcb-imdkit-dev libxkbfile-dev libxkbcommon-dev \
  libxkbcommon-x11-dev iso-codes xkb-data
```

### 2. 从上游源码编译

```bash
./scripts/build-position-patch.sh
```

脚本会下载固定版本的 Fcitx5 5.1.7 源码、校验 SHA-256、应用补丁，并只编译 `classicui` 模块。仓库不提交预编译二进制文件。

### 3. 安装并重启

```bash
sudo ./scripts/install-position-patch.sh
fcitx5-remote -e 2>/dev/null || true
fcitx5 -d --replace
```

安装脚本会先备份原始库，再替换 `libclassicui.so`。主题中的以下配置控制向下弹出时的偏移：

```ini
[InputPanel]
PositionOffsetY=54
```

向上弹出使用原有完整窗口高度计算，避免底边二次偏移。

## 恢复上游 Fcitx5 库

如果需要撤销定位补丁：

```bash
sudo cp \
  /usr/lib/x86_64-linux-gnu/fcitx5/libclassicui.so.upstream-5.1.7 \
  /usr/lib/x86_64-linux-gnu/fcitx5/libclassicui.so
fcitx5-remote -e 2>/dev/null || true
fcitx5 -d --replace
```

非 Debian/Ubuntu 多架构路径可通过 `FCITX5_ADDON_DIR` 指定。系统升级 Fcitx5 后，发行版可能覆盖补丁；升级后需要针对新版本重新验证和编译。

## 项目结构

```text
themes/WuWaPaper/                  主题配置与图片资源
patches/                           Fcitx5 5.1.7 定位补丁
scripts/install-theme.sh           用户级主题安装
scripts/build-position-patch.sh    下载、校验并编译定位补丁
scripts/install-position-patch.sh  备份并安装 patched classicui
scripts/generate_previews.py       使用主题资源生成隐私安全的效果图
docs/images/                       README 效果图
```

## 开源许可

- 原创安装脚本、构建脚本和配置：**MIT**，见 [LICENSE](LICENSE)。
- Fcitx5 定位补丁：**LGPL-2.1-or-later**。
- 菜单图标：**Apache-2.0**，来自 Fcitx5-Material-Color。
- 赞妮角色及包含角色形象的图片：**不属于 MIT 授权范围**，权利归原权利人所有。

完整的版权与同人二创声明见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 反馈

欢迎通过 GitHub Issues 提交兼容性、皮肤显示或定位问题。反馈时请附上 Linux 发行版、桌面环境、X11/Wayland 会话类型和 Fcitx5 版本。
