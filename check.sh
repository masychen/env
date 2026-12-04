#!/bin/bash
# ============================
# 环境依赖检查脚本
# 用法:
#   ./check.sh            # 检查当前用户
#   sudo ./check.sh cli   # 检查指定用户 (Home 下的状态)
# ============================

# 确保 Homebrew 在 PATH 中
if [ -f /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DOTFILES_DIR/_lib.sh"

resolve_target "${1:-}"

pass=0
fail=0
warn=0

check_cmd() {
  local cmd="$1"
  local desc="$2"
  if command -v "$cmd" &>/dev/null; then
    echo -e "  ${GREEN}✓${NC} $cmd — $desc"
    ((pass++))
  else
    echo -e "  ${RED}✗${NC} $cmd — $desc"
    ((fail++))
  fi
}

check_warn() {
  local cmd="$1"
  local desc="$2"
  if command -v "$cmd" &>/dev/null; then
    echo -e "  ${GREEN}✓${NC} $cmd — $desc"
    ((pass++))
  else
    echo -e "  ${YELLOW}?${NC} $cmd — $desc（可选）"
    ((warn++))
  fi
}

check_dir() {
  local dir="$1"
  local desc="$2"
  if [ -d "$dir" ]; then
    echo -e "  ${GREEN}✓${NC} $dir — $desc"
    ((pass++))
  else
    echo -e "  ${RED}✗${NC} $dir — $desc"
    ((fail++))
  fi
}

check_file() {
  local file="$1"
  local desc="$2"
  if [ -f "$file" ]; then
    echo -e "  ${GREEN}✓${NC} $file — $desc"
    ((pass++))
  else
    echo -e "  ${RED}✗${NC} $file — $desc"
    ((fail++))
  fi
}

echo "=============================="
echo " 环境依赖检查"
echo "=============================="
echo " 目标用户:  $TARGET_USER"
echo " 目标 home: $TARGET_HOME"
echo "=============================="
echo

# ---- 包管理器 (系统级) ----
echo "[包管理器]"
check_cmd brew "Homebrew"
echo

# ---- Shell 基础 ----
echo "[Shell 基础]"
check_cmd zsh "Zsh"
check_dir "$TARGET_HOME/.oh-my-zsh" "Oh My Zsh"
check_cmd starship "Starship 提示符"
echo

# ---- 核心工具 (全局二进制) ----
echo "[核心工具]"
check_cmd nvim "Neovim 编辑器（别名 vim）"
check_cmd bat "bat（别名 cat）"
check_cmd eza "eza（别名 ll/lt）"
check_cmd zoxide "zoxide（别名 cd）"
check_cmd fzf "fzf 模糊搜索"
check_cmd rg "ripgrep 内容搜索"
check_cmd most "most 分页器"
echo

# ---- Zsh 插件（非 OMZ 内置） ----
echo "[Zsh 插件]"
check_file /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh "zsh-autosuggestions"
check_file /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh "zsh-syntax-highlighting"
# zsh-completions 没有单一 .zsh 文件，检查其 site-functions 目录
check_dir /opt/homebrew/share/zsh-completions "zsh-completions"
echo

# ---- dotfiles (目标用户 home 下的文件状态) ----
echo "[Dotfiles]"
for f in .zshenv .zshrc .zprofile .vimrc .mostrc; do
  check_file "$TARGET_HOME/$f" "$f"
done
check_file "$TARGET_HOME/.config/ghostty/config" "Ghostty 配置"
echo

# ---- 容器 & 开发工具 ----
echo "[容器 & 开发工具]"
check_cmd docker "Docker"
check_warn orbctl "OrbStack"
echo

# ---- Conda ----
echo "[Conda]"
if [ -d "/opt/homebrew/Caskroom/miniforge/base" ]; then
  echo -e "  ${GREEN}✓${NC} Miniforge — /opt/homebrew/Caskroom/miniforge/base"
  ((pass++))
else
  echo -e "  ${YELLOW}?${NC} Miniforge 未安装（可选）"
  ((warn++))
fi
echo

# ---- 代理 ----
echo "[网络代理]"
if curl -s --connect-timeout 2 -x http://127.0.0.1:7897 https://www.google.com &>/dev/null; then
  echo -e "  ${GREEN}✓${NC} 本地代理 127.0.0.1:7897 可用"
  ((pass++))
else
  echo -e "  ${YELLOW}?${NC} 本地代理 127.0.0.1:7897 不可达（如不需要可忽略）"
  ((warn++))
fi
echo

# ---- 汇总 ----
echo "=============================="
echo -e " 结果: ${GREEN}${pass} 通过${NC}  ${RED}${fail} 缺失${NC}  ${YELLOW}${warn} 可选${NC}"
echo "=============================="

if [ "$fail" -gt 0 ]; then
  echo
  if [ "$TARGET_IS_SELF" -eq 1 ]; then
    echo "提示: 运行 ./setup.sh 可自动安装缺失的依赖"
  else
    echo "提示: 运行 sudo ./setup.sh $TARGET_USER 可为目标用户补齐依赖"
  fi
  exit 1
fi
