# Session log

One entry per agent turn, **newest first**. Never edit or delete old entries (append a
correction in a new entry instead). `tools/handoff.py` reads the top entry.

Template (copy it to the top, below this header block):

```
## YYYY-MM-DD — <claude|opencode> — <short title>
**Request:** what the user asked (one or two lines, English).
**Done:** what changed and why; list touched files/areas.
**Verified:** tests run and results; what was tried for real and what only by reading.
**Not done / open:** anything left, unverified, or blocked; questions for the user.
**Next:** the single most useful next step (agent or user).
```

Be exact about "verified": say *tried for real*, *tested by the unit tests*, *by reading the code*, or *not verified*.

<!-- entries below -->

## 2026-12-20 — claude — window glitches: investigation and `display` command
**Request:** the window drifts slightly after being dragged/tiled and leaves artifacts behind it (X11 mode).
**Found:** see KNOWLEDGE (Chromium's X11 client-side shadow extents with fractional scaling; not reproducible by scripted resizes on X11 or Wayland, so it is a live-drag problem). KWin also logged a few "Failed to allocate a graphics buffer for a swapchain" lines today (12 in the boot): cause unknown, may be related.
**Done:** `display [x11|wayland]` command (switches the flag in the menu entry and the saved config); owner's box switched to native Wayland to test (Electron 45 is newer than when Wayland glitched on 12-10).
**Verified:** *tried for real*: probes on both modes, flag switching on a copy of the real entry, install re-run on the owner's box. **Not verified:** whether live dragging is better in Wayland.

## 2026-12-18 — claude — self-management of the update: restart command and actionable notification
**Request:** owner: the app says "update available" but clicking only opens the website; check the container, fix errors, make it manage itself better.
**Found:** container and timer healthy (all runs OK). The app was simply one version behind: started 07:32, the timer's apt upgrade replaced the package at 07:34 (see KNOWLEDGE). Also `update-desktop-database` missing in the box (app logs an error every start).
**Done:** `restart` command (closes only this box's app, relaunches with the right flags in its own transient unit), `app_outdated` detection, `doctor` warning, update notification with a **Restart now** button (only if the app is open and outdated, once per version), `desktop-file-utils` in the install. Owner's own box moved from their hand-made `claude-box-update` timer to the tool's timer (old one disabled, script kept).
**Verified:** *tried for real*: detection on the owner's real outdated app; `restart` in a throw-away box with a fake app (kills only that box's process, relaunches with `--ozone-platform=x11`, owner's app untouched); the first real timer run sent the notification helper (unit running, waiting for a click). `bash tests/run.sh` OK on host, shellcheck clean.
**Not verified:** clicking the button (it restarts the app the owner is chatting in).

## 2026-12-10 — claude — XWayland by default, clearer menu entry, CLAUDE.md note by default
**Request:** owner confirmed `--ozone-platform=x11` fixes the broken borders/ghosting; wants the entry named "Claude Code" with an explanatory subtitle; wants the CLAUDE.md "you are in a distrobox" note added automatically.
**Done:** `customize_entry` (Name from `--menu-name`, default "Claude"; GenericName/Comment say it runs in distrobox; no "(on box)" on actions; `--ozone-platform=x11` unless `--wayland`); CLAUDE.md note on by default (`--no-claude-md`), with lines on shared paths, missing host commands, shared network. Owner's own entry renamed "Claude Code" by hand with the same function.
**Verified:** *tried for real*: throw-away `--minimal` install on Bazzite: entry and note as intended; uninstall removed the note and kept the owner's icons (yesterday's bug fixed for real). `bash tests/run.sh` (shellcheck runs in CI only).

## 2026-12-10 — claude — uninstall deleted shared icons
**Request:** owner's pinned Claude icon turned blank; window ghosting/resize glitches.
**Done:** found that `uninstall` of the test boxes (2026-12-09) ran `distrobox-export --delete`, which removes `claude-desktop.png` icons shared with the owner's own export; restored them from the box and rebuilt KDE's cache; replaced the call with `remove_menu_entry` (only this box's entries; icons only when unused) + regression test.
**Verified:** *tested by script*: `remove_menu_entry` on fake files keeps icons while another box uses them, removes them with the last one; `bash tests/run.sh` (shellcheck skipped locally, CI runs it).
**Also:** pinned icon still blank: stale user icon-theme.cache (Dec 7, before the icon); rebuilt it, restarted plasmashell; installer now refreshes the cache after export/removal (`refresh_icon_cache`).
**Not done:** window glitches: app runs native Wayland on the Arc at scale 1.7; owner to try `--ozone-platform=x11` (needs the app restarted, which ends this chat window).

## 2026-12-09 — claude — Kinoite test, cleaner menu
**Request:** test on the Surface (owner switched it on); install nothing but Claude into the menu.
**Done:** `--no-entry` on create, `--export-label none` on export, removal of a leftover container entry, `--private-distrobox`; pushed (d16c16c).
**Verified:** *tried for real* on the Surface (Fedora Kinoite 45, no distrobox): one-line install, `doctor` clean, `uninstall` leaves nothing, reinstall with the new version: menu shows only "Claude" (+ its two actions). Also the private-distrobox path on Bazzite. The first start failed once on the IPv6 mirror problem and the IPv4 retry fixed it.
**Not verified:** the app window and sign-in on the Surface (session was tty).
**Next:** owner signs in on the Surface (T-02).

## 2026-12-09 — claude — claude-desktop-anywhere v0.1.0: written, tested on Bazzite
**Request:** make a public GitHub repo that gets Claude Desktop (Debian/Ubuntu only upstream) working on any Linux, especially Fedora Kinoite, in one line; publish it so the owner can try it on the Surface.
**Done:** `bin/claude-desktop-anywhere` (install, update, status, doctor, enter, claude-md, uninstall), `libexec/inner-*.sh`, `install.sh` (bootstrap), offline tests, CI, README, docs/TESTING.md, team notes. Design in D-002..D-005.
**Verified:** *tried for real* on Bazzite with throw-away containers: `--minimal` install (168 packages), default install (416 packages), re-run on an existing box, `status`, `doctor`, `update`, `uninstall --yes`, with checks that nothing was left and that the owner's own container, timer, `mimeapps.list` and CLAUDE.md were untouched; `claude-desktop --version` runs and `ldd` finds no missing library. *Tested by script*: `bash tests/run.sh` (syntax, shellcheck 0.11 clean, dry run, CLAUDE.md note, missing engine).
**Bugs the real runs found (all fixed):** `distrobox-export --app NAME` finds nothing, the full path works; config saved only at the end (now right after the container exists); Ubuntu mirror outage (IPv6-only 404, "Mirror sync in progress") broke container start and updates: retries, IPv4 fallback, wait for the box's set-up (KNOWLEDGE).
**Not done / open:** Kinoite not tried (the Surface was off); the pinned private distrobox install never ran; notifications never seen; signed-in `--minimal` app, Cowork, Docker, arm64, `--deb` not tried.
**Next:** the owner tries the one-liner on the Surface (T-02).
