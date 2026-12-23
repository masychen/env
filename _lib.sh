#!/bin/bash
# ============================
# 共享函数库
# 由 setup.sh / check.sh / pub.sh 引用
# ============================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }

# ============================
# 代理配置
# PROXY_URL       本地代理地址
# PROXY_SNIPPET   可嵌入到其它 shell (heredoc) 的代理导入片段
# enable_proxy    在当前 shell 直接启用代理
# ============================
PROXY_URL="http://127.0.0.1:7897"

PROXY_SNIPPET=$(cat <<'PROXYEOF'
__PROXY_URL="http://127.0.0.1:7897"
if curl -s --connect-timeout 2 -x "$__PROXY_URL" https://www.google.com >/dev/null 2>&1; then
  export http_proxy="$__PROXY_URL"  https_proxy="$__PROXY_URL"  all_proxy="$__PROXY_URL"
  export HTTP_PROXY="$__PROXY_URL"  HTTPS_PROXY="$__PROXY_URL"  ALL_PROXY="$__PROXY_URL"
  export no_proxy="localhost,127.0.0.1,::1"
  echo "[INFO] 代理已启用: $__PROXY_URL"
else
  echo "[WARN] 代理 $__PROXY_URL 不可达，裸跑 (如网络受限可能失败)"
fi
unset __PROXY_URL
PROXYEOF
)

enable_proxy() {
  eval "$PROXY_SNIPPET"
}

# ============================
# resolve_target [username]
#   无参数 -> 操作当前用户 (TARGET_IS_SELF=1)
#   有参数 -> 操作指定用户 (需要 root)
# 会设置:
#   TARGET_USER   目标用户名
#   TARGET_HOME   目标 home 目录
#   TARGET_IS_SELF 1/0
# ============================
resolve_target() {
  local arg="${1:-}"

  if [ -z "$arg" ]; then
    TARGET_USER="$(id -un)"
    TARGET_HOME="$HOME"
    TARGET_IS_SELF=1
    return
  fi

  TARGET_USER="$arg"
  TARGET_IS_SELF=0

  if [ "$(id -u)" -ne 0 ]; then
    error "操作其它用户 ($TARGET_USER) 需要 root 权限，请使用 sudo"
    exit 1
  fi

  if ! id "$TARGET_USER" &>/dev/null; then
    error "用户 $TARGET_USER 不存在，请先运行 ./create-cli-user.sh $TARGET_USER"
    exit 1
  fi

  TARGET_HOME=$(dscl . -read "/Users/$TARGET_USER" NFSHomeDirectory 2>/dev/null | awk '{print $2}')
  if [ -z "$TARGET_HOME" ] || [ ! -d "$TARGET_HOME" ]; then
    error "目标用户 home 目录无效: $TARGET_HOME"
    exit 1
  fi
}

# ============================
# run_as_target <cmd...>
#   以目标用户身份执行 (自身则直接执行)
# ============================
run_as_target() {
  if [ "${TARGET_IS_SELF:-1}" -eq 1 ]; then
    "$@"
  else
    sudo -iu "$TARGET_USER" "$@"
  fi
}

# ============================
# run_as_target_stdin
#   把 stdin 作为脚本喂给目标用户的 bash 执行
# ============================
run_as_target_stdin() {
  if [ "${TARGET_IS_SELF:-1}" -eq 1 ]; then
    bash -s
  else
    sudo -iu "$TARGET_USER" bash -s
  fi
}

