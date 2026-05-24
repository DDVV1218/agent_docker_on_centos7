#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT_DIR}"

if [ -f .env ]; then
  set -a
  . ./.env
  set +a
fi

exec docker compose exec --user "${DEVBOX_USER:-devbox}" devbox bash -lc '
  set -euo pipefail
  uv tool install --force ruff
  uv tool install --force basedpyright
  uv tool install --force pytest
  uv tool install --force pre-commit
'
