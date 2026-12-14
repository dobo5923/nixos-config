#!/usr/bin/env sh
# graphite — скриншот в ~/Pictures/Screenshots + буфер обмена.
# Перед захватом гасим уведомления dunst: висящее «скриншот сохранён»
# от прошлого кадра иначе попадает в текущий.

set -u
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y%m%d-%H%M%S).png"

dunstctl close-all >/dev/null 2>&1 || true
sleep 0.15

case "${1:-}" in
  full)   maim "$file" || exit 1 ;;
  window) maim -i "$(xdotool getactivewindow)" "$file" || exit 1 ;;
  *)      maim -s "$file" || exit 1 ;;
esac

xclip -selection clipboard -t image/png -i "$file" 2>/dev/null || true
notify-send -a screenshot "screenshot" "$file" 2>/dev/null || true
