#!/usr/bin/env bash

# shellcheck source=/home/codeslicer/.cache/wal/colors.sh
[ -r "$HOME/.cache/wal/colors.sh" ] && source "$HOME/.cache/wal/colors.sh"

if tailscale status --json 2>/dev/null | grep -q '"BackendState": "Running"'; then
  COLOR="${color1:-#89b4fa}"
else
  COLOR="${color8:-#6c7086}"
fi

printf '%%{T4}%%{F%s}󰖂%%{F-}%%{T-}\n' "$COLOR"
