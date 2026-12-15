#!/usr/bin/env sh
# Sharki — меню питания (rofi dmenu).
set -u
RICE="$HOME/.config/rice-sharki"
lock="swaylock -f -C $RICE/swaylock.conf"

choice=$(printf 'lock\nsuspend\nreboot\npower off\nlogout\n' \
  | rofi -dmenu -i -no-custom -theme "$RICE/rofi.rasi" -p sys)
[ -z "${choice:-}" ] && exit 0

case "$choice" in
  lock)
    $lock
    ;;
  suspend)
    $lock &
    sleep 1
    systemctl suspend
    ;;
  reboot)
    systemctl reboot
    ;;
  "power off")
    systemctl poweroff
    ;;
  logout)
    niri msg action quit --skip-confirmation
    ;;
esac
