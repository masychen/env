#!/bin/bash
# ============================
# 环境部署脚本
# 用法:
#   ./setup.sh              # 为当前用户部署 (含 brew 包安装)
#   sudo ./setup.sh cli     # 为指定用户部署 (仅用户级: dotfiles + OMZ + fzf)
# ============================

set -e

# 确保 Homebrew 在 PATH 中
if [ -f /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DOTFILES_DIR/_lib.sh"

# 最先启用代理 (brew / curl / git / OMZ 安装均需要)
enable_proxy

resolve_target "${1:-}"

# ============================
# 1. 安装 Homebrew (仅自身)
# ============================
install_homebrew() {
  if command -v brew &>/dev/null; then
    info "Homebrew 已安装"
  else
    info "安装 Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
  fi
}

# ============================
# 2. 安装 Brew 包 (仅自身)
# ============================
install_brew_packages() {
  local packages=(
    neovim
    bat
    eza
    zoxide
    fzf
    ripgrep
    most
    starship
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-completions
  )

  info "安装 Homebrew 包..."
  for pkg in "${packages[@]}"; do
    if brew list "$pkg" &>/dev/null 2>&1; then
      echo "  已安装: $pkg"
    else
      echo "  安装中: $pkg"
      brew install "$pkg"
    fi
  done
}

# ============================
# 3. 安装 Cask 应用 (仅自身)
# ============================
install_cask_apps() {
  local casks=(
    miniforge
    orbstack
  )

  info "安装 Cask 应用..."
  for app in "${casks[@]}"; do
    if brew list --cask "$app" &>/dev/null 2>&1; then
      echo "  已安装: $app"
    else
      echo "  安装中: $app"
      brew install --cask "$app"
    fi
  done
}

# ============================
# 4. 用户级: Oh My Zsh + fzf 键绑定 + 常用目录
# 通过 stdin 喂给目标用户的 bash，自身时也走同一段
# ============================
install_user_stack() {
  info "以 $TARGET_USER 身份安装 Oh My Zsh / fzf..."

  # 脚本主体 (用 quoted heredoc 防止本地 shell 扩展 $HOME / $(...))
  local body
  body=$(cat <<'EOS'
set -e

GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'
info() { echo -e "${GREEN}[INFO]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }

if [ -f /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# ---- Oh My Zsh ----
if [ -d "$HOME/.oh-my-zsh" ]; then
  info "Oh My Zsh 已安装"
else
  info "安装 Oh My Zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# ---- fzf 键绑定 ----
if [ -f "$HOME/.fzf.zsh" ]; then
  info "fzf 键绑定已配置"
elif command -v brew &>/dev/null && [ -x "$(brew --prefix)/opt/fzf/install" ]; then
  info "安装 fzf 键绑定..."
  "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc --no-bash --no-fish
fi

mkdir -p "$HOME/.config" "$HOME/.cache" "$HOME/.local/bin"
EOS
)

  # 目标身份执行前，先跑代理片段 (sudo -i 会清空外层环境变量，必须在 heredoc 内再导一次)
  printf '%s\n%s\n' "$PROXY_SNIPPET" "$body" | run_as_target_stdin
}

# ============================
# 主流程
# ============================
main() {
  echo "=============================="
  echo " 环境部署"
  echo "=============================="
  echo " 目标用户:  $TARGET_USER"
  echo " 目标 home: $TARGET_HOME"
  echo " Dotfiles:  $DOTFILES_DIR"
  echo "=============================="
  echo

  if [ "$TARGET_IS_SELF" -eq 1 ]; then
    install_homebrew
    echo
    install_brew_packages
    echo
    install_cask_apps
    echo
  else
    info "跨用户模式: 跳过系统级安装 (Homebrew / 包 / Cask 已是全局资源)"
    echo
  fi

  copy_dotfiles
  echo
  install_user_stack
  echo

  echo "=============================="
  info "部署完成"
  if [ "$TARGET_IS_SELF" -eq 1 ]; then
    info "请重新打开终端或执行: source ~/.zshrc"
  else
    info "目标用户下次登录生效，或: sudo -iu $TARGET_USER zsh"
  fi
  echo "=============================="
}

main
