#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSETS_DIR="${ROOT_DIR}/assets"
RUN_ID="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${HOME}/.remote-cp-smart-paste/backups/${RUN_ID}"

ZSH_FILE="${HOME}/.zshrc"
TMUX_FILE="${HOME}/.tmux.conf"
GHOSTTY_FILE="${HOME}/.config/ghostty/config"
BIN_DIR="${HOME}/.local/bin"

ZSH_START="# >>> remote-cp-smart-paste zsh >>>"
ZSH_END="# <<< remote-cp-smart-paste zsh <<<"
TMUX_START="# >>> remote-cp-smart-paste tmux >>>"
TMUX_END="# <<< remote-cp-smart-paste tmux <<<"
GHOSTTY_START="# >>> remote-cp-smart-paste ghostty >>>"
GHOSTTY_END="# <<< remote-cp-smart-paste ghostty <<<"

backup_file() {
  local file="$1"
  [ -f "$file" ] || return 0
  mkdir -p "$BACKUP_DIR"
  cp "$file" "${BACKUP_DIR}/$(basename "$file")"
}

strip_block() {
  local file="$1"
  local start="$2"
  local end="$3"
  local tmp

  tmp="$(mktemp)"
  touch "$file"
  awk -v start="$start" -v end="$end" '
    $0 == start { skip = 1; next }
    $0 == end { skip = 0; next }
    !skip { print }
  ' "$file" > "$tmp"
  mv "$tmp" "$file"
}

append_block() {
  local file="$1"
  local start="$2"
  local end="$3"
  local content="$4"

  strip_block "$file" "$start" "$end"
  if [ -s "$file" ]; then
    printf '\n' >> "$file"
  fi
  printf '%s\n' "$start" >> "$file"
  cat "$content" >> "$file"
  printf '%s\n' "$end" >> "$file"
}

install_helpers() {
  mkdir -p "$BIN_DIR"
  install -m 0755 "${ASSETS_DIR}/tmux-smart-image-paste" "${BIN_DIR}/tmux-smart-image-paste"
  install -m 0755 "${ASSETS_DIR}/clipboard-image-to-file.swift" "${BIN_DIR}/clipboard-image-to-file.swift"
}

reload_tmux() {
  [ "${REMOTE_CP_SKIP_RELOAD:-0}" = "1" ] && return 0
  if command -v tmux >/dev/null 2>&1 && tmux list-sessions >/dev/null 2>&1; then
    tmux source-file "$TMUX_FILE" || true
  fi
}

main() {
  mkdir -p "$(dirname "$GHOSTTY_FILE")"

  backup_file "$ZSH_FILE"
  backup_file "$TMUX_FILE"
  backup_file "$GHOSTTY_FILE"

  install_helpers
  append_block "$ZSH_FILE" "$ZSH_START" "$ZSH_END" "${ASSETS_DIR}/zsh-smart-paste.zsh"
  append_block "$TMUX_FILE" "$TMUX_START" "$TMUX_END" "${ASSETS_DIR}/tmux-smart-paste.conf"
  append_block "$GHOSTTY_FILE" "$GHOSTTY_START" "$GHOSTTY_END" "${ASSETS_DIR}/ghostty-smart-paste.conf"

  reload_tmux

  cat <<EOF
Installed remote-cp smart paste.

Files installed:
  ${BIN_DIR}/tmux-smart-image-paste
  ${BIN_DIR}/clipboard-image-to-file.swift

Files updated:
  ${ZSH_FILE}
  ${TMUX_FILE}
  ${GHOSTTY_FILE}

Next steps:
  1. Reload your shell: source ~/.zshrc
  2. Restart Ghostty or use Ghostty's Reload Config
  3. Open a fresh local tmux pane and SSH from there

Backups:
  ${BACKUP_DIR}
EOF
}

main "$@"
