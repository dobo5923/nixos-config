#!/usr/bin/env sh
# Sharki — вайфай-меню (nmcli + rofi), полная настройка — nm-connection-editor.
set -u
RICE="$HOME/.config/rice-sharki"
theme="$RICE/rofi.rasi"

choose() {
  rofi -dmenu -i -no-custom -theme "$theme" -p "${1:-wifi}"
}

notify() {
  command -v notify-send >/dev/null 2>&1 && notify-send -a "wifi" "$1" "${2:-}"
}

case "$(nmcli radio wifi)" in
  enabled)  toggle="wifi off" ;;
  *)        toggle="wifi on" ;;
esac

nmcli device wifi rescan >/dev/null 2>&1 || true
sleep 0.5

list=$(nmcli -t -f IN-USE,SSID device wifi list 2>/dev/null \
  | sed -e 's/^[* ]//' -e 's/^://' -e 's/\\:/:/g' \
  | awk 'NF && !seen[$0]++')

menu="scan
$toggle
advanced...
$list"

choice=$(printf '%s\n' "$menu" | choose wifi)
[ -z "$choice" ] && exit 0

case "$choice" in
  scan)
    nmcli device wifi rescan >/dev/null 2>&1 || true
    notify "scan" "список обновится через пару секунд"
    exit 0
    ;;
  "wifi off") nmcli radio wifi off; notify "wifi" "выключен"; exit 0 ;;
  "wifi on")  nmcli radio wifi on;  notify "wifi" "включён";  exit 0 ;;
  "advanced...") exec nm-connection-editor ;;
esac

ssid="$choice"

if nmcli -w 12 device wifi connect "$ssid" </dev/null >/dev/null 2>&1; then
  notify "wifi" "подключено: $ssid"
  exit 0
fi

pass=$(printf '\n' | rofi -dmenu -theme "$theme" -p "$ssid" -password)
[ -z "$pass" ] && exit 0

if nmcli -w 20 device wifi connect "$ssid" password "$pass" </dev/null >/dev/null 2>&1; then
  notify "wifi" "подключено: $ssid"
else
  notify "wifi" "не удалось: $ssid"
fi
