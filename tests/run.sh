#!/usr/bin/env bash
# Offline tests: no container, no network, nothing outside a temporary HOME.
# The real end-to-end run (a throw-away container) is described in docs/TESTING.md.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
PROG="$PWD/bin/claude-desktop-anywhere"
FAKES="$PWD/tests/fakes"
fail=0
check() { # name, command...
    local name=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'ok   %s\n' "$name"; else printf 'FAIL %s\n' "$name"; fail=1; fi
}
contains() { grep -qF -- "$2" <<<"$1"; }

# --- Syntax and lint -----------------------------------------------------------------
for f in bin/claude-desktop-anywhere install.sh libexec/*.sh tests/run.sh; do
    check "syntax: $f" bash -n "$f"
done
if command -v shellcheck >/dev/null 2>&1; then
    check "shellcheck" shellcheck -x bin/claude-desktop-anywhere install.sh libexec/*.sh tests/run.sh
else
    echo "skip shellcheck (not installed)"
fi

# --- Isolated environment ----------------------------------------------------------
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
export HOME="$T/home" XDG_DATA_HOME="$T/home/.local/share" XDG_CONFIG_HOME="$T/home/.config"
export CLAUDE_CONFIG_DIR="$T/claude"
mkdir -p "$HOME"
export PATH="$FAKES:$PATH"

# --- Basics ---------------------------------------------------------------------------
check "help exits 0"        "$PROG" help
check "version prints"      bash -c "'$PROG' version | grep -q claude-desktop-anywhere"
check "unknown command fails" bash -c "! '$PROG' frobnicate"
check "bad name is refused"   bash -c "! '$PROG' install --dry-run --name 'a b'"
check "unknown option fails"  bash -c "! '$PROG' install --dry-run --nope"

# --- Dry run: shows every step, changes nothing -----------------------------------
out=$("$PROG" install --dry-run --name probe --minimal 2>&1)
for s in "1/6" "6/6" "create --yes --no-entry --name probe" "MINIMAL=1" "distrobox-export" "claude-desktop-anywhere-update.timer" "CLAUDE.md"; do
    if contains "$out" "$s"; then echo "ok   dry run mentions: $s"; else echo "FAIL dry run mentions: $s"; fail=1; fi
done
if [ -z "$(find "$HOME" -mindepth 1 -print -quit)" ]; then echo "ok   dry run created nothing"; else echo "FAIL dry run created files"; fail=1; fi

# --- Regression: export by full path (by name distrobox-export finds nothing) --------
check "export has no '(on box)' label" grep -qF -- '--export-label none' "$PROG"
# shellcheck disable=SC2016  # $APP_ID is searched for literally, in the script's text
check "export uses the full .desktop path" grep -qF -- '--app "/usr/share/applications/$APP_ID.desktop"' "$PROG"
check "uninstall never uses distrobox-export --delete (it deletes shared icons)" bash -c "! grep -qE 'distrobox-export .*--delete' '$PROG'"
out2=$("$PROG" install --dry-run --name probe --no-claude-md 2>&1)
if contains "$out" "add the note to" && ! contains "$out2" "add the note to"; then echo "ok   CLAUDE.md note on by default, off with --no-claude-md"; else echo "FAIL CLAUDE.md note default"; fail=1; fi
# shellcheck disable=SC2016  # literal text searched in the script
check "XWayland by default" grep -qF -- '--ozone-platform=x11' "$PROG"
check "help lists the restart command" bash -c "'$PROG' help | grep -q '^  restart'"
check "restart never kills by name (containers share one process list)" bash -c "! grep -qE 'pkill|killall' '$PROG'"
check "restart only looks at this container's app" grep -qF 'ns/mnt' "$PROG"
check "help lists the display command" bash -c "'$PROG' help | grep -q '^  display'"
check "config is saved before the risky steps" bash -c "awk '/create_container\$/ {c=NR} /save_config  / && c && !s {s=NR} END {exit !(s && s>c)}' '$PROG'"

# --- The pinned key fingerprint is what the docs say -----------------------------
check "fingerprint is 40 hex digits" bash -c "grep -qE '^KEY_FPR=\"[0-9A-F]{40}\"' '$PROG'"

# --- CLAUDE.md note: added once, replaced not duplicated, removed cleanly ----------
mkdir -p "$CLAUDE_CONFIG_DIR"
printf '# Mine\n\nKeep this.\n' >"$CLAUDE_CONFIG_DIR/CLAUDE.md"
"$PROG" claude-md >/dev/null 2>&1
"$PROG" claude-md >/dev/null 2>&1
n=$(grep -c 'claude-desktop-anywhere:begin' "$CLAUDE_CONFIG_DIR/CLAUDE.md")
if [ "$n" = 1 ]; then echo "ok   note added exactly once after two runs"; else echo "FAIL note count is $n"; fail=1; fi
check "own text kept"       grep -q 'Keep this.' "$CLAUDE_CONFIG_DIR/CLAUDE.md"
"$PROG" claude-md --remove >/dev/null 2>&1
check "note removed"        bash -c "! grep -q 'claude-desktop-anywhere' '$CLAUDE_CONFIG_DIR/CLAUDE.md'"
check "own text still kept" grep -q 'Keep this.' "$CLAUDE_CONFIG_DIR/CLAUDE.md"
if [ "$(cat "$CLAUDE_CONFIG_DIR/CLAUDE.md")" = "$(printf '# Mine\n\nKeep this.')" ]; then
    echo "ok   file is byte-identical to the original after remove"
else
    echo "FAIL file differs from the original after remove"; fail=1
fi

# --- No engine: clear message, non-zero exit ---------------------------------------
# A PATH with only the basic tools, so podman, docker and distrobox are really absent.
mkdir -p "$T/bare"
for t in bash env uname id dirname readlink cat mktemp awk sort head grep sed tr rm mkdir; do
    p=$(PATH="/usr/bin:/bin" command -v "$t") && ln -sf "$p" "$T/bare/$t"
done
out=$(PATH="$T/bare" "$PROG" install --dry-run 2>&1)
rc=$?
if [ "$rc" != 0 ] && contains "$out" "No container engine"; then echo "ok   missing engine is explained"
else echo "FAIL missing engine not handled (rc=$rc)"; fail=1; fi

# --- Project handoff tool tests ------------------------------------------------------
if command -v python3 >/dev/null 2>&1; then
    check "handoff tool tests" python3 -m unittest discover -s tests -p 'test_*.py'
fi

if [ "$fail" = 0 ]; then echo "ALL OK"; else echo "SOME TESTS FAILED"; exit 1; fi
