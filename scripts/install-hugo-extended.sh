#!/usr/bin/env bash
set -euo pipefail

# Simple installer for Hugo Extended (Linux x86_64)
# Usage: ./scripts/install-hugo-extended.sh [version]
# Example: ./scripts/install-hugo-extended.sh 0.148.0

HUGO_VERSION="${1:-0.148.0}"
TARBALL="hugo_extended_${HUGO_VERSION}_Linux-64bit.tar.gz"
RELEASE_URL="https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/${TARBALL}"
TMPDIR="$(mktemp -d)"
INSTALL_DIR="/usr/local/hugo/bin"
BIN_PATH="${INSTALL_DIR}/hugo"

echo "Installing Hugo Extended ${HUGO_VERSION} into ${INSTALL_DIR}"

cleanup() {
  rm -rf "${TMPDIR}"
}
trap cleanup EXIT

mkdir -p "${TMPDIR}" "${INSTALL_DIR}"
cd "${TMPDIR}"

if command -v wget >/dev/null 2>&1; then
  echo "Downloading ${RELEASE_URL} with wget..."
  wget -q --show-progress -O "${TARBALL}" "${RELEASE_URL}"
else
  echo "Downloading ${RELEASE_URL} with curl..."
  curl -sSL -o "${TARBALL}" "${RELEASE_URL}"
fi

if [ ! -f "${TARBALL}" ]; then
  echo "Download failed: ${TARBALL} not found" >&2
  exit 2
fi

tar -xzf "${TARBALL}"

if [ ! -f "./hugo" ]; then
  echo "Extract failed: hugo binary not found in archive" >&2
  exit 3
fi

BACKUP_SUFFIX="$(date +%F_%T)"
if [ -f "${BIN_PATH}" ]; then
  echo "Backing up existing binary to ${BIN_PATH}.backup-${BACKUP_SUFFIX}"
  sudo cp "${BIN_PATH}" "${BIN_PATH}.backup-${BACKUP_SUFFIX}"
fi

echo "Moving new binary to ${BIN_PATH}"
sudo mv ./hugo "${BIN_PATH}"
sudo chmod 0755 "${BIN_PATH}"

echo "Creating/refreshing symlink /usr/local/bin/hugo -> ${BIN_PATH}"
sudo ln -sf "${BIN_PATH}" /usr/local/bin/hugo

echo "Installed. Verifying:"
"${BIN_PATH}" version || /usr/local/bin/hugo version

echo "Hugo Extended ${HUGO_VERSION} installed to ${BIN_PATH}"

exit 0
