#!/usr/bin/env sh
# Sharki — лаунчер приложений (rofi drun в светлой карточке).
RICE="$HOME/.config/rice-sharki"
exec rofi -show drun -theme "$RICE/rofi.rasi" "$@"
