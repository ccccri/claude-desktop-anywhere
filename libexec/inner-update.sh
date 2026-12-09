#!/bin/bash
# Runs INSIDE the container, as root (via sudo). Upgrades every package of the container,
# Claude Desktop included (its apt repository was added at install time).
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

IPV4_CONF=/etc/apt/apt.conf.d/99-cda-force-ipv4
trap 'rm -f "$IPV4_CONF"' EXIT

# A mirror that is out of sync (or broken on IPv6) makes apt fail. Try again, over IPv4 from the
# second try on; the IPv4 setting is removed when this script ends.
retry() {
    local i
    for i in 1 2 3; do
        if "$@"; then return 0; fi
        [ "$i" -lt 3 ] || break
        echo "Failed (a package mirror may be out of sync or broken on IPv6). Trying again over IPv4 in 20 seconds ($i/3)..." >&2
        printf 'Acquire::ForceIPv4 "true";\n' >"$IPV4_CONF"
        sleep 20
    done
    return 1
}

# Error-Mode=any: a failed index download must fail the run instead of "updating" nothing.
retry apt-get -o APT::Update::Error-Mode=any update
# --fix-missing: one package that 404s must not block the others.
retry apt-get -y --fix-missing -o DPkg::Lock::Timeout=300 -o Dpkg::Options::=--force-confold --with-new-pkgs upgrade
apt-get clean
