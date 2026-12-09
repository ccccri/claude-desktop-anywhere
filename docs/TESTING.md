# Testing

## Offline tests (every push, in CI)

```sh
bash tests/run.sh
```

They need no container and no network. They check the syntax and (when `shellcheck` is installed) the lint of every script, the help and error messages, that
`install --dry-run` lists every step and creates nothing, that the `CLAUDE.md` note is added once, replaced and not duplicated, and removed byte for byte, and that
a missing container engine is explained.

## End-to-end test (by hand, before a release)

This is the real thing, in a throw-away container with its own name, so a working install is not touched. Run it on a machine with podman:

```sh
# 1. install, using a scratch CLAUDE_CONFIG_DIR so your real CLAUDE.md is not edited
CLAUDE_CONFIG_DIR=$(mktemp -d) ./bin/claude-desktop-anywhere install --name cda-test --claude-md

# 2. look at it
claude-desktop-anywhere status
claude-desktop-anywhere doctor
claude-desktop-anywhere update            # must end with "Container is up to date"

# 3. the menu entry must start the app, and the Code tab must open
#    (a window of "Claude"; the menu must show no other new entry)

# 4. remove everything and check nothing is left
claude-desktop-anywhere uninstall --yes
ls ~/.local/share/applications | grep cda-test     # nothing (also while installed, apart from the Claude entry)
distrobox list | grep cda-test                     # nothing
systemctl --user list-timers | grep claude-desktop-anywhere   # nothing
```

Variants worth running: `--minimal`, `--no-auto-update`, `--no-export`, and a second `install` on top of the first (it must reuse the container and change nothing).

Do not run the end-to-end test with the same container name as a container you use: `uninstall` removes it.

Results of each run are in `team/LOG.md` and, per system, in the "Tested on" table of the README.
