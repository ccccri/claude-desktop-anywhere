# claude-desktop-anywhere

Run Anthropic's official **Claude Desktop** app (chat history, projects, attachments and the **Code** tab) on **any Linux distribution**,
including immutable ones such as Fedora Kinoite, Silverblue, Bazzite and Aurora.

Anthropic publishes the Linux app only as a beta for Debian and Ubuntu. This tool puts that exact package in a small
[distrobox](https://github.com/89luca89/distrobox) container, adds it to your application menu and keeps it updated.

> **Unofficial.** Not affiliated with, endorsed by or supported by Anthropic. Claude is a trademark of Anthropic.
> This repository contains no Anthropic software: the app is downloaded from Anthropic's own apt repository on your machine,
> and the signing key is checked against a pinned fingerprint before anything is installed.

## Install

One line, as your normal user (no `sudo`):

```sh
curl -fsSL https://raw.githubusercontent.com/ccccri/claude-desktop-anywhere/main/install.sh | bash
```

Prefer to read it first? Clone the repository and run `./install.sh`. To pin a version, add `CDA_REF=v0.1.0` in front of `bash`.

Options go after `--`:

```sh
curl -fsSL https://raw.githubusercontent.com/ccccri/claude-desktop-anywhere/main/install.sh | bash -s -- --menu-name "Claude Code"
```

When it finishes, open **Claude** from your application menu and sign in. That is the only new application you will see: no container launcher, no manager GUI.

## What you need

- A 64-bit Linux (x86_64 or arm64) with a graphical session (Wayland or X11).
- **podman** (or Docker). Fedora Atomic desktops, Bazzite and most others already have it. If it is missing, the installer says
  which command to run for your distribution.
- About 4 GB of free space and an internet connection.

distrobox itself is optional: if your system has no (or an old) one, the installer fetches a pinned release, checks its
checksum and keeps it private in `~/.local/share/claude-desktop-anywhere/`.

## What the installer does

1. Checks your system (CPU, container engine, distrobox).
2. Creates a container named `claude` from `ubuntu:24.04` (without a menu entry of its own).
3. Inside it: adds Anthropic's apt repository, **verifies the signing key fingerprint** (it stops if it differs), installs `claude-desktop`.
4. Exports the app to your application menu (`distrobox-export`), named plainly "Claude" with a description that says it runs in distrobox,
   so it starts like any other app. It is started through XWayland (`--ozone-platform=x11`): as a native Wayland client its window borders
   break and ghost while resizing, at least on KDE Plasma with fractional scaling. `--wayland` turns this off.
5. Installs a user timer that updates the container 3 minutes after login and then daily. You get a notification only when it matters:
   the app is open but still the old version (with a **Restart now** button), or an update failed.
   The in-app "update available" notice of Claude Desktop on Linux only opens the download page: updates come through apt, and this timer does them.
6. Adds a short note to your Claude Code `CLAUDE.md` so that Claude knows it runs in a container (see "Good to know").

Nothing is installed on the host system itself: no `sudo`, no reboot, no layered packages.

## Options

| Option | Meaning |
| --- | --- |
| `--name NAME` | Container name (default `claude`). |
| `--image IMAGE` | Another Debian or Ubuntu based image. |
| `--deb FILE` | Install a `.deb` you downloaded yourself instead of using the apt repository (the app then no longer updates itself). |
| `--minimal` | Skip optional packages (168 instead of 416 packages). See "Minimal install" below. |
| `--no-auto-update` | No update timer. |
| `--no-export` | No application menu entry. |
| `--private-distrobox` | Use the private distrobox copy the installer fetches, even if your system has distrobox. |
| `--no-claude-md` | Do not add the note to your Claude Code `CLAUDE.md` (see below). |
| `--menu-name NAME` | Name of the menu entry (default `Claude`). |
| `--wayland` | Run the app as a native Wayland client instead of through XWayland. Can be changed later with `claude-desktop-anywhere display wayland\|x11`. |
| `--dry-run` | Show every step, change nothing. |
| `--yes` | Do not ask for confirmation. |

## Everyday commands

After the install there is a `claude-desktop-anywhere` command in `~/.local/bin`:

```sh
claude-desktop-anywhere status      # versions, next update
claude-desktop-anywhere update      # update now
claude-desktop-anywhere restart     # close the app and start it again, to use an update
claude-desktop-anywhere display     # show how the window is drawn; "display wayland" / "display x11" to switch
claude-desktop-anywhere doctor      # check the setup and explain problems
claude-desktop-anywhere enter       # a shell inside the container
claude-desktop-anywhere claude-md   # add the CLAUDE.md note later (--remove to take it out)
claude-desktop-anywhere uninstall   # remove everything (--purge also deletes the app's own data)
```

To uninstall without the command: `curl -fsSL https://raw.githubusercontent.com/ccccri/claude-desktop-anywhere/main/install.sh | bash -s -- uninstall`.

## Good to know

**A container is not a sandbox.** distrobox shares your home directory, your network and your display with the container, so the app (and Claude's
Code tab) can read and change your files exactly as the host user can. That is what makes the Code tab useful. If you want strong isolation, use a VM.

**Claude's Code tab runs inside the container.** Tools such as `git` are the container's, not the host's, and `apt` changes only the container.
To act on the real machine Claude must run `distrobox-host-exec <command>`. The installer adds a few lines to your
global Claude Code `CLAUDE.md` (unless `--no-claude-md`) (`~/.claude/CLAUDE.md`, or `$CLAUDE_CONFIG_DIR/CLAUDE.md`) so Claude knows that. It is between
markers: how to tell container from host, `distrobox-host-exec`, the shared home and which paths are the same on both sides.
`claude-desktop-anywhere claude-md --remove` (or `uninstall`) takes it out again.

**Your Claude Code terminal chats** live in `~/.claude`, which the container shares. In the app, type `/resume` in the Code tab to continue one of them.
Careful: deleting a chat in the app deletes its transcript file (use Archive instead).

**Not available on Linux** (Anthropic's list for the beta): computer use and dictation. Cowork needs KVM and extra setup that was not tried in a container.

**Minimal install.** `--minimal` leaves out the packages Anthropic only *recommends* (mainly the QEMU stack for Cowork) and keeps the ones the app needs to start.
It makes the container about 30% smaller and quicker to install. `doctor` reports missing libraries if something was left out that should not have been.

### Keyring (staying signed in)

Claude keeps your sign-in in the desktop's secret service. On **KDE** that is KWallet, on **GNOME** it is the GNOME keyring: both are reached from the container
through the session bus, so nothing needs to be installed in it. If Claude asks you to sign in at every start, run `claude-desktop-anywhere doctor`.
If you log in without a password (face, fingerprint, auto-login) your wallet stays locked until something unlocks it, which is a property of your login, not of this tool.

## Tested on

| System | Result |
| --- | --- |
| Bazzite (Fedora Atomic 45, KDE Plasma, Wayland), podman | Install (default and `--minimal`), update, doctor and uninstall tried end to end; the app starts (`claude-desktop --version`) and has no missing libraries. A container made by hand the same way is in daily use, signed in. |
| Fedora Kinoite 45 (Surface Go, podman, no distrobox installed) | Install with the one-line command, `doctor`, `uninstall` and a second install tried end to end: the private distrobox copy is fetched, only a "Claude" menu entry is added, no missing libraries. Signing in and using the app there: not yet checked. |
| Anything else with podman | Expected to work, not tried. Reports are welcome. |

How the tests are done: [docs/TESTING.md](docs/TESTING.md).

## How it works, in short

`bin/claude-desktop-anywhere` is one Bash script. `libexec/inner-install.sh` and `libexec/inner-update.sh` run inside the container as root (through the container's own `sudo`).
The script keeps a small config in `~/.config/claude-desktop-anywhere/config`, the unit files in `~/.config/systemd/user/`, and the exported menu entry in `~/.local/share/applications/`.

**Flaky mirrors.** Creating the container runs `apt` against Ubuntu's mirrors. When a mirror is briefly out of sync, or broken on IPv6 only (seen for real on 2026-12-09), the installer
waits and retries, switching apt to IPv4 for the install, and removes that setting afterwards.

If you are on Debian or Ubuntu you do not need any of this: Anthropic's [own instructions](https://code.claude.com/docs/en/desktop-linux) install the app natively.
This tool still works there if you prefer to keep the app out of your system.

## License

MIT, for the scripts in this repository only. Claude Desktop is Anthropic's software and is used under Anthropic's terms.
