{ lib, pkgs, ... }:

let
  seed = import ./lib/seed-file.nix { inherit pkgs; };
in
{
  # Monolith Phone: Settings/страница Phone ищет scrcpy и adb в PATH.
  # На уровне системы они тоже добавлены (modules/system/programs.nix),
  # здесь — чтобы `hm` ставил их сразу, без sudo.
  home.packages = [ pkgs.scrcpy pkgs.android-tools ];

  # Базовые настройки шелла (next.json) лежат в репозитории и при активации
  # копируются в живой ~/.config/monolith/next.json. Settings меняет живой файл;
  # если декларативный next.json в Nix не менялся, правки переживают rebuild.
  home.activation.monolithSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${seed}/bin/monolith-nix-seed ${./assets/monolith/next.json} "$HOME/.config/monolith/next.json"
  '';

  # Файлы, которые Monolith дописывает/переписывает из Settings -> Colours:
  # kitty.conf и foot.ini остаются декларативными и лишь подключают эти файлы.
  # Создаём их пустыми, если ещё нет; дальше их ведёт сам Monolith.
  home.activation.monolithColoursFiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for f in "$HOME/.config/kitty/colors.conf" "$HOME/.config/foot/colors.ini"; do
      if [ ! -e "$f" ]; then
        ${pkgs.coreutils}/bin/install -Dm644 /dev/null "$f"
      fi
    done
  '';
}
