# ============================
# 非交互式环境也需要的 PATH 和变量
# 所有 zsh 模式（交互/非交互/login/non-login）都会加载此文件
# ============================
typeset -U PATH path    # PATH 自动去重
typeset -U FPATH fpath  # FPATH 自动去重

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# 常用 PATH
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"

# fnm (Node 版本管理)
eval "$(fnm env)"

# pyenv
eval "$(pyenv init --path)"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
