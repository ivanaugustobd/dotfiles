#!/usr/bin/env bash

set -euo pipefail

workspace='10: system'
class='^nvtop$'

exec ~/.config/i3/scripts/focus-or-launch.sh \
  --workspace "$workspace" \
  --match class="$class" \
  -- kitty --class nvtop --title nvtop nvtop
