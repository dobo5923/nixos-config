#!/usr/bin/env sh
# Sharki — карточка Yazi в светлой теме.
RICE="$HOME/.config/rice-sharki"
dir="${1:-$HOME/Downloads}"
[ -d "$dir" ] || dir="$HOME"
exec env YAZI_CONFIG_HOME="$RICE/yazi" yazi "$dir"
