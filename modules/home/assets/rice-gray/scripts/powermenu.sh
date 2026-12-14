#!/usr/bin/env sh
# graphite — меню питания

set -u
theme="$HOME/.config/rice-gray/rofi.rasi"
lock="i3lock -c 0b0b0b -n"

choice=$(printf 'lock\nsuspend\nreboot\npower off\nlogout\n' \
  | rofi -dmenu -i -theme "$theme" -p sys)
[ -z "$choice" ] && exit 0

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
    bspc quit
    ;;
esac
