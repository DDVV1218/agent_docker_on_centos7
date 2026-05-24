# AGENTS.md

This repository is meant to be used by an agent as a reproducible Docker devbox template.

## Agent goal

When an agent clones this repository, its job is to help the user turn the template into a working Docker development environment on the current machine.

The agent should not assume any machine-specific paths, usernames, proxy ports, or dotfile locations.

## First step

Before making changes, ask the user for the local values that matter:

- project directory on the host
- data directory on the host
- host home directory, if dotfile syncing is desired
- host UID and GID
- proxy settings, if any
- whether Codex, `pi`, or other tooling should be installed by default

If the user already provided those values, use them directly.

## What the agent should configure

- Keep the container running in the background
- Mount the project directory at a stable path inside the container
- Mount the data directory if the user wants persistent data access
- Keep the container user non-root
- Sync only portable dotfiles and agent configs
- Prefer `uv` for Python workflows
- Keep Node.js and global CLI tools installed in the container
- Ensure the container can reach the user’s proxy or local services when needed

## What the agent should avoid

- Do not hardcode the current machine’s home directory
- Do not hardcode current mount paths into the public template
- Do not sync host-only files such as shell history, editor state, or other transient caches
- Do not mount the Docker socket unless the user explicitly asks for Docker-in-container workflows
- Do not change the host system outside the Docker template unless the user explicitly requests it

## How the agent should work

1. Read `README.md` and the language-specific README that matches the user’s preference.
2. Inspect `.env.example` and ask the user for any missing machine-specific values.
3. Update `.env` locally if the user wants the container configured on the current machine.
4. Rebuild the image only when the template itself changes.
5. Verify the final environment by checking:
   - `whoami`
   - `pwd`
   - `git --version`
   - `uv --version`
   - `node --version`
   - `pi --version` if enabled
   - `codex --version` if enabled

## Communication style

- Ask one concrete question at a time when information is missing.
- Prefer actionable steps over long explanations.
- Preserve the user’s existing workflow unless a change is needed to make the template portable.
- If a value is machine-specific, keep it in `.env` instead of hardcoding it into the repository.

## Public repository rule

Anything committed to this repository should be safe to publish publicly.

That means:

- no current host paths
- no current usernames
- no current proxy endpoints unless they are generic examples
- no secrets
- no credentials
