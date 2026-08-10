#!/usr/bin/env bash
set -euo pipefail
# Codespaces-optimized Hugo server for proper image preview.
# Usage:
#   bash scripts/serve-local-with-images.sh [bind] [port] [-- <extra hugo flags>]

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HUGO_BIN="${HUGO_BIN:-$(command -v hugo 2>/dev/null || true)}"
if [ -z "${HUGO_BIN:-}" ]; then
  HUGO_BIN="/usr/local/bin/hugo"
fi

BIND="${1:-0.0.0.0}"
PORT="${2:-1313}"

# Handle extra Hugo flags after --
shift 2 2>/dev/null || true
if [ "${1-}" = "--" ]; then
    shift
fi

echo "Starting Hugo server optimized for Codespaces"
echo "  root:    ${ROOT_DIR}"
echo "  hugo:    ${HUGO_BIN}"
echo "  bind:    ${BIND}"
echo "  port:    ${PORT}"
echo ""
echo "Access at: http://localhost:${PORT}/ (Codespaces will forward this URL)"
echo ""

# Use a hybrid approach: serve at root but with appendPort=false to avoid issues
exec "${HUGO_BIN}" server -s "${ROOT_DIR}" --bind "${BIND}" --port "${PORT}" --appendPort=false --baseURL "/" "$@"