# Steps only the owner can do

Plain steps, in order. An agent that needs one of them done says so in chat and points here; it never does them itself
(accounts, passwords, purchases, deploys with secrets, anything physical).

## 1. Try the app on the Surface (Fedora Kinoite) (T-02) — already installed by the agent; start at "open Claude"
To install from scratch:
In a terminal on the Surface, as the normal user, without `sudo`:

    curl -fsSL https://raw.githubusercontent.com/ccccri/claude-desktop-anywhere/main/install.sh | bash

It takes several minutes (it downloads an Ubuntu image and about 330 MB of packages). When it ends, open "Claude" from the application menu and sign in.
Then run `claude-desktop-anywhere doctor` and tell the agent what it says. If it stops with an error, copy the last 15 lines.

To see the steps without changing anything first, add `--dry-run` (`... | bash -s -- --dry-run`). To remove everything: `claude-desktop-anywhere uninstall`.
