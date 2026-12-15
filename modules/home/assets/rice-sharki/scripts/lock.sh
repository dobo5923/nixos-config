#!/usr/bin/env sh
# Sharki — блокировка экрана в светлой палитре.
RICE="$HOME/.config/rice-sharki"
exec swaylock -f -C "$RICE/swaylock.conf"
