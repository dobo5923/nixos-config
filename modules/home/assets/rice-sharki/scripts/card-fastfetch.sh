#!/usr/bin/env sh
# Sharki — карточка fastfetch (остаётся открытой).
RICE="$HOME/.config/rice-sharki"
printf '\033[?25l'
"${SHELL:-/bin/sh}" -c 'fastfetch --config "$1"' _ "$RICE/fastfetch.jsonc"
printf '\n'
exec sleep infinity
