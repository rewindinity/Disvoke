#!/usr/bin/env bash
# Updates Disvoke to the latest release (or to --version vX.Y.Z).
#
# Uses install.sh from the same directory when it is there. Otherwise it downloads install.sh
# from the latest release, checks it against that release's SHA256SUMS and runs it.
#
#   ./update.sh [--version vX.Y.Z] [--prefix DIR] [--yes]
set -euo pipefail

REPO="rewindinity/Disvoke"

here=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
	here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
fi
if [ -n "$here" ] && [ -f "$here/install.sh" ]; then
	exec bash "$here/install.sh" update "$@"
fi

command -v curl >/dev/null 2>&1 || {
	echo "error: curl is required" >&2
	exit 1
}
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
base="https://github.com/$REPO/releases/latest/download"
curl -fsSL --proto '=https' -o "$work/install.sh" "$base/install.sh"
curl -fsSL --proto '=https' -o "$work/SHA256SUMS" "$base/SHA256SUMS"
want=$(awk '$2 == "install.sh" { print $1 }' "$work/SHA256SUMS")
if command -v sha256sum >/dev/null 2>&1; then
	got=$(sha256sum "$work/install.sh" | cut -d' ' -f1)
else
	got=$(shasum -a 256 "$work/install.sh" | cut -d' ' -f1)
fi
if [ -z "$want" ] || [ "$want" != "$got" ]; then
	echo "error: install.sh does not match the release's SHA256SUMS" >&2
	exit 1
fi
bash "$work/install.sh" update "$@"
