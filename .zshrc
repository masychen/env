# ============================
# 基础设置
# ============================
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""  # 使用 Starship，不需要 OMZ 主题

# Homebrew PATH — /etc/zprofile 的 path_helper 会把 /opt/homebrew/bin
# 排到 /usr/bin 后面，所以在这里重新前置回来
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

# ============================
# Oh My Zsh 插件
# ============================
plugins=(
  git
  docker
  zoxide
  history-substring-search
  sudo            # 双击 ESC 自动加 sudo
  extract         # 万能解压命令 x
)

# brew zsh-completions 必须在 OMZ 加载前加进 FPATH，
# 让 OMZ 内部那唯一一次 compinit 扫到。不要在 OMZ 之后再 compinit，
# 两次 compinit 会把 completion 注册表搞乱，导致 tab 补全报
# "_main_complete:179: permission denied" 之类的诡异错误。
if [ -d "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-completions" ]; then
  FPATH="${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-completions:$FPATH"
fi

source $ZSH/oh-my-zsh.sh

# ============================
# 历史记录
# ============================
HISTSIZE=100000
SAVEHIST=100000
setopt share_history          # 跨 session 共享
setopt hist_ignore_all_dups   # 完全去重
setopt hist_ignore_space      # 空格开头不记录（适合输密码/敏感命令）
setopt hist_reduce_blanks     # 去除多余空格
setopt inc_append_history     # 实时追加

# ============================
# Shell 行为
# ============================
setopt auto_cd                # 输入目录名直接跳转
setopt correct                # 命令纠错提示
setopt interactive_comments   # 交互模式允许 # 注释

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'  # 补全忽略大小写

# ============================
# 环境变量
# ============================
export EDITOR='nvim'
export LANG=en_US.UTF-8
export BAT_PAGER="less"
export BAT_THEME="TwoDark"
export PAGER=most

# PATH 已在 .zshenv 中统一设置

# ============================
# 代理开关
# ============================
proxy_on() {
  export https_proxy=http://127.0.0.1:7897
  export http_proxy=http://127.0.0.1:7897
  export all_proxy=socks5://127.0.0.1:7897
  export no_proxy=127.0.0.1,localhost,*.local,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12,172.18.0.0/16
  [[ "$1" != "--quiet" ]] && echo "🌐 Proxy ON"
}

proxy_off() {
  unset https_proxy http_proxy all_proxy no_proxy
  echo "🚫 Proxy OFF"
}

proxy_status() {
  if [[ -n "$http_proxy" ]]; then
    echo "🌐 Proxy: $http_proxy"
  else
    echo "🚫 Proxy: OFF"
  fi
}

# 默认开启代理，不需要时注释掉下面这行
proxy_on --quiet

# ============================
# Aliases
# ============================
# zoxide 插件已注册 z/zi 命令，不 alias cd 以避免影响脚本中的 builtin cd
alias vim='nvim'
alias ll='eza -alh --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons'
alias gs='git status'
alias gd='git diff'
alias gp='git push'
alias gl='git log --oneline --graph -20'
alias ga='git add'
alias gc='git commit'
alias dk='docker'
alias dkc='docker compose'
alias ports='lsof -i -P -n | grep LISTEN'
alias gb='git branch --sort=-committerdate | head -20'
alias myip='curl -s ifconfig.me'
alias reload='source ~/.zshrc && echo "✅ zshrc reloaded"'
alias zshconfig='$EDITOR ~/.zshrc'

# ============================
# 自定义函数
# ============================

# fzf 搜索文件 + bat 预览
f() {
  local file
  file=$(fzf --preview "bat --style=numbers --color=always {} | head -100") && bat "$file"
}

# zoxide + fzf 模糊选目录
zgo() {
  local dir
  dir=$(zoxide query -l | fzf --preview "eza -la --icons --color=always {} 2>/dev/null || ls -la {}") && builtin cd "$dir"
}

# rg + fzf 搜索文件内容并打开
vf() {
  local file
  file=$(rg --files | fzf --preview "bat --style=numbers --color=always {} | head -50") && ${EDITOR:-vim} "$file"
}

# rg + fzf 搜索文件内容（按内容搜）
rgi() {
  local selection
  selection=$(rg --line-number --no-heading --color=always "" | fzf --ansi --delimiter ':' --preview "bat --style=numbers --color=always --highlight-line {2} {1}") || return
  local file line
  file=$(echo "$selection" | cut -d: -f1)
  line=$(echo "$selection" | cut -d: -f2)
  ${EDITOR:-vim} "+$line" "$file"
}

# 快速创建并进入目录
mkcd() {
  mkdir -p "$1" && builtin cd "$1"
}

# 查看指定端口被哪个进程占用
whop() { lsof -i :"$1" -P -n; }

# 设置当前项目 Git 提交身份
git_personal() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "❌ 当前目录不在 Git 仓库中"
    return 1
  }

  git config user.name "joychen"
  git config user.email "masychen@gmail.com"
  echo "✅ 当前项目 Git 用户: joychen <masychen@gmail.com>"
}

git_company() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "❌ 当前目录不在 Git 仓库中"
    return 1
  }

  git config user.name "chensisong"
  git config user.email "chensisong@gm825.com"
  echo "✅ 当前项目 Git 用户: chensisong <chensisong@gm825.com>"
}

