#!/bin/sh
# rice-amber — меню питания на dmenu.

set -u
lock="i3lock -c 0d0a05 -n"
dm="$HOME/.config/rice-amber/scripts/dmenu.sh"

choice=$(printf 'lock\nsuspend\nreboot\npower off\nlogout\n' | "$dm" -i -p sys)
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
    openbox --exit
    ;;
esac
