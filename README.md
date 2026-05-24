# Agent Docker Devbox

This repository provides a persistent Docker-based development environment for machines that are too old, too constrained, or too inconsistent to act as a reliable day-to-day dev host.

The goal is simple: keep the host machine unchanged, and do the actual development work inside a modern Linux userland that you can move across servers.

## Why this exists

A lot of real servers are not good development hosts.

- The system `glibc` is too old for newer packages.
- Native installs drift over time and become hard to reproduce.
- `conda` environments become another layer of version management.
- Switching between machines means redoing the same setup work.

This devbox solves those problems by giving you a repeatable environment that stays running in the background and survives shell exits.

## What it gives you

- A modern Ubuntu-based userland inside Docker
- `uv` for Python environment management instead of conda
- Node.js, `npm`, `npx`, and `corepack`
- `@openai/codex`
- `@earendil-works/pi-coding-agent`
- `git`, `gh`, `tmux`, `zsh`, `ripgrep`, `fd`, `fzf`, `jq`, `sqlite3`
- Common inspection and debugging tools such as `btop`, `ncdu`, `duf`, `lsof`, `net-tools`, `sysstat`, `tcpdump`, and `mtr`
- Persistent caches and command history across restarts

## What it is good for

- Working around old host libraries and toolchain limits
- Keeping a consistent shell and language-tooling setup across multiple servers
- Running Codex or other coding agents in a controlled environment
- Keeping Python and Node workflows modern without touching the host
- Using `git worktree` and other newer Git features even when the host Git is too old

## What it is not

- It is not a VM.
- It does not replace the host kernel.
- It does not magically modernize host-level drivers or kernel features.

That means the container solves userland and toolchain problems, but not kernel-level problems.

## Layout

- Your project directory is bind-mounted into the container.
- Your data directory can also be bind-mounted into the container.
- The container runs as a non-root user.
- Tool caches live in Docker volumes so they survive rebuilds.
- Optional dotfiles and agent config can be linked from the host home directory when you want that behavior.

## Configuration

Copy `.env.example` to `.env` and adjust the values for the machine you are using.

The important fields are:

- `PROJECT_DIR`: the host path that should be mounted as the working directory
- `DATA_DIR`: an optional data mount
- `HOST_HOME`: the host home directory if you want to sync portable dotfiles
- `HOST_UID` and `HOST_GID`: keep file ownership aligned with your user
- `HTTP_PROXY`, `HTTPS_PROXY`, `ALL_PROXY`: optional proxy settings

## Usage

Start the container:

```bash
./scripts/up.sh
```

Open a shell inside it:

```bash
./scripts/shell.sh
```

Leave the shell with `exit`. The container stays up in the background.

## Included workflows

### Python

Use `uv` inside the container:

```bash
uv venv
source .venv/bin/activate
uv sync
```

If you need extra Python CLIs, run:

```bash
./scripts/bootstrap-python-tools.sh
```

### Node

Use the bundled Node toolchain:

```bash
corepack enable
pnpm install
```

You can also use `npm` and `npx` directly.

### Git

The container includes a newer Git than the host, so features such as `git worktree` are available even on old servers.

## Lifecycle helpers

- `./scripts/up.sh`: build if needed and start in the background
- `./scripts/shell.sh`: open an interactive shell in the running container
- `./scripts/logs.sh`: follow container logs
- `./scripts/status.sh`: show compose status
- `./scripts/rebuild.sh`: rebuild the image and recreate the service
- `./scripts/bootstrap-python-tools.sh`: install extra Python CLIs after the container is up
- `./scripts/down.sh`: stop and remove the service

## Security boundary

By default this template does not mount the Docker socket.
If you need Docker-in-Docker style workflows, add that explicitly and treat it as a separate trust decision.

