#!/bin/sh
# rice-amber — обёртка dmenu: единая янтарная палитра и пиксельный шрифт.
# usage: dmenu.sh [run] [остальные аргументы dmenu]

opts="-fn Terminus:size=12 -nb #0d0a05 -nf #a8791f -sb #ffb000 -sf #0d0a05"

case "${1:-}" in
  run) shift; exec dmenu_run $opts "$@" ;;
  *)   exec dmenu $opts "$@" ;;
esac
