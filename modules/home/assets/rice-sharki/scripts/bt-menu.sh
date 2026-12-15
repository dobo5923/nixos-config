#!/usr/bin/env sh
# Sharki — блютуз-меню (bluetoothctl + rofi), полное сопряжение — blueman-manager.
set -u
RICE="$HOME/.config/rice-sharki"
theme="$RICE/rofi.rasi"

notify() {
  command -v notify-send >/dev/null 2>&1 && notify-send -a "bluetooth" "$1" "${2:-}"
}

powered=$(bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2}')
if [ "$powered" = "yes" ]; then
  toggle="bluetooth off"
else
  toggle="bluetooth on"
fi

connected=$(bluetoothctl devices Connected 2>/dev/null | sed 's/^Device //' | cut -d' ' -f1)

menu="scan
$toggle
advanced...
"
if [ "$powered" = "yes" ]; then
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    mac=$(printf '%s' "$line" | cut -d' ' -f1)
    name=$(printf '%s' "$line" | cut -d' ' -f2-)
    case " $connected " in
      *" $mac "*) menu="$menu* $mac $name
" ;;
      *)          menu="$menu  $mac $name
" ;;
    esac
  done <<EOF
$(bluetoothctl devices 2>/dev/null | sed 's/^Device //')
EOF
fi

choice=$(printf '%s' "$menu" | rofi -dmenu -i -no-custom -theme "$theme" -p bt)
[ -z "$choice" ] && exit 0

case "$choice" in
  scan)
    bluetoothctl --timeout 8 scan on >/dev/null 2>&1 &
    notify "bluetooth" "скан 8 секунд — открой меню снова"
    exit 0
    ;;
  "bluetooth off")
    bluetoothctl power off >/dev/null 2>&1 && notify "bluetooth" "выключен"
    exit 0
    ;;
  "bluetooth on")
    bluetoothctl power on >/dev/null 2>&1 && notify "bluetooth" "включён"
    exit 0
    ;;
  "advanced...")
    exec blueman-manager
    ;;
esac

mac=$(printf '%s' "$choice" | sed 's/^[* ]*//' | cut -d' ' -f1)
name=$(printf '%s' "$choice" | sed 's/^[* ]*//' | cut -d' ' -f2-)

case " $connected " in
  *" $mac "*)
    bluetoothctl disconnect "$mac" >/dev/null 2>&1 && notify "bluetooth" "отключено: $name"
    ;;
  *)
    if bluetoothctl connect "$mac" >/dev/null 2>&1; then
      notify "bluetooth" "подключено: $name"
    elif bluetoothctl pair "$mac" >/dev/null 2>&1 \
      && bluetoothctl trust "$mac" >/dev/null 2>&1 \
      && bluetoothctl connect "$mac" >/dev/null 2>&1; then
      notify "bluetooth" "подключено: $name"
    else
      notify "bluetooth" "не удалось: $name (открой blueman)"
    fi
    ;;
esac