# 解压后自动进入同名目录（配合 extract 插件）
xcd() { extract "$1" && builtin cd "${1%.*}"; }

# ============================
# fzf
# ============================
command -v fzf &>/dev/null && source <(fzf --zsh)

export FZF_DEFAULT_OPTS="
  --height=40%
  --layout=reverse
  --border=rounded
  --info=inline
  --preview-window=right:50%:wrap
"
export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git"'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# ============================
# Starship prompt
# ============================
command -v starship &>/dev/null && eval "$(starship init zsh)"

# ============================
# pyenv/fnm（交互式补全和 cd 自动切换，静态 PATH 已在 .zshenv 中设置）
# ============================
command -v pyenv &>/dev/null && eval "$(pyenv init - --no-rehash)"
if command -v fnm &>/dev/null; then
  # 剔除静态默认路径与旧的 fnm_multishells 路径，避免重复项与重复 source 时 PATH 变长
  path=(${path:#*/fnm_multishells/*/bin})
  path=(${path:#"${FNM_DIR:-$HOME/.local/share/fnm}/aliases/default/bin"})
  if (( $+functions[_fnm_autoload_hook] )) && [[ -n "$FNM_MULTISHELL_PATH" && -d "$FNM_MULTISHELL_PATH/bin" ]]; then
    path=("$FNM_MULTISHELL_PATH/bin" $path)
  else
    eval "$(fnm env --shell zsh --use-on-cd)"
  fi
fi

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# ============================
# 以下两个插件必须放最后
# ============================
[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ] && \
  source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] && \
  source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# history-substring-search 按键绑定（必须在插件 source 之后）
bindkey '^[[A' history-substring-search-up    # ↑ 向上搜索
bindkey '^[[B' history-substring-search-down  # ↓ 向下搜索

# ============================
# DeepSeek / Claude Code 切换（Token 存放于本机 ~/.zshrc.local）
# ============================
deepseek_default() {
  if [[ -z "$DEEPSEEK_DEFAULT_TOKEN" ]]; then
    [[ "$1" != "--quiet" ]] && echo "❌ 未设置 DEEPSEEK_DEFAULT_TOKEN（请在 ~/.zshrc.local 中配置）"
    return 1
  fi
  export ANTHROPIC_BASE_URL="https://api.deepseek.com/anthropic"
  export ANTHROPIC_AUTH_TOKEN="$DEEPSEEK_DEFAULT_TOKEN"
  export ANTHROPIC_MODEL="deepseek-flash[1m]"
  export ANTHROPIC_DEFAULT_OPUS_MODEL="deepseek-flash[1m]"
  export ANTHROPIC_DEFAULT_SONNET_MODEL="deepseek-flash[1m]"
  export ANTHROPIC_DEFAULT_HAIKU_MODEL="deepseek-flash"
  export CLAUDE_CODE_SUBAGENT_MODEL="deepseek-flash"
  export CLAUDE_CODE_EFFORT_LEVEL="max"
  export CLAUDE_CODE_AUTO_COMPACT_WINDOW="786432"

  [[ "$1" != "--quiet" ]] && echo "✅ DeepSeek 默认配置"
}

deepseek_wk() {
  if [[ -z "$DEEPSEEK_WK_TOKEN" ]]; then
    [[ "$1" != "--quiet" ]] && echo "❌ 未设置 DEEPSEEK_WK_TOKEN（请在 ~/.zshrc.local 中配置）"
    return 1
  fi
  export ANTHROPIC_BASE_URL="https://sub2api.gm825.net"
  export ANTHROPIC_AUTH_TOKEN="$DEEPSEEK_WK_TOKEN"
  export ANTHROPIC_MODEL="deepseek-flash[1m]"
  export ANTHROPIC_DEFAULT_OPUS_MODEL="deepseek-flash[1m]"
  export ANTHROPIC_DEFAULT_SONNET_MODEL="deepseek-flash[1m]"
  export ANTHROPIC_DEFAULT_HAIKU_MODEL="deepseek-flash"
  export CLAUDE_CODE_SUBAGENT_MODEL="deepseek-flash"
  export CLAUDE_CODE_EFFORT_LEVEL="max"
  export CLAUDE_CODE_AUTO_COMPACT_WINDOW="786432"

  [[ "$1" != "--quiet" ]] && echo "✅ DeepSeek wk 配置"
}

deepseek_reset() {
  unset ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN \
        ANTHROPIC_MODEL ANTHROPIC_DEFAULT_OPUS_MODEL \
        ANTHROPIC_DEFAULT_SONNET_MODEL ANTHROPIC_DEFAULT_HAIKU_MODEL \
        CLAUDE_CODE_SUBAGENT_MODEL CLAUDE_CODE_EFFORT_LEVEL \
        CLAUDE_CODE_AUTO_COMPACT_WINDOW
  echo "✅ DeepSeek 环境变量已重置"
}

# ============================
# 本机私有配置（不纳入 Git，用于存放 Token 等敏感配置）
# ============================
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
[[ -n "$DEEPSEEK_WK_TOKEN" ]] && deepseek_wk --quiet
