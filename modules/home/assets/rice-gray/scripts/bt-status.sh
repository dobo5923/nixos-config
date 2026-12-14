#!/usr/bin/env sh
# graphite — статус bluetooth для polybar

if ! bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
  printf 'bt off'
  exit 0
fi

name=$(bluetoothctl devices Connected 2>/dev/null | head -n 1 | cut -d' ' -f3- | cut -c1-12)
if [ -n "$name" ]; then
  printf 'bt %s' "$name"
else
  printf 'bt on'
fi
