#!/usr/bin/env sh
# Sharki — переключатель окон по Super+Tab.
RICE="$HOME/.config/rice-sharki"
exec rofi -show window -theme "$RICE/rofi.rasi" "$@"
