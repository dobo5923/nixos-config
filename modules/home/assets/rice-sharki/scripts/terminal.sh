#!/usr/bin/env sh
# Sharki — терминал в палитре райса.
RICE="$HOME/.config/rice-sharki"
exec alacritty --config-file "$RICE/alacritty.toml" "$@"
