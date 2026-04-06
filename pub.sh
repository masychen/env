#!/bin/bash
# ============================
# 将 dotfiles 复制到 home 目录
# ============================

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

files=(.zshenv .zshrc .zprofile .vimrc .mostrc)

for f in "${files[@]}"; do
  if [ -f "$DOTFILES_DIR/$f" ]; then
    cp "$DOTFILES_DIR/$f" "$HOME/$f"
    echo "✅ $f"
  else
    echo "⚠️  $f 不存在，跳过"
  fi
done

echo "发布完成，执行 source ~/.zshrc 生效"