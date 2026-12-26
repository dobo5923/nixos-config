# PSVR EDID

`psvr-edid.bin` генерируется командой `psvr-edid-fix` (запускать от пользователя,
не от root) при подключённом блоке PSVR. Скрипт читает EDID из
`/sys/class/drm/card*-HDMI-A-*/edid`, сбрасывает флаги YCbCr в CEA/HDMI-блоках,
пересчитывает контрольные суммы и кладёт файл сюда, добавляя его в git.

После этого `nixos-rebuild switch` + перезагрузка подключают оверрайд через
`hardware.display.outputs."HDMI-A-1".edid`.
