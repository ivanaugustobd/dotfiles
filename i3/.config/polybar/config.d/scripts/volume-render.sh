#!/usr/bin/env bash

# shellcheck source=/home/codeslicer/.cache/wal/colors.sh
[ -r "$HOME/.cache/wal/colors.sh" ] && source "$HOME/.cache/wal/colors.sh"

render() {
  local color
  local icon
  local sink
  local volume

  sink="$(pactl get-default-sink 2>/dev/null)"

  if pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | grep -q 'Mute: yes'; then
    color="${color8:-#6c7086}"
    icon=󰖁
  else
    color="${color1:-#89b4fa}"
    case "$sink" in
      bluez_output.*|*headset*|*headphone*|*earbud*) icon=󰋋 ;;
      *hdmi*|*displayport*) icon=󰽟 ;;
      *) icon=󰓃 ;;
    esac
  fi

  volume="$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk 'NR == 1 { print $5 }')"
  [ -n "$volume" ] || volume='--'

  printf '%%{F%s}%s%%{F-} %%{F%s}%s%%{F-}\n' \
    "$color" "$icon" "${color7:-#ffffff}" "$volume"
}

render

pactl subscribe 2>/dev/null | while read -r event; do
  case "$event" in
    *"sink"*|*"server"*) render ;;
  esac
done
