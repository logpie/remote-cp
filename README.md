# Remote CP

This repo contains two related tools for working with screenshots while you are SSHed into remote terminals.

## Tools

- `remote-screenshot`: a direct helper that captures or picks a local image, uploads it to a remote host, and copies the remote path to your clipboard.
- `smart paste`: a Ghostty + tmux workflow where `Ctrl+Shift+V` uploads the current clipboard image to the remote SSH host for the active local tmux window and pastes the remote path into the remote TUI.

## Prerequisites

Smart paste currently assumes:

- local machine is macOS
- local terminal is Ghostty
- local terminal sessions run inside local `tmux`
- local shell is `zsh`
- local machine has `ssh`, `scp`, and `/usr/bin/swift`
- you start remote sessions by running `ssh ...` from the local shell inside that local tmux pane

Remote machines do not need any permanent install from this repo, but they do need to accept normal `ssh` and `scp` connections. At runtime the tool creates and manages `~/.remote-screenshots` on the remote host.

This is not a generic terminal paste solution. The current packaged workflow is specifically:

- macOS
- Ghostty
- local tmux
- SSH sessions launched from local `zsh`

## Smart Paste Install

Run:

```bash
./install.sh
```

This installs:

- `~/.local/bin/tmux-smart-image-paste`
- `~/.local/bin/clipboard-image-to-file.swift`

And adds managed config blocks to:

- `~/.zshrc`
- `~/.tmux.conf`
- `~/.config/ghostty/config`

After install:

```bash
source ~/.zshrc
```

Then restart Ghostty or use Ghostty's reload-config action, open a fresh local tmux pane, and SSH from there.

## Smart Paste Uninstall

Run:

```bash
./uninstall.sh
```

This removes the managed config blocks and helper binaries. Both scripts create timestamped backups under `~/.remote-cp-smart-paste/backups/`.

## Smart Paste Behavior

- `Cmd+V`: normal paste
- `Ctrl+Shift+V`: upload clipboard image to `~/.remote-screenshots` on the remote host and paste the remote absolute path into the target pane

Remote uploads older than 7 days are deleted automatically on each new upload. Override that TTL with `REMOTE_TTL_DAYS`.

Notes:

- `Ctrl+Shift+V` only works inside local `tmux`
- the SSH session must be started from that local tmux pane after the updated `~/.zshrc` has been loaded
- the remote machine is not modified permanently; only files under `~/.remote-screenshots` are created and cleaned up during use

## Direct Helper Usage

Make it executable and call it with one of your SSH aliases:

```bash
chmod +x ~/path/to/remote_cp/remote-screenshot
~/path/to/remote_cp/remote-screenshot my-remote
~/path/to/remote_cp/remote-screenshot my-linux-box --latest
```

Examples:

```bash
~/path/to/remote_cp/remote-screenshot my-remote
~/path/to/remote_cp/remote-screenshot my-linux-box --latest
~/path/to/remote_cp/remote-screenshot my-remote --file ~/Desktop/'Screenshot 2026-04-08 at 10.00.00.png'
```

The default upload target is `~/.remote-screenshots` on the remote host.
