#!/bin/bash
# ============================
# 创建 macOS CLI 专用用户 (普通用户，非 admin)
# 用法: sudo ./create-cli-user.sh [用户名]
# 默认用户名: cli
# 密码通过交互输入 (不回显，二次确认)
# ============================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }

USERNAME="${1:-cli}"
FULLNAME="CLI Runner"
SHELL_PATH="/bin/zsh"
HOME_DIR="/Users/$USERNAME"

# ============================
# 交互式读取密码 (不回显 + 二次确认)
# ============================
prompt_password() {
  local p1 p2
  # 从控制终端读，避免 sudo / 管道情形下拿不到输入
  local tty=/dev/tty
  [ -r "$tty" ] || { error "无可用终端，无法交互输入密码"; exit 1; }

  while :; do
    printf "请输入 %s 的初始密码: " "$USERNAME" > "$tty"
    IFS= read -rs p1 < "$tty"; echo > "$tty"
    if [ -z "$p1" ]; then
      warn "密码不能为空，重试"
      continue
    fi
    printf "请再次输入以确认: " > "$tty"
    IFS= read -rs p2 < "$tty"; echo > "$tty"
    if [ "$p1" != "$p2" ]; then
      warn "两次输入不一致，重试"
      continue
    fi
    PASSWORD="$p1"
    break
  done
}

# ============================
# 1. 权限检查
# ============================
if [ "$(id -u)" -ne 0 ]; then
  error "需要 root 权限，请使用 sudo 运行"
  exit 1
fi

# ============================
# 2. 检查用户是否已存在
# ============================
if dscl . -read "/Users/$USERNAME" &>/dev/null; then
  warn "用户 $USERNAME 已存在，跳过创建"
  exit 0
fi

# ============================
# 3. 交互式获取密码
# ============================
prompt_password

# ============================
# 4. 使用 sysadminctl 创建普通用户
# sysadminctl 会自动分配 UID、创建 home、设置密码/shell
# 不加 -admin 表示创建普通 (standard) 用户
# ============================
info "创建普通用户 $USERNAME..."
sysadminctl -addUser "$USERNAME" \
  -fullName "$FULLNAME" \
  -password "$PASSWORD" \
  -home "$HOME_DIR" \
  -shell "$SHELL_PATH"

# 用完立即清掉内存里的密码变量
unset PASSWORD

# ============================
# 5. 校验创建结果
# ============================
if ! id "$USERNAME" &>/dev/null; then
  error "用户创建失败"
  exit 1
fi

# 有些 macOS 版本 sysadminctl 不会立即生成 home 目录，补一刀
if [ ! -d "$HOME_DIR" ]; then
  info "初始化 home 目录: $HOME_DIR"
  createhomedir -c -u "$USERNAME" >/dev/null || true
fi

echo
info "用户 $USERNAME 创建完成 (普通用户)"
info "UID:      $(id -u "$USERNAME")"
info "Home:     $HOME_DIR"
info "Shell:    $SHELL_PATH"
info "下一步:   sudo ./setup-cli-user.sh $USERNAME"
