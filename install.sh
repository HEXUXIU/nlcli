#!/bin/sh
# nl — NodeLoc 终端客户端（非官方）一键安装脚本
#
# 用法:
#   curl -fsSL https://raw.githubusercontent.com/HEXUXIU/nlcli/main/install.sh | sh
#
# 指定版本 / 安装目录:
#   curl -fsSL https://raw.githubusercontent.com/HEXUXIU/nlcli/main/install.sh | NL_VERSION=v0.2.0 NL_INSTALL_DIR=$HOME/.local/bin sh
#
# 环境变量:
#   NL_VERSION      要安装的版本，如 v0.2.0（默认: 最新 Release）
#   NL_INSTALL_DIR  安装目录（默认: /usr/local/bin 可写时用它，否则 ~/.local/bin）
set -e

REPO="HEXUXIU/nlcli"

# ---------- 版本 ----------
if [ -z "${NL_VERSION:-}" ]; then
  echo "正在查询最新版本..."
  if command -v curl >/dev/null 2>&1; then
    NL_VERSION=$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | grep '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/')
  elif command -v wget >/dev/null 2>&1; then
    NL_VERSION=$(wget -qO- "https://api.github.com/repos/$REPO/releases/latest" | grep '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/')
  fi
  if [ -z "${NL_VERSION:-}" ]; then
    echo "警告: 查不到最新版本（可能是 GitHub API 限流），改用 v0.2.0" >&2
    NL_VERSION="v0.2.0"
  fi
fi
echo "版本: $NL_VERSION"

# ---------- 系统 / 架构 ----------
OS=$(uname -s)
ARCH=$(uname -m)
case "$OS" in
  Linux) os="linux" ;;
  Darwin) os="darwin" ;;
  *) echo "错误: 不支持的操作系统: $OS（Windows 请去 Releases 页直接下 .exe）" >&2; exit 1 ;;
esac
case "$ARCH" in
  x86_64|amd64) arch="amd64" ;;
  aarch64|arm64) arch="arm64" ;;
  *) echo "错误: 不支持的架构: $ARCH" >&2; exit 1 ;;
esac

# Termux 用 Android 专版
if [ -n "${TERMUX_VERSION:-}" ]; then
  FILE="nl-android-arm64"
else
  case "${PREFIX:-}" in
    *com.termux*) FILE="nl-android-arm64" ;;
    *) FILE="nl-$os-$arch" ;;
  esac
fi
echo "平台: $OS / $ARCH -> $FILE"

# ---------- 安装目录 ----------
if [ -z "${NL_INSTALL_DIR:-}" ]; then
  if [ -w /usr/local/bin ]; then
    NL_INSTALL_DIR="/usr/local/bin"
  else
    NL_INSTALL_DIR="$HOME/.local/bin"
  fi
fi
mkdir -p "$NL_INSTALL_DIR"
echo "安装到: $NL_INSTALL_DIR/nl"

# ---------- 下载 ----------
TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT INT TERM
URL="https://github.com/$REPO/releases/download/$NL_VERSION/$FILE"
echo "下载: $URL"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$URL" -o "$TMPDIR/$FILE"
elif command -v wget >/dev/null 2>&1; then
  wget -q "$URL" -O "$TMPDIR/$FILE"
else
  echo "错误: 需要 curl 或 wget" >&2; exit 1
fi

# ---------- 校验 ----------
if command -v sha256sum >/dev/null 2>&1; then
  SUMS_URL="https://github.com/$REPO/releases/download/$NL_VERSION/sha256sums.txt"
  if curl -fsSL "$SUMS_URL" -o "$TMPDIR/sha256sums.txt" 2>/dev/null || wget -q "$SUMS_URL" -O "$TMPDIR/sha256sums.txt" 2>/dev/null; then
    (cd "$TMPDIR" && grep " $FILE\$" sha256sums.txt | sha256sum -c -) && echo "校验和通过" || { echo "错误: 校验和不匹配" >&2; exit 1; }
  else
    echo "警告: 没拿到 sha256sums.txt，跳过校验" >&2
  fi
elif command -v shasum >/dev/null 2>&1; then
  echo "提示: 有 shasum 但本脚本只在有 sha256sum 时校验，跳过" >&2
fi

# ---------- 安装 ----------
chmod +x "$TMPDIR/$FILE"
mv "$TMPDIR/$FILE" "$NL_INSTALL_DIR/nl"
# macOS 去掉隔离属性，避免首次运行弹“无法验证开发者”
if [ "$os" = "darwin" ] && command -v xattr >/dev/null 2>&1; then
  xattr -d com.apple.quarantine "$NL_INSTALL_DIR/nl" 2>/dev/null || true
fi

# ---------- 验证 ----------
if ! "$NL_INSTALL_DIR/nl" --help >/dev/null 2>&1; then
  echo "错误: 安装后运行失败，请检查 $NL_INSTALL_DIR/nl" >&2; exit 1
fi

echo ""
echo "安装成功: $NL_INSTALL_DIR/nl"
case ":$PATH:" in
  *":$NL_INSTALL_DIR:"*) ;;
  *) echo "提示: $NL_INSTALL_DIR 不在 PATH 里，运行前先执行: export PATH=\"$NL_INSTALL_DIR:\$PATH\"" ;;
esac
echo "直接运行: nl"
