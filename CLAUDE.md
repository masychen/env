# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 仓库用途

个人 dotfiles 仓库，存放 macOS 开发环境的 shell 和编辑器配置文件。这不是软件项目——没有构建、测试或 lint 流程。

## 关键文件

- `.zshrc` — 主 shell 配置：Oh My Zsh 设置、别名、自定义函数（代理开关、fzf 集成、conda 懒加载）、环境变量。使用 Starship 提示符。
- `.zprofile` — OrbStack 集成和 Homebrew 初始化。
- `.vimrc` — 基础 vim 设置（语法高亮、行号、4 空格缩进）。
- `.mostrc` — `most` 分页器的颜色配置。

## 环境依赖

- macOS + Homebrew（`/opt/homebrew`）
- Shell 工具链：zoxide、fzf、ripgrep、eza、bat、starship、nvim
- Oh My Zsh 安装于 `~/.oh-my-zsh`
- Conda 通过 Miniforge 安装于 `/opt/homebrew/Caskroom/miniforge/base`
- OrbStack 用于容器管理
- 本地代理 `127.0.0.1:7897`（`.zshrc` 中默认开启）

## 常用命令

- `./check.sh` — 检查所有依赖是否已安装
- `./setup.sh` — 新机器一键部署（安装依赖 + 链接 dotfiles）

## 编辑约定

- 所有配置文件位于仓库根目录，无子目录结构。
- 注释使用中文（简体），编辑时保持此惯例。
- 修改 `.zshrc` 时，保留 `# ============================` 分隔的章节结构。
- 代理函数（`proxy_on`/`proxy_off`/`proxy_status`）和 conda/mamba 懒加载结构是刻意设计的，不要在未确认的情况下简化。
