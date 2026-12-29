#!/usr/bin/env bash
set -euo pipefail

# Optional helper: refresh Python dependencies, then start a shell.
# The image already installs requirements-dev.txt at build time,
# so this is only needed after editing requirements inside the container.
if [ -f "requirements-dev.txt" ]; then
  python3 -m pip install -r requirements-dev.txt
fi

exec /bin/bash "$@"
