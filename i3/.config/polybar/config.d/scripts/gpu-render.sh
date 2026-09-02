#!/usr/bin/env bash

# shellcheck source=/home/codeslicer/.cache/wal/colors.sh
[ -r "$HOME/.cache/wal/colors.sh" ] && source "$HOME/.cache/wal/colors.sh"

render() {
  local path
  local usage
  local index
  local -a ramps
  local -a colors
  local -a paths

  shopt -s nullglob
  paths=(/sys/class/drm/card*/device/gpu_busy_percent)
  [ "${#paths[@]}" -gt 0 ] || return

  path="${paths[0]}"
  usage="$(<"$path")"
  [[ "$usage" =~ ^[0-9]+$ ]] || return

  # Match Polybar's native eight-step CPU and memory ramp thresholds.
  index=$((usage * 8 / 100))
  [ "$index" -le 7 ] || index=7

  ramps=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)
  colors=(
    "${color0:-#45475a}" "${color8:-#6c7086}" "${color3:-#94e2d5}"
    "${color6:-#f38ba8}" "${color1:-#89b4fa}" "${color5:-#f9e2af}"
    "${color2:-#a6e3a1}" "${color7:-#cdd6f4}"
  )

  printf '%%{T4}%%{F%s}󰢮%%{F-}%%{T-} %%{F%s}%s%%{F-}\n' \
    "${color1:-#89b4fa}" "${colors[index]}" "${ramps[index]}"
}

render
