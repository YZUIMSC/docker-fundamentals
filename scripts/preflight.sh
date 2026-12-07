#!/usr/bin/env bash
set -euo pipefail
for cmd in docker git curl python3; do
  command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }
done
docker version
docker compose version
docker info --format 'Server={{.ServerVersion}} Driver={{.Driver}} Logging={{.LoggingDriver}}'
df -h .
if [[ "${1:-}" == --pull ]]; then
  for image in alpine nginx:alpine python:3.12-alpine; do docker pull "$image"; done
elif [[ $# -ne 0 ]]; then
  echo 'Usage: bash scripts/preflight.sh [--pull]' >&2; exit 2
fi
printf '\nPreflight passed. Run the labs in your own isolated Docker environment with Linux containers.\n'
