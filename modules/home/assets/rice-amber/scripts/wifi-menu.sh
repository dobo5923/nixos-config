#!/bin/sh
# rice-amber — вайфай-меню (nmcli + dmenu). Пароль вводится в крошечном
# окне urxvt с выключенным эхом: в стоковом dmenu режима пароля нет.
# Полная настройка — nm-applet в трее / nm-connection-editor.

set -u
dm="$HOME/.config/rice-amber/scripts/dmenu.sh"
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

choice=$(printf '%s\n' "$menu" | "$dm" -i -p wifi)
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

# Пароль: мини-окно urxvt по центру, ввод скрыт (stty -echo).
passf=$(mktemp)
urxvt -name amber-pass -title "$ssid" -g 44x2+780+500 \
  -e sh -c "stty -echo; IFS= read -r p; printf %s \"\$p\" > '$passf'" \
  </dev/null >/dev/null 2>&1
pass=$(cat "$passf" 2>/dev/null)
rm -f "$passf"

[ -z "$pass" ] && exit 0

if nmcli -w 20 device wifi connect "$ssid" password "$pass" </dev/null >/dev/null 2>&1; then
  notify "wifi" "подключено: $ssid"
else
  notify "wifi" "не удалось: $ssid"
fi
