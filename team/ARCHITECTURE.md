# Architecture: how the code is laid out

The working map: where each thing lives, how the pieces talk, where to change what. If code and this file disagree, fix this file in the same turn.

## Shape in one paragraph
One-command installer that runs Anthropic's official Claude Desktop (Linux beta, Debian/Ubuntu only) on any Linux distribution, in a distrobox container.

## Repository map
| Path | What it is |
| --- | --- |
| `install.sh` | Bootstrap for `curl \| bash`: downloads the repo tarball (or uses the checkout) and runs `bin/claude-desktop-anywhere` |
| `bin/claude-desktop-anywhere` | Single program; subcommands are `cmd_*` functions at the bottom, pinned upstream facts at the top |
| `libexec/inner-install.sh` | Runs in the box as root: apt, key fingerprint check, repo, `apt-get install claude-desktop` |
| `libexec/inner-update.sh` | Runs in the box as root: `apt-get update` + `upgrade` |
| `tests/run.sh` | Offline tests with fake `podman` and `distrobox` in `tests/fakes/` |

## Flows worth knowing
- **install**: preflight (not root, not in a container, CPU) -> engine (podman/docker) -> distrobox (system >= 1.7.0 or pinned private copy) -> copy the program to `~/.local/share/claude-desktop-anywhere/src`
  (so the box and the timer can reach the scripts under the shared home) -> `distrobox create` + first `enter` -> `inner-install.sh` -> `distrobox-export` -> user timer -> optional CLAUDE.md note -> config file.
- Installed files: `~/.local/share/claude-desktop-anywhere/` (copy of the program, optional private distrobox, a copied .deb), `~/.config/claude-desktop-anywhere/config`,
  `~/.config/systemd/user/claude-desktop-anywhere-update.{service,timer}`, `~/.local/bin/claude-desktop-anywhere`, `~/.local/share/applications/<box>-<app id>.desktop`.
- **uninstall** undoes exactly those, plus the CLAUDE.md block (between markers); `--purge` also deletes `~/.config/Claude`.
- The exported menu entry's `Exec=` uses `distrobox-enter` from `DISTROBOX_ENTER_PATH`, which the install sets to the distrobox it used (matters for a private copy).

## Where to change what
| I want to... | Look at |
| --- | --- |
| Change the container image, the key, the apt URL or the pinned distrobox | The constants at the top of `bin/claude-desktop-anywhere` |
| Change what is installed in the box | `libexec/inner-install.sh` |
| Add a command or option | `parse_options`, then a `cmd_*` function and the `main` case |
| Change the text added to a user's CLAUDE.md | `claude_md_add` |
