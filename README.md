# nixos-config

Мой домашний NixOS-конфиг: флейки, Home Manager, driftwm на niri и тёмная тема
в духе Tokyo Night. Всё в одном репозитории, чтобы систему можно было поднять
одной командой.

![Скриншот](docs/screenshot.png)

## Применить

```sh
git clone https://github.com/dobo5923/nixos-config.git ~/nixos-config
cd ~/nixos-config

# hardware-configuration.nix сгенерён под мою машину.
# На своей сначала сделай свой:
nixos-generate-config --show-hardware-config > hosts/nixos/hardware-configuration.nix

sudo nixos-rebuild switch --flake .#nixos
```

После первого rebuild в шелле появятся `hm`, `rebuild` и `ship`:

```sh
hm                  # только Home Manager, без sudo
sudo rebuild        # если менялись modules/system
ship "что сделал"   # закоммитить и запушить
```

`hm` и `rebuild` не коммитят сами — только индексируют изменения. Коммит и пуш
делает `ship`, поэтому в истории нет `wip`-мусора.

## Что где

- `hosts/nixos` — настройки конкретной машины
- `modules/system` — загрузка, сеть, звук, сервисы, пакеты
- `modules/home` — shell, терминалы, тема, driftwm/niri, dotfiles
- `docs` — скриншот

Композитор — [driftwm](https://github.com/malbiruk/driftwm), бар — [Monolith](https://github.com/apolloKapa/monolith).

Секретов в репозитории нет: только конфиги и `hardware-configuration.nix` с UUID дисков.
