# ============================
# 非交互式环境也需要的 PATH 和变量
# 所有 zsh 模式（交互/非交互/login/non-login）都会加载此文件
# 保持零子进程（纯静态拼装），避免拖慢脚本与子 shell 启动
# ============================
typeset -U PATH path    # PATH 自动去重
typeset -U FPATH fpath  # FPATH 自动去重

# Homebrew（静态等价于 brew shellenv zsh）
if [ -d /opt/homebrew ]; then
  export HOMEBREW_PREFIX="/opt/homebrew"
  export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
  export HOMEBREW_REPOSITORY="/opt/homebrew"
  fpath[1,0]="/opt/homebrew/share/zsh/site-functions"
  export FPATH
  export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
  export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
fi

# 常用 PATH
[ -d /opt/homebrew/opt/mysql-client/bin ] && export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"
[ -d /opt/homebrew/opt/libpq/bin ] && export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"

# fnm 默认 Node 版本（交互式自动切换在 .zshrc 中启用）
export FNM_DIR="$HOME/.local/share/fnm"
[ -d "$FNM_DIR/aliases/default/bin" ] && export PATH="$FNM_DIR/aliases/default/bin:$PATH"

# pyenv shims（跳过每次非交互式 rehash 开销）
export PYENV_ROOT="$HOME/.pyenv"
[ -d "$PYENV_ROOT/shims" ] && export PATH="$PYENV_ROOT/shims:$PATH"

# bun
export BUN_INSTALL="$HOME/.bun"
[ -d "$BUN_INSTALL/bin" ] && export PATH="$BUN_INSTALL/bin:$PATH"
