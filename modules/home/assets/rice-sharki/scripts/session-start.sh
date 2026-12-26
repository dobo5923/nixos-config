#!/usr/bin/env sh
# Sharki — автозапуск niri-сессии: уведомления, обои, waybar.
set -u

RICE="$HOME/.config/rice-sharki"

# Уведомления
pkill -f "mako -c $RICE/mako.conf" 2>/dev/null || true
mako -c "$RICE/mako.conf" >/dev/null 2>&1 &

# Системный трей как в rice-gray: сеть, bluetooth, звук, флешки.
# NixOS-обёртки меняют comm, поэтому проверяем по командной строке.
if command -v nm-applet >/dev/null 2>&1 && ! pgrep -f '[n]m-applet' >/dev/null 2>&1; then
  nm-applet >/dev/null 2>&1 &
fi
if command -v blueman-applet >/dev/null 2>&1 && ! pgrep -f '[b]lueman-applet' >/dev/null 2>&1; then
  blueman-applet >/dev/null 2>&1 &
fi
if command -v pasystray >/dev/null 2>&1 && ! pgrep -f '[p]asystray' >/dev/null 2>&1; then
  pasystray >/dev/null 2>&1 &
fi
if command -v udiskie >/dev/null 2>&1 && ! pgrep -f '[u]diskie --tray' >/dev/null 2>&1; then
  udiskie --tray >/dev/null 2>&1 &
fi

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
pkill -f 'awww-daemon' 2>/dev/null || true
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

# Бар (одна копия; убиваем и старую, и обёрнутую)
pkill -f "waybar -c $RICE/waybar.jsonc" 2>/dev/null || true
sleep 0.2
waybar -c "$RICE/waybar.jsonc" -s "$RICE/waybar.css" >/dev/null 2>&1 &
