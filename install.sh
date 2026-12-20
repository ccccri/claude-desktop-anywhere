#!/usr/bin/env bash
# claude-desktop-anywhere bootstrap.
#
#   curl -fsSL https://raw.githubusercontent.com/ccccri/claude-desktop-anywhere/main/install.sh | bash
#   curl -fsSL .../install.sh | bash -s -- --claude-md        # pass options after --
#   curl -fsSL .../install.sh | bash -s -- uninstall          # or any other command
#
# It fetches this repository (nothing is installed system-wide) and runs the real program.
# Set CDA_REF to a tag or commit to pin the version, e.g. CDA_REF=v0.1.0.
set -euo pipefail

REPO="ccccri/claude-desktop-anywhere"
REF="${CDA_REF:-main}"

here=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [ -n "$here" ] && [ -x "$here/bin/claude-desktop-anywhere" ]; then
    root="$here"        # running from a checkout
else
    command -v curl >/dev/null 2>&1 || { echo "curl is required." >&2; exit 1; }
    command -v tar >/dev/null 2>&1 || { echo "tar is required." >&2; exit 1; }
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    echo "Fetching $REPO ($REF)..."
    curl -fsSL "https://codeload.github.com/$REPO/tar.gz/$REF" | tar -xz -C "$tmp" --strip-components=1
    root="$tmp"
fi

case "${1:-}" in
    install|update|restart|display|status|doctor|enter|claude-md|uninstall|help|version) cmd="$1"; shift ;;
    *) cmd="install" ;;
esac
bash "$root/bin/claude-desktop-anywhere" "$cmd" "$@"
