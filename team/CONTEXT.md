# Context

Who the project is for, what it runs on, how the owner works, words used, where to look things up. Durable facts only; what is
happening now is in `STATUS.md`.

## The owner
- Wants the tool as universal and as simple as possible: one line or one file and it works, little setup, well made.
- Wants to learn how distrobox, VMs and sandboxes work; prefers doing manual steps themself through GUIs when they are learning (2026-12-07).
- Chat in Italian; refer to the owner as "the owner" or "they" (no pronoun was ever given).

## Machines and access (no secrets here: no passwords, tokens, private addresses)
- Code: `~/Claude/claude-desktop-anywhere` on the owner's desktop (Bazzite, KDE). Public repo `github.com/ccccri/claude-desktop-anywhere` (owner's account, commits use the noreply identity).
- The agent usually runs **inside** a distrobox container ("claude") when started from Claude Desktop, where `distrobox` is not installed: run the program on the host with `distrobox-host-exec` (e.g. `distrobox-host-exec bash tests/run.sh`). `git` is only on the host.
- Second test machine: the owner's Surface Go with Fedora Kinoite (ssh alias `surface`, often off). The owner runs the install there themself.

## Words
- **host** = the real system; **box** = the distrobox container (default name `claude`); **export** = the menu entry made by `distrobox-export`.

## References
- Anthropic's Linux desktop docs: https://code.claude.com/docs/en/desktop-linux (Debian/Ubuntu only; says Fedora and RHEL are not supported).
- distrobox: https://github.com/89luca89/distrobox (pinned 1.8.2.6 in the script).
- Sister project where the Kinoite tablet is developed: `~/Claude/surface-overdrive` (github.com/ccccri/surface-overdrive).
