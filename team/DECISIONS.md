# Decisions

Settled decisions, newest last. Do not reopen one without a new reason; if you change it, add a **new** decision that says
`Supersedes D-NNN` and why. Mark `Owner` when the owner decided it: an agent must not change those alone.

**D-001 · 2026-12-09 · Owner — Two agents, one at a time.** Claude Code and OpenCode take turns on the owner's requests; the repository
(`AGENTS.md`, `team/`) is the shared memory, private agent memories are not. Chat in Italian, repository in English.

**D-002 · 2026-12-09 · Agent — Container mode only; no native install.** Everything goes through distrobox + Ubuntu 24.04. Native `apt` install on Debian/Ubuntu is
Anthropic's own documented path, so the README points to it instead of re-implementing it; one tested path beats two. Supersede if a Debian-family user asks for native.

**D-003 · 2026-12-09 · Agent — Nothing from Anthropic is stored in the repo; the user's machine downloads it.** The installer adds Anthropic's apt repository inside the container and
stops unless the key fingerprint equals the pinned one. `--deb FILE` lets a user bring their own file. Reason: redistribution rights, and always getting the newest build.

**D-004 · 2026-12-09 · Agent — The host is never modified as root.** No `sudo` on the host, no `rpm-ostree install`, no reboot. A missing container engine is reported with the
command for the user's distribution, not installed. A private distrobox is fetched (pinned version and sha256) only when the host has none or an old one.

**D-005 · 2026-12-09 · Agent — Auto-update is on by default** (user systemd timer: 3 minutes after login, then daily), silent unless the app was updated or an update failed. `--no-auto-update` opts out.
