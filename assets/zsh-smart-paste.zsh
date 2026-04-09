# Track the active SSH host on the current tmux pane so local paste
# automation can route clipboard images to the right remote machine.
_smart_paste_ssh_target() {
  local arg
  for arg in "$@"; do
    case "$arg" in
      -*)
        ;;
      *@*)
        printf '%s\n' "${arg#*@}"
        return 0
        ;;
      *)
        printf '%s\n' "$arg"
        return 0
        ;;
    esac
  done
  return 1
}

_smart_paste_set_tmux_host() {
  local host="$1"
  [[ -n "${TMUX:-}" && -n "${TMUX_PANE:-}" ]] || return 0
  tmux set -pt "$TMUX_PANE" @smart_paste_ssh_host "$host" >/dev/null 2>&1 || true
}

_smart_paste_clear_tmux_host() {
  [[ -n "${TMUX:-}" && -n "${TMUX_PANE:-}" ]] || return 0
  tmux set -pt "$TMUX_PANE" -u @smart_paste_ssh_host >/dev/null 2>&1 || true
}

ssh() {
  local __smart_paste_host=""
  __smart_paste_host="$(_smart_paste_ssh_target "$@" || true)"
  if [[ -n "$__smart_paste_host" ]]; then
    _smart_paste_set_tmux_host "$__smart_paste_host"
  fi

  printf "\e]6;1;bg;red;brightness;200\a"
  printf "\e]6;1;bg;green;brightness;50\a"
  printf "\e]6;1;bg;blue;brightness;50\a"
  command ssh "$@"
  local __ssh_status=$?

  _smart_paste_clear_tmux_host
  printf "\e]6;1;bg;*;default\a"
  return $__ssh_status
}
