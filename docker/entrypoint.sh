#!/usr/bin/env bash
set -euo pipefail

username="${DEVBOX_USER:-devbox}"
user_home="${DEVBOX_HOME:-/home/devbox}"
host_uid="${HOST_UID:-1000}"
host_gid="${HOST_GID:-1000}"
host_home="${HOST_HOME:-/home/devbox}"

if id "${username}" >/dev/null 2>&1; then
  current_uid="$(id -u "${username}")"
  current_gid="$(id -g "${username}")"

  if [ "${current_gid}" != "${host_gid}" ]; then
    groupmod -o -g "${host_gid}" "${username}"
  fi

  if [ "${current_uid}" != "${host_uid}" ]; then
    usermod -o -u "${host_uid}" -g "${host_gid}" "${username}"
  fi
fi

mkdir -p "${user_home}/.config"

for path in \
  "/commandhistory" \
  "${user_home}/.cache/uv" \
  "${user_home}/.local/share/uv" \
  "${user_home}/.local/share/pnpm" \
  "${user_home}/.npm" \
  "${user_home}/.cargo" \
  "${user_home}/.rustup" \
  "${user_home}/.local/bin"; do
  mkdir -p "${path}"
  chown "${host_uid}:${host_gid}" "${path}"
done

link_if_present() {
  local source_path="$1"
  local target_path="$2"

  if [ -e "${source_path}" ] && [ ! -e "${target_path}" ] && [ ! -L "${target_path}" ]; then
    ln -s "${source_path}" "${target_path}"
  fi
}

link_if_present "${host_home}/.gitconfig" "${user_home}/.gitconfig"
link_if_present "${host_home}/.git-credentials" "${user_home}/.git-credentials"
link_if_present "${host_home}/.gitignore_global" "${user_home}/.gitignore_global"
link_if_present "${host_home}/.pi" "${user_home}/.pi"
link_if_present "${host_home}/.codex" "${user_home}/.codex"
link_if_present "${host_home}/.claude" "${user_home}/.claude"
link_if_present "${host_home}/.claude.json" "${user_home}/.claude.json"
link_if_present "${host_home}/.ssh" "${user_home}/.ssh"
link_if_present "${host_home}/.npmrc" "${user_home}/.npmrc"
link_if_present "${host_home}/.pypirc" "${user_home}/.pypirc"
link_if_present "${host_home}/.curlrc" "${user_home}/.curlrc"
link_if_present "${host_home}/.wgetrc" "${user_home}/.wgetrc"
link_if_present "${host_home}/.vimrc" "${user_home}/.vimrc"
link_if_present "${host_home}/.inputrc" "${user_home}/.inputrc"
link_if_present "${host_home}/.tmux.conf" "${user_home}/.tmux.conf"
link_if_present "${host_home}/.config/gh" "${user_home}/.config/gh"
link_if_present "${host_home}/.config/git" "${user_home}/.config/git"
link_if_present "${host_home}/.config/pip" "${user_home}/.config/pip"
link_if_present "${host_home}/.config/htop" "${user_home}/.config/htop"
link_if_present "${host_home}/.config/zellij" "${user_home}/.config/zellij"
link_if_present "${host_home}/.config/nvim" "${user_home}/.config/nvim"
link_if_present "${host_home}/.config/tmux" "${user_home}/.config/tmux"
link_if_present "${host_home}/.cargo/config.toml" "${user_home}/.cargo/config.toml"
link_if_present "${host_home}/.cargo/credentials.toml" "${user_home}/.cargo/credentials.toml"

exec gosu "${username}:${username}" "$@"
