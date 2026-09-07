#!/usr/bin/env bash
# Idempotent setup for the albttx/.github repository.
#
# This repo ships a reusable GitHub Actions workflow (.github/workflows/ci.yml).
# The "development experience" here is validating that workflow, so we install:
#   - actionlint : GitHub Actions workflow linter
#   - shellcheck : used by actionlint to lint `run:` shell scripts
#   - yamllint   : YAML style/syntax linter
set -euo pipefail

ACTIONLINT_VERSION="1.7.7"
ACTIONLINT_BIN="/usr/local/bin/actionlint"

echo "==> Installing system packages (shellcheck, yamllint)"
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -y
sudo apt-get install -y --no-install-recommends shellcheck yamllint

if [ -x "$ACTIONLINT_BIN" ] && "$ACTIONLINT_BIN" --version 2>/dev/null | grep -q "^${ACTIONLINT_VERSION}$"; then
  echo "==> actionlint ${ACTIONLINT_VERSION} already installed"
else
  echo "==> Installing actionlint ${ACTIONLINT_VERSION}"
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' EXIT
  arch="$(uname -m)"
  case "$arch" in
    x86_64|amd64) arch="amd64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) echo "Unsupported arch: $arch" >&2; exit 1 ;;
  esac
  url="https://github.com/rhysd/actionlint/releases/download/v${ACTIONLINT_VERSION}/actionlint_${ACTIONLINT_VERSION}_linux_${arch}.tar.gz"
  curl -fsSL "$url" -o "$tmpdir/actionlint.tar.gz"
  tar -xzf "$tmpdir/actionlint.tar.gz" -C "$tmpdir" actionlint
  sudo install -m 0755 "$tmpdir/actionlint" "$ACTIONLINT_BIN"
fi

echo "==> Installed tool versions:"
actionlint --version
shellcheck --version | grep '^version:'
yamllint --version

echo "==> Setup complete"
