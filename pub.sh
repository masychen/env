#!/bin/bash
# ============================
# 将 dotfiles 复制到目标 home 目录 (快速发布)
# 用法:
#   ./pub.sh            # 发布到当前用户 home
#   sudo ./pub.sh cli   # 发布到指定用户 home
# ============================

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DOTFILES_DIR/_lib.sh"

resolve_target "${1:-}"

copy_dotfiles

echo
if [ "$TARGET_IS_SELF" -eq 1 ]; then
  info "发布完成，执行 source ~/.zshrc 生效"
else
  info "发布完成，目标用户下次登录生效 (或 sudo -iu $TARGET_USER zsh)"
fi
