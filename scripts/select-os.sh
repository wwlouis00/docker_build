#!/usr/bin/env bash
# Interactive Ubuntu version picker.
# Writes UBUNTU_VERSION into .env so docker compose and make pick it up.
set -euo pipefail
cd "$(dirname "$0")/.."

versions=("20.04" "22.04" "24.04" "25.04")
notes=("focal, EOL 2025-04 (legacy projects only)" "jammy, LTS" "noble, LTS (default)" "plucky, interim release")

current="24.04"
if [ -f .env ]; then
  current="$(grep -E '^UBUNTU_VERSION=' .env | tail -1 | cut -d= -f2 || true)"
  current="${current:-24.04}"
fi

echo "Select Ubuntu version (current: ${current}):"
for i in "${!versions[@]}"; do
  marker=" "
  [ "${versions[$i]}" = "$current" ] && marker="*"
  printf "  %s %d) Ubuntu %s - %s\n" "$marker" "$((i + 1))" "${versions[$i]}" "${notes[$i]}"
done
printf "Enter number [1-%d], or type a version like 22.04: " "${#versions[@]}"
read -r choice

selected=""
case "$choice" in
  [1-9]) selected="${versions[$((choice - 1))]:-}" ;;
  *) selected="$choice" ;;
esac

if ! printf '%s' "$selected" | grep -Eq '^[0-9]{2}\.[0-9]{2}$'; then
  echo "Invalid version: $choice" >&2
  exit 1
fi

touch .env
if grep -qE '^UBUNTU_VERSION=' .env; then
  sed -i.bak -E "s/^UBUNTU_VERSION=.*/UBUNTU_VERSION=${selected}/" .env && rm -f .env.bak
else
  echo "UBUNTU_VERSION=${selected}" >> .env
fi

echo "UBUNTU_VERSION=${selected} written to .env"
echo "Rebuilding with Ubuntu ${selected} ..."
UBUNTU_VERSION="$selected" docker compose up -d --build
docker compose exec app bash -lc 'cat /etc/os-release | head -2; python3 --version'
