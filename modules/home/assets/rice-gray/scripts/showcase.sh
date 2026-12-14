#!/usr/bin/env sh
# graphite — шоукейс как в rice-example: fastfetch слева сверху, конфиг справа снизу

set -u

W=1920
H=1080
geom=$(xrandr --current 2>/dev/null | sed -n 's/.*current \([0-9]\+\) x \([0-9]\+\).*/\1 \2/p' | head -n 1)
if [ -n "$geom" ]; then
  set -- $geom
  W=$1
  H=$2
fi

cfg="$HOME/.config/rice-gray"

xdotool search --class 'rice-info' windowkill 2>/dev/null || true
xdotool search --class 'rice-conf' windowkill 2>/dev/null || true

bspc rule -r rice-info >/dev/null 2>&1 || true
bspc rule -r rice-conf >/dev/null 2>&1 || true

bspc rule -a rice-info state=floating border=off sticky=on \
  rectangle="620x260+44+44"
bspc rule -a rice-conf state=floating border=off sticky=on \
  rectangle="780x320+$((W - 780 - 44))+$((H - 320 - 92))"

kitty --class rice-info --title graphite --config "$cfg/kitty.conf" \
  sh -c "fastfetch --config '$cfg/fastfetch.jsonc'; exec sleep infinity" \
  >/dev/null 2>&1 &

sleep 0.4

kitty --class rice-conf --title config --config "$cfg/kitty.conf" \
  sh -c "sed -n '1,20p' '$cfg/bspwm/bspwmrc'; printf '\n\033[38;5;245mdobo@nixos\033[0m \033[38;5;250m~\033[0m %% '; exec sleep infinity" \
  >/dev/null 2>&1 &
