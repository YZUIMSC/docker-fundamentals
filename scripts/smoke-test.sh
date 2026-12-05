#!/usr/bin/env bash
# Optional instructor test, isolated project with disposable volume only.
set -euo pipefail
cd "$(dirname "$0")/../labs/05-compose"
export WEB_PORT="${WEB_PORT:-18085}"
export APP_VERSION=v1
project="df-smoke-$$"
compose() { docker compose -p "$project" "$@"; }
cleanup() { compose down -v; }
trap cleanup EXIT
wait_ready() {
  for ((i=0;i<30;i++)); do
    if curl -fsS "http://127.0.0.1:$WEB_PORT/health" >/dev/null 2>&1; then return; fi
    sleep 1
  done
  compose logs --tail 30 >&2
  return 1
}
compose config -q
compose up -d --build
wait_ready
before=$(curl -fsS "http://127.0.0.1:$WEB_PORT/")
old_id=$(compose ps -q app)
[[ "$before" == $'version=v1\ncount=1' ]]
export APP_VERSION=v2
compose up -d --build
wait_ready
# After recreation, nginx may briefly retain the previous address.
for ((i=0;i<15;i++)); do
  if after=$(curl -fsS "http://127.0.0.1:$WEB_PORT/") && [[ "$after" == $'version=v2\ncount=2' ]]; then break; fi
  sleep 1
done
[[ "$after" == $'version=v2\ncount=2' ]]
[[ "$old_id" != "$(compose ps -q app)" ]]
compose logs --no-color --tail 5 web
printf '\nPASS: v1 -> v2 recreation preserved counter data.\n'
