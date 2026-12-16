# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 仓库用途

个人 dotfiles 仓库，存放 macOS 开发环境的 shell 和编辑器配置文件。这不是软件项目——没有构建、测试或 lint 流程。

## 关键文件

- `.zshenv` — 所有 zsh 模式均加载的静态 PATH 与基础环境变量（零子进程）。
- `.zshrc` — 主 shell 配置：Oh My Zsh 设置、别名、自定义函数（代理开关、fzf 集成、DeepSeek 切换）、环境变量。使用 Starship 提示符；敏感 Token 放在本机 `~/.zshrc.local`（不纳入 Git）。
- `.zprofile` — OrbStack 集成。
- `.vimrc` — 基础 vim 设置（语法高亮、行号、4 空格缩进），由 `~/.config/nvim/init.vim` 引入。
- `.mostrc` — `most` 分页器的颜色配置。
- `.ghostty.config` — Ghostty 终端配置（发布至 `~/.config/ghostty/config`）。
- `_lib.sh` — 共享函数库（代理、跨用户目标解析、dotfiles 备份与发布）。
- `pub.sh` — 快速发布 dotfiles 到当前或指定用户 home。
- `create-cli-user.sh` — 创建 macOS 非管理员 CLI 专用用户。

## 环境依赖

- macOS + Homebrew（`/opt/homebrew`）
- Shell 工具链：zoxide、fzf、ripgrep、eza、bat、starship、nvim、fnm、pyenv
- Oh My Zsh 安装于 `~/.oh-my-zsh`
- OrbStack 用于容器管理
- 本地代理 `127.0.0.1:7897`（`.zshrc` 中默认静默开启）

## 常用命令

- `./check.sh` — 检查所有依赖是否已安装
- `./setup.sh` — 新机器一键部署（安装依赖 + 发布 dotfiles）
- `./pub.sh` — 快速发布 dotfiles 到用户目录（支持 `sudo ./pub.sh <user>`）

## 编辑约定

- 所有配置文件位于仓库根目录，无子目录结构。
- 注释使用中文（简体），编辑时保持此惯例。
- 修改 `.zshrc` 时，保留 `# ============================` 分隔的章节结构。
- 代理函数（`proxy_on`/`proxy_off`/`proxy_status`）是刻意设计的，不要在未确认的情况下简化。
