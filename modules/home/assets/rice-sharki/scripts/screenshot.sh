#!/usr/bin/env sh
# Sharki — скриншоты: region (slurp+grim), screen (grim), window (niri).
set -u

dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/Screenshot from $(date '+%Y-%m-%d %H-%M-%S').png"

notify() {
  command -v notify-send >/dev/null 2>&1 && notify-send -a sharki-screenshot "$1" "${2:-}"
}

case "${1:-region}" in
  region)
    geom=$(slurp -d -b 00000000 -c 9f7884 -w 2) || exit 1
    grim -g "$geom" "$file" || exit 1
    ;;
  screen)
    grim "$file" || exit 1
    ;;
  window)
    niri msg action screenshot-window || exit 1
    notify "Скриншот окна сохранён" "~/Pictures/Screenshots"
    exit 0
    ;;
  *)
    echo "usage: screenshot.sh [region|screen|window]" >&2
    exit 1
    ;;
esac

wl-copy < "$file" 2>/dev/null || true
notify "Скриншот сохранён" "$file"
