# Agent Docker Devbox

这是一个可长期运行的 Docker 开发环境模板，适合放到老旧、受限，或者不适合作为日常开发主机的服务器上。

目标很直接：宿主机尽量不动，真正的开发工作放到一个可复用、可迁移的现代 Linux 用户态里完成。

英文版说明： [README.en.md](README.en.md)

其他文档：

- [贡献指南](CONTRIBUTING.md)
- [许可证](LICENSE)

## 这个仓库解决什么问题

很多真实服务器并不适合直接做开发环境。

- 系统 `glibc` 太老，新依赖装不上。
- 本机软件包版本漂移，环境越来越难复现。
- `conda` 再叠一层环境管理，复杂度继续上升。
- 换一台机器就要重装一遍工具链。

这个模板把这些问题收敛到 Docker 里，让环境保持稳定，并且可以在多台服务器之间复用。

## 提供什么

- 基于 Ubuntu 的现代 Linux 用户态
- 用 `uv` 管 Python，而不是把 conda 当成主环境管理工具
- 内置 Node.js、`npm`、`npx`、`corepack`
- 内置 `@openai/codex`
- 内置 `@earendil-works/pi-coding-agent`
- 常用工具：`git`、`gh`、`tmux`、`zsh`、`rg`、`fd`、`fzf`、`jq`、`sqlite3`
- 常见排障工具：`btop`、`ncdu`、`duf`、`lsof`、`net-tools`、`sysstat`、`tcpdump`、`mtr`
- 容器重启后依然保留缓存和命令历史

## 适合什么场景

- 老服务器上安装新依赖总是失败
- 想把 Python 和 Node 工作流标准化
- 想在多台机器之间同步同一套开发体验
- 想在容器里运行 Codex 或其他 coding agent
- 宿主机 Git 太老，但你还想用 `git worktree`

## 不适合什么场景

- 它不是虚拟机
- 它不会替换宿主机内核
- 它不能解决驱动、内核特性、硬件直通这类问题

也就是说，它主要解决的是用户态、工具链、环境复现问题，不是内核层面的问题。

## 目录约定

- 项目目录会挂载到容器里，作为默认工作目录
- 数据目录可以按需挂载到容器里
- 容器以非 root 用户运行
- 工具缓存放在 Docker volume 中，重建镜像后也能保留
- 可选地把 host 上的 dotfiles 和 agent 配置链接进容器

## 配置方式

先复制 `/.env.example` 为 `/.env`，再按自己的机器填写。

重点字段：

- `PROJECT_DIR`：宿主机上的项目目录
- `DATA_DIR`：宿主机上的数据目录
- `HOST_HOME`：如果想同步 dotfiles，就填宿主机 home
- `HOST_UID` 和 `HOST_GID`：让容器内文件属主和当前用户一致
- `HTTP_PROXY`、`HTTPS_PROXY`、`ALL_PROXY`：可选代理

## 使用方法

启动容器：

```bash
./scripts/up.sh
```

进入容器：

```bash
./scripts/shell.sh
```

退出 shell 后容器仍然保持后台运行。

## 常见工作流

### Python

在容器里直接使用 `uv`：

```bash
uv venv
source .venv/bin/activate
uv sync
```

如果需要额外的 Python CLI：

```bash
./scripts/bootstrap-python-tools.sh
```

### Node

直接使用内置 Node 工具链：

```bash
corepack enable
pnpm install
```

也可以直接用 `npm` 和 `npx`。

### Git

容器里的 Git 比很多老宿主机更新，因此可以直接使用 `git worktree` 等较新的功能。

## 脚本说明

- `./scripts/up.sh`：构建并启动后台容器
- `./scripts/shell.sh`：进入容器 shell
- `./scripts/logs.sh`：查看日志
- `./scripts/status.sh`：查看 compose 状态
- `./scripts/rebuild.sh`：重建镜像并重启服务
- `./scripts/bootstrap-python-tools.sh`：在运行中的容器里安装额外 Python CLI
- `./scripts/down.sh`：停止并删除容器

## 安全边界

默认不挂载 Docker socket。

如果你需要在容器里直接操作 Docker，需要自己显式增加这个挂载，并把它当成一次额外的信任决策。