# ============================
# copy_dotfiles
#   从 $DOTFILES_DIR 将 dotfiles 复制到 $TARGET_HOME
#   非软链；目标文件内容不同才复制，旧文件会备份到 $TARGET_HOME/.backup/<时间戳>/ 下
#   跨用户时会 chown 到目标用户
# ============================
copy_dotfiles() {
  local files=(.zshenv .zshrc .zprofile .vimrc .mostrc)
  local f src dst publish_src tmp_src backup_dir ghostty_src ghostty_dst
  local ts
  ts="$(date +%Y%m%d%H%M%S)"
  backup_dir="$TARGET_HOME/.backup/$ts"

  info "复制 dotfiles 到 $TARGET_HOME"
  for f in "${files[@]}"; do
    src="$DOTFILES_DIR/$f"
    dst="$TARGET_HOME/$f"

    if [ ! -f "$src" ]; then
      warn "源文件不存在: $src，跳过"
      continue
    fi

    publish_src="$src"
    tmp_src=""
    if [ "${TARGET_IS_SELF:-1}" -eq 0 ] && [ "$f" = ".zshrc" ]; then
      tmp_src="$(mktemp "${TMPDIR:-/tmp}/dotfiles.XXXXXX")"
      cp "$src" "$tmp_src"
      patch_zshrc_for_other_user "$tmp_src" 1
      publish_src="$tmp_src"
    fi

    if [ -L "$dst" ]; then
      warn "移除旧软链: $dst"
      rm -f "$dst"
    elif [ -e "$dst" ]; then
      if cmp -s "$publish_src" "$dst"; then
        echo "  未修改，跳过: $f"
        [ -n "$tmp_src" ] && rm -f "$tmp_src"
        continue
      fi

      # 第一次遇到需要备份的文件时，按需创建本次备份目录
      if [ ! -d "$backup_dir" ]; then
        mkdir -p "$backup_dir"
        if [ "${TARGET_IS_SELF:-1}" -eq 0 ]; then
          chown "$TARGET_USER":staff "$TARGET_HOME/.backup" "$backup_dir"
        fi
      fi
      warn "备份已有文件: $dst -> $backup_dir/$f"
      mv "$dst" "$backup_dir/$f"
    fi

    cp "$publish_src" "$dst"
    [ -n "$tmp_src" ] && rm -f "$tmp_src"
    if [ "${TARGET_IS_SELF:-1}" -eq 0 ]; then
      chown "$TARGET_USER":staff "$dst"
    fi
    chmod 644 "$dst"
    echo "  已复制: $f"
  done

  # Ghostty 使用 XDG 配置目录，仓库中仍按约定将源文件放在根目录
  ghostty_src="$DOTFILES_DIR/.ghostty.config"
  ghostty_dst="$TARGET_HOME/.config/ghostty/config"
  if [ -f "$ghostty_src" ]; then
    if [ -f "$ghostty_dst" ] && cmp -s "$ghostty_src" "$ghostty_dst"; then
      echo "  未修改，跳过: .config/ghostty/config"
    else
      if [ -e "$ghostty_dst" ] || [ -L "$ghostty_dst" ]; then
        mkdir -p "$backup_dir"
        if [ "${TARGET_IS_SELF:-1}" -eq 0 ]; then
          chown "$TARGET_USER":staff "$TARGET_HOME/.backup" "$backup_dir"
        fi
        warn "备份已有文件: $ghostty_dst -> $backup_dir/ghostty-config"
        mv "$ghostty_dst" "$backup_dir/ghostty-config"
      fi

      mkdir -p "$TARGET_HOME/.config/ghostty"
      cp "$ghostty_src" "$ghostty_dst"
      if [ "${TARGET_IS_SELF:-1}" -eq 0 ]; then
        chown -R "$TARGET_USER":staff "$TARGET_HOME/.config/ghostty"
      fi
      chmod 644 "$ghostty_dst"
      echo "  已复制: .config/ghostty/config"
    fi
  fi

}

# ============================
# patch_zshrc_for_other_user <path> [quiet]
#   对发给其它用户 (例如 cli) 的 .zshrc 做定制:
#   - 默认关闭代理 (把末尾裸调用的 proxy_on 注释掉)
# ============================
patch_zshrc_for_other_user() {
  local f="$1"
  local quiet="${2:-0}"
  [ -f "$f" ] || return 0

  # 把独占一行的 proxy_on 调用注释掉, 但保留 proxy_on() 函数定义
  # 匹配: 行首 proxy_on（可带 --quiet 和注释），不是 proxy_on() / proxy_on {
  if grep -qE '^proxy_on([[:space:]]+--quiet)?[[:space:]]*(#.*)?$' "$f"; then
    sed -i '' -E 's|^(proxy_on([[:space:]]+--quiet)?[[:space:]]*(#.*)?)$|# \1   # 跨用户发布默认关闭, 需要时手动 proxy_on|' "$f"
    if [ "$quiet" -ne 1 ]; then
      info "已关闭 $TARGET_USER 的默认代理 (仍可手动 proxy_on 开启)"
    fi
  fi
}
