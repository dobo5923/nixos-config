#!/usr/bin/env sh
# Sharki — запуск окна-карточки с нужным app-id (для window-rule в niri).
set -u
RICE="$HOME/.config/rice-sharki"
AL="$RICE/alacritty.toml"

case "${1:-}" in
  ff)    cls="sharki-ff";    script="$RICE/scripts/card-fastfetch.sh" ;;
  cava)  cls="sharki-cava";  script="$RICE/scripts/card-cava.sh" ;;
  yazi)  cls="sharki-yazi";  script="$RICE/scripts/card-yazi.sh" ;;
  clock) cls="sharki-clock"; script="$RICE/scripts/card-clock.sh" ;;
  music) cls="sharki-music"; script="$RICE/scripts/card-music.sh" ;;
  *)
    echo "usage: launch-card.sh ff|cava|yazi|clock|music" >&2
    exit 1
    ;;
esac

# У fastfetch-карточки больше вертикальные отступы: контент центрирован.
if [ "$1" = "ff" ]; then
  exec alacritty --config-file "$AL" --class "$cls" --title "sharki-$1" \
    -o window.padding.x=52 -o window.padding.y=62 -e "$script"
fi

exec alacritty --config-file "$AL" --class "$cls" --title "sharki-$1" -e "$script"
