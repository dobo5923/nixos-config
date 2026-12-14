#!/usr/bin/env sh
# graphite — центр окна (аналог mod+c в driftwm). Имеет смысл только
# для плавающих: tiled bspwm сам ставит на место.

set -u

wid=$(bspc query -N -n focused 2>/dev/null) || exit 0

bspc query -T -n "$wid" 2>/dev/null | grep -q '"floating":"on"' || exit 0

eval "$(xdotool getwindowgeometry --shell "$wid" 2>/dev/null)" || exit 0

mon=$(bspc query -T -m focused 2>/dev/null) || exit 0
mx=$(printf '%s' "$mon" | grep -o '"x":[0-9-]*'   | head -1 | cut -d: -f2)
my=$(printf '%s' "$mon" | grep -o '"y":[0-9-]*'   | head -1 | cut -d: -f2)
mw=$(printf '%s' "$mon" | grep -o '"width":[0-9]*'  | head -1 | cut -d: -f2)
mh=$(printf '%s' "$mon" | grep -o '"height":[0-9]*' | head -1 | cut -d: -f2)
[ -z "${mw:-}" ] && exit 0

xdotool windowmove "$wid" "$((mx + (mw - X) / 2))" "$((my + (mh - Y) / 2))"
