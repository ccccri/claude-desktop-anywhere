#!/bin/bash
# Runs INSIDE the container, as root (via sudo). Installs Anthropic's official
# Claude Desktop .deb, from Anthropic's signed apt repository or from a file.
#
# Inputs (environment): KEY_URL KEY_FPR APT_URL [MINIMAL=0|1] [DEB=/path/to/file.deb]
set -euo pipefail

: "${KEY_URL:?}" "${KEY_FPR:?}" "${APT_URL:?}"
MINIMAL=${MINIMAL:-0}
DEB=${DEB:-}

export DEBIAN_FRONTEND=noninteractive
APT=(apt-get -y -o Dpkg::Options::=--force-confold -o DPkg::Lock::Timeout=300)

IPV4_CONF=/etc/apt/apt.conf.d/99-cda-force-ipv4
cleanup() {
    rm -f "$IPV4_CONF"
    if [ -n "${GNUPGHOME:-}" ]; then rm -rf "$GNUPGHOME"; fi
    if [ -n "${keytmp:-}" ]; then rm -f "$keytmp"; fi
}
trap cleanup EXIT

# A mirror that is out of sync (or broken on IPv6) makes apt fail. Try again, over IPv4 from the
# second try on; the IPv4 setting is removed when this script ends.
retry() {
    local i
    for i in 1 2 3 4; do
        if "$@"; then return 0; fi
        [ "$i" -lt 4 ] || break
        echo "Failed (a package mirror may be out of sync or broken on IPv6). Trying again over IPv4 in 20 seconds ($i/4)..." >&2
        printf 'Acquire::ForceIPv4 "true";\n' >"$IPV4_CONF"
        sleep 20
    done
    return 1
}
update() { retry "${APT[@]}" -o APT::Update::Error-Mode=any update; }

if ! command -v apt-get >/dev/null 2>&1; then
    echo "This container image has no apt-get. Use a Debian or Ubuntu image (--image)." >&2
    exit 1
fi

update
retry "${APT[@]}" install --no-install-recommends ca-certificates curl gnupg

target=$DEB
if [ -z "$DEB" ]; then
    # gpg gets a throw-away home: sudo may leave HOME pointing at the user's real home.
    GNUPGHOME=$(mktemp -d)
    export GNUPGHOME
    keytmp=$(mktemp)

    curl -fsSL "$KEY_URL" -o "$keytmp"
    got=$(gpg --batch --no-tty --show-keys --with-colons "$keytmp" | awk -F: '$1=="fpr" {print $10; exit}')
    if [ "$got" != "$KEY_FPR" ]; then
        echo "The signing key downloaded from $KEY_URL does not have the expected fingerprint." >&2
        echo "  expected: $KEY_FPR" >&2
        echo "  got:      ${got:-<none>}" >&2
        echo "Nothing was installed. Stopping." >&2
        exit 1
    fi
    install -D -m 0644 "$keytmp" /usr/share/keyrings/claude-desktop-archive-keyring.asc
    arch=$(dpkg --print-architecture)
    echo "deb [arch=$arch signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] $APT_URL stable main" \
        >/etc/apt/sources.list.d/claude-desktop.list
    update
    target=claude-desktop
fi

args=("$target")
if [ "$MINIMAL" = 1 ]; then
    # Skip Recommends (Cowork's QEMU stack, a keyring, ...) but keep what the app needs to start.
    args=(--no-install-recommends "$target")
    for p in libasound2t64 libasound2; do
        if apt-cache show "$p" >/dev/null 2>&1; then args+=("$p"); break; fi
    done
    for p in libayatana-appindicator3-1 libappindicator3-1; do
        if apt-cache show "$p" >/dev/null 2>&1; then args+=("$p"); break; fi
    done
fi
# The app runs update-desktop-database to register its own launcher and logs an error without it.
args+=(desktop-file-utils)
retry "${APT[@]}" install "${args[@]}"

dpkg-query -W -f='claude-desktop ${Version}\n' claude-desktop
