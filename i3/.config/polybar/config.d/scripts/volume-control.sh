#!/usr/bin/env bash

cycle_device() {
  local current
  local next_index=0
  local index
  local sink
  local -a sinks

  mapfile -t sinks < <(pactl list short sinks 2>/dev/null | awk '{ print $2 }')
  [ "${#sinks[@]}" -gt 0 ] || return 1

  current="$(pactl get-default-sink 2>/dev/null)"
  for index in "${!sinks[@]}"; do
    if [ "${sinks[index]}" = "$current" ]; then
      next_index=$(((index + 1) % ${#sinks[@]}))
      break
    fi
  done

  sink="${sinks[next_index]}"
  pactl set-default-sink "$sink" || return

  pactl list short sink-inputs 2>/dev/null | awk '{ print $1 }' |
    while read -r input; do
      pactl move-sink-input "$input" "$sink"
    done
}

case "${1:-}" in
  toggle)
    exec pactl set-sink-mute @DEFAULT_SINK@ toggle
    ;;
  up|down)
    CURRENT="$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk 'NR == 1 { gsub(/%/, "", $5); print $5 }')"
    [ -n "$CURRENT" ] || exit 1

    if [ "$1" = up ]; then
      NEXT=$((CURRENT + 5))
      [ "$NEXT" -le 100 ] || NEXT=100
    else
      NEXT=$((CURRENT - 5))
      [ "$NEXT" -ge 0 ] || NEXT=0
    fi

    exec pactl set-sink-volume @DEFAULT_SINK@ "${NEXT}%"
    ;;
  next)
    cycle_device
    ;;
  *)
    exit 2
    ;;
esac
