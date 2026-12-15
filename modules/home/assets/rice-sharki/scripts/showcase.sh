#!/usr/bin/env sh
# Sharki — шоукейс-раскладка как на первом скриншоте из поста:
# fastfetch + cava + yazi на фоне обоев и верхнего бара.
set -u
RICE="$HOME/.config/rice-sharki"

# Закрываем предыдущие карточки (окна с app-id sharki-* и их процессы).
pkill -f 'alacritty .*--class sharki-' 2>/dev/null || true
pkill -f 'rice-sharki/scripts/clock.py' 2>/dev/null || true
pkill -f 'rice-sharki/scripts/music.py' 2>/dev/null || true
sleep 0.15

"$RICE/scripts/launch-card.sh" ff   >/dev/null 2>&1 &
"$RICE/scripts/launch-card.sh" cava >/dev/null 2>&1 &
"$RICE/scripts/launch-card.sh" yazi >/dev/null 2>&1 &
wait
