# nixos-config

Мой NixOS конфиг: флейки, Home Manager, driftwm,niri. 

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

## Monolith на NixOS

Nix-конфиги остаются источником истины, но Settings у Monolith умеет менять
конфиги композиторов, цвета, Fastfetch и т.п. Поэтому файлы, которые он пишет,
живут как **живые копии декларативных баз**:

- `driftwm`: `~/.config/driftwm/monolith/my-config.toml` — симлинк из Nix
  (`modules/home/driftwm.nix`, `driftwmBase`), а `config.toml` собирает сам
  Monolith из неё, `keymap.kdl` и `settings.json`. `keymap.kdl` при активации
  копируется из декларативной карты в `driftwm.nix` и дальше редактируется из
  Settings → Keyboard shortcuts. Кнопка «Reset to Monolith's» в Settings
  заменяет карту дефолтами Monolith (бэкап остаётся как
  `keymap.kdl.before-reset`); канонический набор биндов лежит в `driftwm.nix`.
- `niri`: полный эталонный конфиг Monolith — `~/.config/niri/config.kdl` +
  `config/{env,input,output,workspaces,layout,autostart,keybinds,rules}.kdl`
  копируются из `modules/home/niri/*` при активации (в `input.kdl` — системные
  раскладки us/ru, touchpad и курсор Bibata-Modern-Ice); `config/monolith-shell.kdl`
  дописывает сам Monolith. Правки из Settings сохраняются, пока соответствующий
  файл в Nix не изменён.
- `niri` и `xwayland-satellite` собираются с патчами Monolith
  (`monolith/patches`: minimize, drag-edges, move-across-monitors, move-shrink,
  underscan и кнопки X11-окон) — `modules/system/wm.nix` (оверлей для niri) и
  `modules/home/niri.nix` (пропатченный xwayland-satellite с `hiPrio`).
  Это включает niri extras для Desktop mode и HDMI scaling.
- `next.json` (`modules/home/assets/monolith/next.json`) включает все фишки
  шелла: dock, quick access, night light, idle/lock, звуки, плейлист обоев,
  blur/эффекты, вкладки меню, предупреждения sysmon, экспериментальные функции
  и Desktop mode; на рабочем столе — 18 виджетов всех основных типов.
- `fastfetch`, GTK `settings.ini`/`gtk.css`, `next.json` — так же: декларативная
  база в репозитории, живая копия в `~/.config`. Если Nix-файл не менялся,
  правки из UI переживают `hm`/rebuild. Если изменился — живой файл заменяется
  (старый сохраняется рядом как `*.before-nix`).
- `kitty.conf` и `foot.ini` остаются декларативными и подключают `colors.conf` /
  `colors.ini`, которые пишет Monolith.

`modules/home/lib/seed-file.nix` — общий помощник этой синхронизации.
`programs.monolith.settings` при этом не используется: он перезаписывал бы
изменения из UI на каждом логине; вместо него база `next.json` лежит в
`modules/home/assets/monolith/next.json`.

Системные вещи (пакеты для Phone: `scrcpy`/`android-tools`, Mission Center,
снятие глобального `GTK_THEME`, чтобы работали цвета GTK из Monolith) требуют
`sudo nixos-rebuild switch --flake ~/nixos-config#nixos`; изменения только в
home-модулях применяются через `hm`.
