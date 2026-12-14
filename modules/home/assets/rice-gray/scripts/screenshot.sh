#!/usr/bin/env sh
# graphite — скриншот в ~/Pictures/Screenshots + буфер обмена

set -u
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y%m%d-%H%M%S).png"

case "${1:-}" in
  full)   maim "$file" || exit 1 ;;
  window) maim -i "$(xdotool getactivewindow)" "$file" || exit 1 ;;
  *)      maim -s "$file" || exit 1 ;;
esac

xclip -selection clipboard -t image/png -i "$file" 2>/dev/null || true
notify-send -a screenshot "screenshot" "$file" 2>/dev/null || true
