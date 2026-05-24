# Agent Docker Devbox

This repository provides a long-running Docker-based development environment for machines that are too old, too constrained, or too inconsistent to serve as a reliable day-to-day dev host.

The goal is straightforward: keep the host machine unchanged, and do the real development work inside a modern Linux userland that can be reused across servers.

Other documents:

- [Contributing](CONTRIBUTING.md)
- [License](LICENSE)

## What problem it solves

A lot of real servers are not good development hosts.

- System `glibc` is too old for newer packages.
- Native package installs drift over time and become hard to reproduce.
- Adding `conda` on top creates another layer of environment management.
- Moving to another machine means repeating the same setup work.

This template pushes those problems into Docker so the environment stays stable and can be reused across multiple servers.

## What it includes

- A modern Ubuntu-based Linux userland
- `uv` for Python environment management instead of treating conda as the primary tool
- Node.js, `npm`, `npx`, and `corepack`
- `@openai/codex`
- `@earendil-works/pi-coding-agent`
- Common tools: `git`, `gh`, `tmux`, `zsh`, `rg`, `fd`, `fzf`, `jq`, `sqlite3`
- Common inspection and debugging tools: `btop`, `ncdu`, `duf`, `lsof`, `net-tools`, `sysstat`, `tcpdump`, and `mtr`
- Persistent caches and shell history across restarts

## Good fit

- New dependencies fail on old servers because of system libraries
- You want a consistent Python and Node workflow
- You want the same dev environment across multiple machines
- You want to run Codex or other coding agents inside a controlled container
- The host Git is too old, but you still want features such as `git worktree`

## Not a fit

- It is not a virtual machine
- It does not replace the host kernel
- It does not solve driver, kernel-feature, or hardware passthrough problems

In other words, it primarily solves userland, tooling, and environment reproducibility problems.

## Layout

- The project directory is mounted into the container and used as the default working directory
- A data directory can be mounted as needed
- The container runs as a non-root user
- Tool caches live in Docker volumes so they survive rebuilds
- Optional host dotfiles and agent config can be linked into the container

## Configuration

Copy `/.env.example` to `/.env` and fill in the values for the machine you are using.

Important fields:

- `PROJECT_DIR`: the host project directory
- `DATA_DIR`: the host data directory
- `HOST_HOME`: set this if you want to sync portable dotfiles from the host
- `HOST_UID` and `HOST_GID`: keep file ownership aligned with the host user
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

The container stays up after you exit the shell.

## Common workflows

### Python

Use `uv` inside the container:

```bash
uv venv
source .venv/bin/activate
uv sync
```

If you need extra Python CLIs:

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

The container ships with a newer Git than many old hosts, so features such as `git worktree` are available.

## Scripts

- `./scripts/up.sh`: build if needed and start the container in the background
- `./scripts/shell.sh`: enter the container shell
- `./scripts/logs.sh`: follow container logs
- `./scripts/status.sh`: show compose status
- `./scripts/rebuild.sh`: rebuild the image and recreate the service
- `./scripts/bootstrap-python-tools.sh`: install extra Python CLIs into the running container
- `./scripts/down.sh`: stop and remove the service

## Security boundary

Docker socket mounting is intentionally disabled by default.

If you need Docker inside the container, add that mount explicitly and treat it as a separate trust decision.
