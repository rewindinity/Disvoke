#!/usr/bin/env bash
# Runs codemap at the version pinned in tools/codemap/go.mod.
#
#   tools/codemap/codemap.sh build|check|def|outline|callers|callees|refs|tests ... (what make map uses)
#   tools/codemap/codemap.sh --download   fetch the prebuilt binary of the pinned version (optional)
#
# By default Go compiles codemap from source (`go tool`; cached after the first run, needs Go and a
# C compiler). After `--download` (make map-tool-download), tools/codemap/bin/codemap is used
# instead, as long as it is the pinned version: after `make map-tool-update` the old binary is
# ignored until it is downloaded again. The binary comes from the codemap GitHub release and is
# checked against that release's SHA256SUMS (and its build attestation when the gh CLI is signed
# in). bin/ is not committed. Releases have binaries for Linux x86_64/arm64 and Windows x86_64;
# elsewhere codemap is always compiled.
set -euo pipefail

DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO="rewindinity/codemap"
MODULE="github.com/$REPO"
VERSION=$(awk -v m="$MODULE" '$1 == m { print $2; exit } $1 == "require" && $2 == m { print $3; exit }' "$DIR/go.mod")
[ -n "$VERSION" ] || { echo "codemap.sh: no $MODULE version in $DIR/go.mod" >&2; exit 1; }

EXE=""
case "$(uname -s)" in MINGW* | MSYS* | CYGWIN*) EXE=".exe" ;; esac
BIN="$DIR/bin/codemap$EXE"

asset_name() {
	local os arch
	case "$(uname -s)" in
	Linux) os=linux ;;
	MINGW* | MSYS* | CYGWIN*) os=windows ;;
	*) return 1 ;;
	esac
	case "$(uname -m)" in
	x86_64 | amd64) arch=x86_64 ;;
	aarch64 | arm64) arch=arm64 ;;
	*) return 1 ;;
	esac
	[ "$os-$arch" != windows-arm64 ] || return 1
	printf 'codemap-%s-%s%s' "$os" "$arch" "$EXE"
}

sha256_of() {
	if command -v sha256sum >/dev/null 2>&1; then
		sha256sum "$1" | cut -d' ' -f1
	else
		shasum -a 256 "$1" | cut -d' ' -f1
	fi
}

download() {
	local asset url tmp want got
	asset=$(asset_name) || {
		echo "codemap.sh: the release has no binary for $(uname -s) $(uname -m); make map compiles codemap from source" >&2
		exit 1
	}
	command -v curl >/dev/null 2>&1 || { echo "codemap.sh: curl is required" >&2; exit 1; }
	url="https://github.com/$REPO/releases/download/$VERSION"
	mkdir -p "$DIR/bin"
	tmp="$DIR/bin/.download"
	echo "codemap.sh: downloading $asset $VERSION" >&2
	curl -fsSL --proto '=https' --retry 3 -o "$tmp" "$url/$asset" || { echo "codemap.sh: download failed: $url/$asset" >&2; exit 1; }
	curl -fsSL --proto '=https' --retry 3 -o "$tmp.sums" "$url/SHA256SUMS" || { echo "codemap.sh: download failed: $url/SHA256SUMS" >&2; exit 1; }
	want=$(awk -v a="$asset" '$2 == a || $2 == "*"a { print $1 }' "$tmp.sums")
	rm -f "$tmp.sums"
	got=$(sha256_of "$tmp")
	if [ -z "$want" ] || [ "$got" != "$want" ]; then
		rm -f "$tmp"
		echo "codemap.sh: checksum mismatch for $asset: not installed" >&2
		exit 1
	fi
	# The attestation proves the binary was built by the codemap release workflow from its tag.
	if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
		if ! gh attestation verify "$tmp" --repo "$REPO" >/dev/null 2>&1; then
			rm -f "$tmp"
			echo "codemap.sh: build attestation of $asset did not verify: not installed" >&2
			exit 1
		fi
		echo "codemap.sh: build attestation verified" >&2
	else
		echo "codemap.sh: checksum verified (sign in with gh to also verify the build attestation)" >&2
	fi
	chmod +x "$tmp"
	mv "$tmp" "$BIN"
	echo "codemap.sh: installed $("$BIN" version) as ${BIN#"$DIR/"}" >&2
}

if [ "${1:-}" = "--download" ]; then
	download
	exit 0
fi

if [ -x "$BIN" ]; then
	have=$("$BIN" version 2>/dev/null || true)
	if [ "$have" = "codemap $VERSION" ]; then
		exec "$BIN" "$@"
	fi
	echo "codemap.sh: ${BIN#"$DIR/"} is ${have:-unusable}, go.mod pins $VERSION: compiling from source (make map-tool-download fetches $VERSION)" >&2
fi
exec go -C "$DIR" tool codemap "$@"
