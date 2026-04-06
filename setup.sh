#!/bin/bash
# ============================
# 新机器部署脚本
# 自动安装依赖并链接 dotfiles
# ============================

set -e

# 确保 Homebrew 在 PATH 中
if [ -f /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }

# ============================
# 1. 安装 Homebrew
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
# 2. 安装 Brew 包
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
# 3. 安装 Cask 应用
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
# 4. 安装 Oh My Zsh
# ============================
install_ohmyzsh() {
  if [ -d "$HOME/.oh-my-zsh" ]; then
    info "Oh My Zsh 已安装"
  else
    info "安装 Oh My Zsh..."
    RUNZSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi
}

# ============================
# 5. 安装 fzf 键绑定
# ============================
install_fzf_bindings() {
  if [ -f "$HOME/.fzf.zsh" ]; then
    info "fzf 键绑定已配置"
  else
    info "安装 fzf 键绑定..."
    "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc --no-bash --no-fish
  fi
}

# ============================
# 6. 链接 dotfiles
# ============================
link_dotfiles() {
  local files=(.zshenv .zshrc .zprofile .vimrc .mostrc)

  info "链接 dotfiles..."
  for f in "${files[@]}"; do
    local src="$DOTFILES_DIR/$f"
    local dst="$HOME/$f"

    if [ ! -f "$src" ]; then
      warn "源文件不存在: $src，跳过"
      continue
    fi

    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
      echo "  已链接: $f"
      continue
    fi

    # 备份已有文件
    if [ -f "$dst" ] || [ -L "$dst" ]; then
      local backup="${dst}.backup.$(date +%Y%m%d%H%M%S)"
      warn "备份已有文件: $dst -> $backup"
      mv "$dst" "$backup"
    fi

    ln -s "$src" "$dst"
    echo "  已链接: $f -> $src"
  done
}

# ============================
# 主流程
# ============================
main() {
  echo "=============================="
  echo " 新机器环境部署"
  echo "=============================="
  echo " Dotfiles 目录: $DOTFILES_DIR"
  echo "=============================="
  echo

  install_homebrew
  echo
  install_brew_packages
  echo
  install_cask_apps
  echo
  install_ohmyzsh
  echo
  install_fzf_bindings
  echo
  link_dotfiles
  echo

  echo "=============================="
  info "部署完成！请重新打开终端或执行: source ~/.zshrc"
  echo "=============================="
}

main "$@"
