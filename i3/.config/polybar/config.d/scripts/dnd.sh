#!/usr/bin/env bash

# shellcheck source=/home/codeslicer/.cache/wal/colors.sh
[ -r "$HOME/.cache/wal/colors.sh" ] && source "$HOME/.cache/wal/colors.sh"

render() {
  local color
  local icon

  if dunstctl is-paused --exit-code >/dev/null 2>&1; then
    color="${color8:-#6c7086}"
    icon=
  else
    color="${color1:-#89b4fa}"
    icon=
  fi

  printf '%%{T4}%%{F%s}%s%%{F-}%%{T-}\n' "$color" "$icon"
}

trap render USR1

while true; do
  render
  sleep 30 &
  wait
done
