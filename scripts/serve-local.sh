#!/usr/bin/env bash
set -euo pipefail
# Simple helper to run Hugo server for local development.
# Usage:
#   bash scripts/serve-local.sh [bind] [port] [baseURL] [-- <extra hugo flags>]
# Examples:
#   bash scripts/serve-local.sh            # bind=0.0.0.0 port=1313 baseURL=http://localhost:1313/
#   bash scripts/serve-local.sh 127.0.0.1 1313 http://localhost:1313/ --disableLiveReload

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HUGO_BIN="${HUGO_BIN:-$(command -v hugo 2>/dev/null || true)}"
if [ -z "${HUGO_BIN:-}" ]; then
  HUGO_BIN="/usr/local/bin/hugo"
fi

BIND="${1:-0.0.0.0}"
PORT="${2:-1313}"
BASEURL="${3:-http://localhost:${PORT}/}"

# shift positional if provided so remaining args (after `--`) are passed to hugo
if [ $# -gt 0 ]; then
  # remove up to three positional args if they were used
  shift_count=0
  [ -n "${1-}" ] && shift_count=$(( shift_count + 1 ))
  [ -n "${2-}" ] && shift_count=$(( shift_count + 1 ))
  [ -n "${3-}" ] && shift_count=$(( shift_count + 1 ))
  # but only shift the actual number of original args given
  # simpler: if more than 3 args, drop first 3, else drop all
  if [ $# -gt 3 ]; then
    shift 3 || true
  else
    # shift all
    while [ "$#" -gt 0 ]; do shift || true; done
  fi
fi

echo "Starting Hugo server"
echo "  root:   ${ROOT_DIR}"
echo "  hugo:   ${HUGO_BIN}"
echo "  bind:   ${BIND}"
echo "  port:   ${PORT}"
echo "  baseURL: ${BASEURL}"

exec "${HUGO_BIN}" server -s "${ROOT_DIR}" --bind "${BIND}" --port "${PORT}" --baseURL "${BASEURL}" "$@"
