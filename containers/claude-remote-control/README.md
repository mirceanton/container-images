# Claude Remote Control

Personal development environment with Claude Code, Git, GitHub CLI and mise.
The image starts a Remote Control server in `/workspace`, using Claude's default
session capacity and permissions. `/workspace` and `/mise` must be writable.

## Initial setup

The server waits for an explicit onboarding marker so that it does not race
interactive setup. In a terminal attached to the running container:

1. Run `claude auth login` and complete the claude.ai login.
2. Run `cd /workspace && claude remote-control`. Trust the workspace and accept
   Remote Control when prompted. Wait until the server connects, then stop it
   with Ctrl-C.
3. Run `touch "$HOME/.remote-control-ready"`. The container starts its own
   server within 30 seconds; you can close the terminal.

If authentication later expires, repeat the login. Session recovery after
outages is subject to Claude Code's own limits.

## GitHub

Mount a refreshed GitHub App installation token at `/var/run/github/token`.
The Git credential helper and the `gh` wrapper read it for each invocation;
they never need the GitHub App's private key. The token grants whatever
permissions the App's installation has, so repository access and branch
protections must be configured on GitHub. HTTPS Git remotes are supported.

## Parallel sessions

Sessions share the container and its credentials. Selecting a child repository
does not by itself prove that concurrent sessions use separate worktrees.
Explicitly create and verify worktrees before concurrent edits to the same repo.
