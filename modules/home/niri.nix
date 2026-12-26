{ config, lib, pkgs, ... }:

let
  seed = import ./lib/seed-file.nix { inherit pkgs; };
in
{
  # niri управляется из Home Manager, но Monolith (Settings -> Displays / Windows /
  # Keyboard shortcuts / Animations) должен уметь менять его конфиг на лету.
  # Поэтому декларативные файлы из репозитория копируются при активации в живые
  # файлы ~/.config/niri (не симлинки в стор): правки из Monolith сохраняются,
  # пока соответствующий файл в Nix не изменён. При изменении Nix-файла старый
  # живой вариант остаётся рядом как *.before-nix.
  home.activation.monolithNiri = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${seed}/bin/monolith-nix-seed ${./niri/config.kdl} "$HOME/.config/niri/config.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/keybinds.kdl} "$HOME/.config/niri/config/keybinds.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/workspaces.kdl} "$HOME/.config/niri/config/workspaces.kdl"
    # Этот файл генерирует сам Monolith (Theme -> Effects / Desktop mode); при первом
    # запуске создаём пустой, чтобы include в config.kdl всегда был валиден.
    if [ ! -e "$HOME/.config/niri/config/monolith-shell.kdl" ]; then
      ${pkgs.coreutils}/bin/install -Dm644 /dev/null "$HOME/.config/niri/config/monolith-shell.kdl"
    fi
  '';
}
