#!/usr/bin/env bash

export EDITOR=vim
export VISUAL=vim
export PAGER=less

if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi

if [ "${TERM:-}" = "xterm-ghostty" ]; then
  export TERM=xterm-256color
fi

proxy_on() {
  local proxy_url="${1:-${HTTP_PROXY:-}}"
  if [ -z "${proxy_url}" ]; then
    printf '%s\n' 'usage: proxy_on <proxy-url>' >&2
    return 1
  fi
  export HTTP_PROXY="$proxy_url"
  export HTTPS_PROXY="$proxy_url"
  export ALL_PROXY="$proxy_url"
  export http_proxy="$proxy_url"
  export https_proxy="$proxy_url"
  export all_proxy="$proxy_url"
  export NO_PROXY="${NO_PROXY:-localhost,127.0.0.1,::1}"
  export no_proxy="$NO_PROXY"
}

proxy_off() {
  unset HTTP_PROXY HTTPS_PROXY ALL_PROXY http_proxy https_proxy all_proxy
}

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias gs='git status --short'
alias dc='docker compose'

if [ -d "${PROJECT_DIR:-/home/devbox/project}" ]; then
  cd "${PROJECT_DIR:-/home/devbox/project}" || true
fi
