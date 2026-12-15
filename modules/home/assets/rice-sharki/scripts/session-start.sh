#!/usr/bin/env sh
# Sharki — автозапуск niri-сессии: уведомления, обои, waybar.
set -u

RICE="$HOME/.config/rice-sharki"

# Уведомления
pkill -x mako 2>/dev/null || true
mako -c "$RICE/mako.conf" >/dev/null 2>&1 &

# Политика-агент (если есть в системе)
for agent in \
  /run/current-system/sw/libexec/polkit-gnome-authentication-agent-1 \
  /run/current-system/sw/libexec/polkit-kde-authentication-agent-1; do
  if [ -x "$agent" ]; then
    "$agent" >/dev/null 2>&1 &
    break
  fi
done

# Обои через awww
pkill -x awww-daemon 2>/dev/null || true
sleep 0.1
awww-daemon >/dev/null 2>&1 &
i=0
while [ "$i" -lt 25 ]; do
  if awww query >/dev/null 2>&1; then
    break
  fi
  sleep 0.2
  i=$((i + 1))
done
awww img "$RICE/wallpaper.png" --resize crop --transition-type none --transition-duration 0 >/dev/null 2>&1 &

# Бар
pkill -x waybar 2>/dev/null || true
waybar -c "$RICE/waybar.jsonc" -s "$RICE/waybar.css" >/dev/null 2>&1 &
