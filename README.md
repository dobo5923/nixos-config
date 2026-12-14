# nixos-config

Личный NixOS + Home Manager конфиг: **driftwm** (infinite-canvas композитор на niri),
тёмный **Tokyo Night** rice, бар **Monolith** и декларативная домашняя среда.

![Rice](docs/screenshot.png)

## Стек

| Слой | Что используется |
| --- | --- |
| Система | NixOS unstable, flakes |
| Пользователь | Home Manager как модуль NixOS |
| Композитор | driftwm + конфиг niri |
| Бар | Monolith (перерисовка только по damage) |
| Терминалы | foot, kitty, alacritty |
| Тема | adw-gtk3-dark, Colloid, Bibata, Tokyo Night |
| Приложения | starship, fzf, fuzzel, swaync, flameshot, nvim (LazyVim), emacs |

## Структура

```text
flake.nix                  входы: nixpkgs, home-manager, driftwm, monolith, quadra, zapret-rust
hosts/nixos/               конфиг машины: hardware-configuration.nix + импорты модулей
modules/system/            загрузка, сеть, локаль, пользователи, звук, сервисы, пакеты
modules/home/              Home Manager: shell, терминалы, тема, driftwm/niri, dotfiles
modules/home/assets/       готовые конфиги приложений (kitty, alacritty, fuzzel, nvim, ...)
docs/                      скриншот
```

## Установка

```sh
git clone https://github.com/dobo5923/nixos-config.git ~/nixos-config
cd ~/nixos-config

# hardware-configuration.nix в репозитории — от моей машины.
# Сгенерируй свой и замени файл:
#   nixos-generate-config --show-hardware-config > hosts/nixos/hardware-configuration.nix

sudo nixos-rebuild switch --flake .#nixos
```

## Ежедневная работа

```sh
hm                   # применить только Home Manager, без sudo
sudo rebuild         # собрать систему (когда менялись modules/system)
ship "что сделал"    # git add + commit + push на GitHub
```

`hm` и `rebuild` только индексируют изменения, а коммит и пуш делает `ship`
(алиасы `shipit` и `gitup`) — поэтому в истории нет мусорных `wip`-коммитов.
Если ветка на GitHub ушла вперёд, `ship` сделает `pull --rebase --autostash`.

Бинды: `Super+S` — flameshot, `Super+Alt+S` — скриншот окна, `Super+Alt+L` — swaylock,
`Alt+Shift` — смена раскладки (us/ru).

## Секреты

Токены, пароли и SSH-ключи в репозитории не хранятся. `hardware-configuration.nix`
содержит только параметры железа; при необходимости замени его своим.

## Ссылки

- driftwm — https://github.com/malbiruk/driftwm
- Monolith — https://github.com/apolloKapa/monolith
