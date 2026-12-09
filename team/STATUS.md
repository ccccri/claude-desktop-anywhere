# Project status

**Last updated:** 2026-12-09 by claude
**Phase:** v0.1.0 written, tested end to end on Bazzite, published; waiting for the Kinoite (Surface) try

<!-- This file is loaded into EVERY session of BOTH agents (CLAUDE.md imports it, opencode.json loads it): keep it short (under ~120 lines).
     History goes to LOG.md, lessons to KNOWLEDGE.md, finished tasks leave this file after a while. -->

## Next step

The owner runs the one-line install on the Surface (Fedora Kinoite 45) and reports what happens (`team/USER_STEPS.md`). Fix what breaks, then write the result in the README "Tested on" table.

## Tasks

Status: `[x]` done · `[ ]` to do · `[~]` in progress · `[!]` blocked. Owner: `user`, `agent` (either agent) or a specific agent.
IDs (`T-NN`) are never reused. Mark a task **`[opencode-ok]`** when it is mechanical or well specified enough for the cheaper agent to do alone:
it must then say *goal*, *files*, *how to verify* and *what not to touch* in two or three lines under it.

### Waiting for the user
- [ ] T-02 user — Try the install on the Surface with Fedora Kinoite (`team/USER_STEPS.md`), with and without a distrobox already there. Report the output of the last lines or of `claude-desktop-anywhere doctor`.

### To do (agents)
- [ ] T-03 agent — After T-02: put the Kinoite result in the README "Tested on" table; fix what the tablet showed (Kinoite has no distrobox, so the private pinned copy is used: first real use of that path).
- [ ] T-04 agent — Tag `v0.1.0` after T-02 passes and point the README's pin example at it.
- [ ] T-05 agent — Not tried yet: a signed-in app started from the exported entry in a `--minimal` box; Cowork; a Docker host; a non-Fedora host; arm64; `--deb`; `--image debian:12`. Try what is cheap, say so in the log.

### Done (recent)
- [x] T-00 claude — Team workflow set up (`AGENTS.md`, `team/`, `tools/handoff.py`).
- [x] T-01 claude — Project notes filled in.
- [x] T-06 claude — Installer v0.1.0: install/update/status/doctor/enter/claude-md/uninstall, offline tests, CI, README; real install, update and uninstall tried on Bazzite (default and `--minimal`).

## Unverified assumptions (check before relying on them)

- Fedora Kinoite: not tried. The pinned private distrobox install (`install_distrobox`) has never run for real (Bazzite has distrobox); only its code path was read and its checksum computed.
- `curl | bash` through GitHub (`install.sh`) was only tried after publishing; see the log.
- Auto-update's notifications (app updated, update failed) were never seen on screen; the update itself and the timer were tried.

## Risks

- Ubuntu's mirrors are flaky at times (KNOWLEDGE); the retries and the IPv4 fallback were tried against a real outage, but only one kind of it.
- Anthropic can rename the package, the `.desktop` file or the repository path: the constants are at the top of `bin/claude-desktop-anywhere`.
