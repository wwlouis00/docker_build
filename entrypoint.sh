#!/usr/bin/env bash
set -euo pipefail

# Self-heal a stale venv volume: if pip's interpreter path no longer
# exists (e.g. username changed), recreate the venv automatically.
VENV_DIR="${VIRTUAL_ENV:-$HOME/.venv}"
if [ -x "$VENV_DIR/bin/pip" ] && ! "$VENV_DIR/bin/pip" --version >/dev/null 2>&1; then
  echo "[entrypoint] Stale venv detected at $VENV_DIR, recreating..."
  rm -rf "$VENV_DIR"
  python3 -m venv "$VENV_DIR"
  "$VENV_DIR/bin/python" -m pip install --upgrade pip
  if [ -f "requirements-dev.txt" ]; then
    "$VENV_DIR/bin/python" -m pip install -r requirements-dev.txt
  fi
  echo "[entrypoint] Venv recreated."
fi

exec /bin/bash "$@"
